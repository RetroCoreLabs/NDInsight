# How "input" reaches the ND-100 from the ND Ethernet II card

What the card shows to SINTRAN, and how an RT program waiting on its logical unit (2240B) is woken.
`[V]` = read in the source or decoded, `[I]` = inferred.

**In short:** the card has no data register. It has a status and a control register, a 512 KB memory
window and one interrupt. "Input" on the unit is made by SINTRAN's level-12 driver `PDRIV`, when the
card's firmware has put an entry in the superkick ring and raised the interrupt.

---

## 1. What the card shows to SINTRAN `[V]`

- **IOX registers**: a STATUS register (read, base+0/+2) and a CONTROL word (write, base+1/+3). There is no
  register that gives received bytes to the ND-100.
- **Interrupt**: level 12, ident code 140034B, device numbers 140360B-140363B. The card's 68000 raises it
  through SCIP. IDENT gives the code and clears the latch; **it carries no data**.
- **Shared memory**: 512 KB, mapped into an ND-100 bank. Both the firmware and the ND-100 read and write it.
  The "mail" between them is cells in this memory.

---

## 2. The SINTRAN side that wakes the RT program `[V]`

`SINTRAN/NPL-SOURCE/NPL/MP-P2-PIOC-DRIV.NPL` is the level-12 PIOC driver:

- The 68K posts activation entries into a **"superkick" ring** in PIOC DRAM at fixed offset
  `SUKOF=1012`, guarded by pattern `HSKPA=52525 / LSKPA=125252` (lines 39-41, 65-72). Each entry
  has a `DLEVL` "level" tag selecting RT vs XMSG vs MTAD (86-89).
- On INT12, `PDRIV` (entry 100765) walks that ring. The **`RTPR`** branch (115-126) takes an entry
  whose payload is an **RT-description address** and does `JPL I (XRTEN` (line 125) = **enter/kick
  the RT program** = the wake. `PIWKF` (228-246) is the "wake up routine, activated from XMSG" that
  sets `NXRTF` bit 2 (RTDONE) and `IOXT`s `HDEV+3` to re-enable the PIOC.
- `NXRTF` semantics (verbatim, lines 22-23): *"BIT 0 SET BY PIOC WHEN RTWAK REQUESTED, BIT 2 SET BY
  ND100 WHEN RTWAK COMPLETED."* i.e. the firmware requests the RT wake; the ND-100 driver performs
SINTRAN L has both this driver and the MON 255B driver (`PIOCM`/`PISTA`), so no special generation is
needed for it. `[V]`

---

## 3. The whole chain

```
68K firmware (has something for the ND-100)
   -> writes RT-activation entry into the superkick ring in the card's memory
   -> SCIP write (EF_0180)  ->  level-12 interrupt to the ND-100
ND-100 level 12: PDRIV walks superkick ring -> RTPR -> XRTEN  ->  RT program (ENNS0) woken
```

The start uses the same memory and interrupt, but other cells: after RESET (`PWCR=60B`) and INITIATE
(`PWCR=0`) the firmware must put the datafield pointer in word 1001B and `PRKEY=052163B` in word 1002B, or
`PISTA` gives up after 3 seconds; only then does it write `MPIOC=5`, `TRIG` and the start command
([ENNS0-PIOCM-START-FINDINGS-2026-07-23.md](ENNS0-PIOCM-START-FINDINGS-2026-07-23.md)).

---

## 4. For an emulator of the card

- Do not add an input register or an input record buffer: the real card has none, and the ND-100 side of
  the wake-up is SINTRAN's own code.
- The control word must really do what SINTRAN expects: reset and halt restart the 68000, the start bit
  gives it an interrupt on level 6, the kick bit drives GPIP I6 as a level.
- The same cells of the memory have two meanings: one map for the diagnostic (TPE) firmware in bank 0, and
  one for the production firmware that ENNS0 loads.

Not known: which routine is at 0146547B, and whether the firmware's cells 0x406/0x408/0x4C0 are the
ND-100's `MASTA+NPFUN` and word 1002B (not checked byte by byte).
