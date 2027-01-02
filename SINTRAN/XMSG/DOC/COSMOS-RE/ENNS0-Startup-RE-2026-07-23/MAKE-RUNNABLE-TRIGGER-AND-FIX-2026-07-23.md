# Who kicks whom between the ND-100 and the ND Ethernet II card

Every place where SINTRAN's PIOC driver kicks the card, and how the card wakes an RT program on the
ND-100. `[V]` = read in the NPL source or decoded, `[I]` = inferred.

**In short:** the ND-100 never asks the card for input. The card's firmware puts an entry in the
superkick ring and interrupts on level 12; SINTRAN's driver then wakes the RT program. In the running
state that is set off by a frame from the network.

---

## The kicks from the ND-100 to the card `[V]`

The 68000 is woken by the ND-100 only through the control word PWCR (`HDEV+3`). Two bits matter:

| PWCR bits written | effect on the card | firmware entry reached |
|-------------------|-----------------|------------------------|
| bit 3 (start command); PISTA writes `A:=11` = bits 0+3 | level-6 autovector | **0x1B00** start handler |
| bit 2 (ND interrupt) = **BNDC** | GPIP I6, a level | **0x250E** channel scanner -> 0x2562 dispatcher |

The places in the PIOC driver that write it - there are exactly these four:

| routine | addr | what rings it | nature |
|---------|------|---------------|--------|
| **PISTA** | 115077B | `A:=11; T:=HDEV+3; *IOXT` (start, OPCOM bit) | one-shot bring-up START |
| **PIKIC** | 115227B | `A:=PWCR BONE BNDC; T:=HDEV+3; *IOXT` | explicit MON 255B kick (RT asks firmware to do work) |
| **PIWKF** | 100022B | `A:=PWCR BONE BNDC; ... *IOXT` after setting NXRTF bit2 (RTDONE) | **RESPONSE** to a firmware RTWAK request ("I completed your wake") |
| **DOIT/SPARK** | 100644B | `A:=PWCR BONE BNDC; ... *IOXT` after `NXFNC` bit1 (XMSG DONE) | **RESPONSE** to a firmware XMSG-call request |

There is **no code for reading a device** in RP-P2-PIOC.NPL or MP-P2-PIOC-DRIV.NPL that asks the
firmware to "start an input transfer". The card is not a byte-stream device. The firmware puts an entry
in the RPTON ring (`DEMPT` occupied, `DLEVL` != 5 = RT program, `DPROC` = the RT description to wake) and
raises SCIP -> INT12; **PDRIV** (100765B) -> **PISUPER** (077554B) walks the ring and does `JPL I (XRTEN`
(077657B). The ND-100 either kicks by itself (PIKIC) or *answers* the firmware (PIWKF / SPARK).

## ENNS0 itself sends no kick `[V]`

The program ENNS0 makes only the monitor calls MON 135, 200 (twice: XFDUM, XFDCT), 322 (GSGNO), 124
(PRSRV) and 125 (PRLS) in its start. In a trace on the RetroCore emulator no MON 255B (PIOCM) was seen
before its wait. It is a server: it waits until something comes in `[I]`.

## The way in for a received frame

```
inbound Ethernet frame for this node
   -> LANCE RX-complete  ->  68K receive handler runs the message layer
   -> 0x2562 dispatch (registered type code + enabled mask) -> 0x259A task ready
   -> message-delivery task -> 0xBFF8 -> 0xEAA6:
        write RPTON ring entry (DEMPT occupied, DLEVL=RT, DPROC=ENNS0's RT description), SCIP 0xEF0180
   -> ND-100 INT12 -> PDRIV (100765B) -> PISUPER (077554B) -> RTPR -> JPL I (XRTEN
   -> ENNS0 goes on
```

`[V]` for the parts, `[I]` for the whole chain. The firmware learns which RT program to wake from the XMSG
box: DOIT, line 100505, `A:="PIWKF"; T:=XFWDF; ...` = "DEFINE RT WAKE UP ADDRESS".

An emulator of the card must not add an input register for logical unit 2240B: no such thing exists on a
card of this class, and the wake-up is made by PDRIV.

## The routine at 0146547B - not identified

- `[V]` `0146547B` lies outside the ENNS0 image (001756B..073116B). The word at 030452 points to it.
- `[V]` The address is in none of the K03/L07/M06 symbol lists; those lists are partial, so this does
  not show that it is not resident. The nearest K03 symbols are the byte-I/O routines MINBT=146345B and
  MOUTB=146361B. In L07 and M06 that area lies elsewhere.
- It may be a SINTRAN monitor routine or an input routine in a linked COSMOS segment (RTCOMMON). Not known.
