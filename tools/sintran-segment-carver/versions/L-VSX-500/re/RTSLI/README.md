# RTSLI - the ND-100 time slicer (SINTRAN III L07)

Carved 2026-12-09 from the L07 segments in `../../segments/`. Tags: **[V]** read in the carved bytes
of this folder's version, **[S]** read in the NPL source (a different revision, used for names and
logic only), **[OPEN]** not found.

Symbol values are from `SINTRAN/NPL-SOURCE/SYMBOLS/L07/SYMBOL-1-LIST` and `SYMBOL-2-LIST`
(names cut to 5 characters there).

## 1. Where it is

| What | Address | Where the bytes are | Tag |
|---|---|---|---|
| RT description `RTSLI` | `012351B` | `044-S3IDPIT.bin` (load `004000B`), same in `053-S3SDPIT.bin` | [V] |
| Start address `STSLI` (RT description word 10B) | `042107B` | `025-S3IRPIT.bin` / `016-S3SRPIT.bin` (load `032000B`) | [V] |
| End `JMP *` (the P register LIST-RT-PROGRAMS shows for RTSLI, `42332B`) | `042332B` | same | [V] |
| Tables `TSLTU` .. `TSLNE` | `006635B` .. `007153B` | `044-S3IDPIT.bin` | [V] |
| Run-time pointers `GLTMB` (bank), `DTSLP` (list), `GTSLT` (records) | `007244B`, `007245B`, `007246B` | `044-S3IDPIT.bin`, all 0 on disk: filled at start-up | [V] |

RTSLI's RT description, words 0-25B [V]:
`000000 000002 000200 000200 000000 000000 000000 000000 042107 000000 000000 000000 000000 000000 041616 000000 012351 ...`
(priority 200B = 128, as lane 2 lists it.)

A background program's RT description, BAK01 `023337B` and BAK02 `023365B` alike [V]:
`000000 000007 000100 000100 000000 000000 000000 000000 042105 000003 ...`
Word 1 (status) is 7 and word 3 (the priority LIST-RT-PROGRAMS prints) is **100B = 64 as generated**. This is
where the idle BAKnn's 64 on lane 2 comes from: a background program that has never been logged in keeps
the priority of its generated RT description; the slicer only touches programs in its list (section 3).
Word 2 is also 100B; what word 2 is used for is [OPEN].

## 2. The tables [V] (044-S3IDPIT, octal)

| Name | Address | Value(s) |
|---|---|---|
| `TSLTU` slice unit (clock ticks per slicer time unit) | 006635 | 14 (12 ticks; 20 ms a tick gives 240 ms, the Tuning Guide's slice) |
| `TSLSY` priority given to the owner of a waited-for system resource | 006636 | 67 |
| `TSLLO` break limit: break priority only when the priority is at most this | 006637 | **40** (the Tuning Guide says 44B; the L07 bytes say 40B) |
| `TSLHT` time value from which the time is "hashed" | 006640 | 22 |
| `TSLHA` hash mask | 006641 | 17 |
| `FPTSL` / `LPTSL` | 006642 / 006643 | 023337 (BAK01) / 037341 (THISS) |
| `TSLBR` start element on break, by class 0..17 | 006644 | 1 10 12 15 21 24 1 1 1 1 1 1 1 1 1 1 |
| `TSLES` start element on escape, by class 0..17 | 006664 | 0 7 12 15 21 24 0 0 0 0 0 0 0 0 0 0 |
| (ND-500 table, by class; not used by the ND-100 slicer) | 006704 | 24 20 24 24 ... (16 words of 24 after the first two) |
| `TSLPR` priority of each element | 006724 | see chain table |
| `TSLTI` slice length of each element (slicer units) | 007024 | see chain table |
| `TSLNE` next element | 007124 | see chain table |

The chains (element: priority, length, next), all octal [V]:

| Class (start on escape / break) | Elements |
|---|---|
| 0 (0 / 1) | 0: 60,1,1 - 1: 55,3,2 - 2: 44,6,3 - 3: 40,14,4 - 4: 30,30,5 - 5: 24,50,6 - 6: 20,4,5 |
| 1 (7 / 10) | 7: 45,4,10 - 10: 20,22,11 - 11: 16,22,10 |
| 2 (12 / 12) | 12: 46,2,13 - 13: 41,22,14 - 14: 21,40,13 |
| 3 (15 / 15) | 15: 44,2,16 - 16: 34,10,17 - 17: 24,40,20 - 20: 17,10,17 |
| 4 (21 / 21) | 21: 50,3,22 - 22: 42,6,23 - 23: 35,14,4 (then on into class 0's 4) |
| 5 (24 / 24) | 24: 41,10,25 - 25: 36,10,26 - 26: 33,10,27 - 27: 27,10,24 |

Element 0 = 60B (48) and element 1 = 55B (45) are the Tuning Guide's escape and break priorities.
Class 0 is a terminal's default and class 1 batch's [S: PH-P2-OPPSTART.NPL 052134-052223]; class 5 is
set for a TAD server [S: MP-P2-1.NPL OVFILL].

## 3. The per-program state

- **The list** (`DTSLP`, in the bank `GLTMB`): pairs of words { RT description address, record index },
  ended by a first word of -1 [V: `STSLI` 042114-042123 reads pairs with `LDDTX`, stops on -1, steps by 2].
  Filled at start-up with the time-sliced RT programs and batch processes, and a terminal's background
  program is put in at log-in [S: PH-P2-OPPSTART 052134-052233, MP-P2-1 INTOTSLPRTAB/OVFILL].
- **The record** (`GTSLT` + 5 x index, bank `GLTMB`) [V: `MPY 5`, `ADD I` -> 007246, `LDATX`/`STDTX`]:
  word 0 `TSLST` = class in bits 8-11, element in bits 0-5; word 1 `TSLCO` = slice counter (negative);
  words 2-3 `CPUTI` = CPU time in clock ticks (double; the slicer reads the low word, word 3);
  word 4 `TSLNT` = the low word of `CPUTI` when the slice started. (Symbols: `TSLSI=5`, `TSLST=0`,
  `TSLCO=1`, `CPUTI=2`, `TSLNT=4`, `TSLCM=17` class mask, `TSLEL=77` element mask.)
- **CPUTI** is counted by the level-13 clock routine: on every clock tick, if the interrupted level is one of
  the two user levels, `CPUTI` of the current program goes up by 1 [S: MP-P2-2.NPL ENT13 070775-071026].
  [OPEN in L07 bytes.]
- **Flags in the RT description's status word (word 1)** [V: bits tested in `STSLI`; numbers from the
  symbol list `5TSLI=2 5ESCF=3 5BRKF=4 5SPRF=5`]: bit 2 time-sliced, bit 3 escape wanted, bit 4 break wanted,
  bit 5 owns a waited-for system resource (the slicer leaves such a program alone). Log-in sets bits 2 and
  3 [S: MP-P2-1 OVFILL], so the first slicer run after log-in gives escape priority.
  Who sets bit 4 on a break character: `TSTBA 005177B` / `STBAC 005175B` / `XSTBA 005170B`; bit 3 on an
  escape: `S5ESC 005223B` / `XS5ES 005212B` [symbols; bodies not read here - OPEN].

## 4. What one run of RTSLI does [V: 025-S3IRPIT 042107-042332]

For each pair in the list, in order:

1. If the program's word 13B (WLINK) is 0 (not in the execution queue), skip it.
2. If status bit 5 is set, skip it.
3. If status bit 3 (escape): clear bits 3 and 4 in the status word; element := `TSLES[class]`; go to 6.
4. If status bit 4 (break): clear bit 4; if `TSLLO` >= the priority (word 3, signed compare), element :=
   `TSLBR[class]` and go to 6; otherwise go on with 5.
5. used := (low `CPUTI` - `TSLNT`) / `TSLTU` (32-bit divide of 0:difference). If used + `TSLCO` < 0, the
   slice is not over: leave the program as it is. Otherwise element := `TSLNE[element]`.
6. `TSLST` := (`TSLST` and 177600B) or element. t := `TSLTI[element]`; if t >= `TSLHT` (22B), t := t +
   (low `CPUTI` and `TSLHA`) - **this is the "random" number of extra slices: the low 4 bits of the
   program's own CPU-time count.** `TSLCO` := -t. Priority (word 3) := `TSLPR[element]`. Take the program
   out of the execution queue (`FRWQU 011025B`) and, if it was in one, put it back in by the new
   priority (`TOWQU 010760B`). Write `TSLST`/`TSLCO` back, and `TSLNT` := low `CPUTI`.

After the list: monitor level on, call `N500S 127011B` (the ND-500 slicer), then `IOF`, `FREXQ 011016B`
on RTREF, 1 into `MTOR 004006B`, and end on the `JMP *` at 042332 with the monitor level set to run
(it ends itself without `MON RTEXT`).

## 5. What starts RTSLI (carved 2026-12-09) [V]

`003-S3CP.bin` (load 030000B), also the same bytes in `013-S3SCP.bin`:

```
106260  044117  LDA 117     ; A := M[106377] = 146101 (PARSL)
106261  153103  MON 103     ; INTV
106262  044115  LDA 115     ; A := M[106377] = 146101 (PARSL)
106263  153100  MON 100     ; RT
```

`PARSL = 146101B` (SYMBOL-1-LIST) is a parameter list in `045-S3ISYS.bin` (load 144000B): words 146101-146103 hold
146126, 146127, 146130, which hold `012351` (RTSLI), `000031` (25) and `000001` (unit 1 = basic time units of
20 ms, ndmonlib `metadata/calls/103B_STARTUPINTERVAL.yaml`). So RTSLI is put in the time queue to run every
25 basic units = **500 ms** (the Tuning Guide's "twice a second") and started once. The neighbouring list PPBPT
146107B is BPTMP, 17B (15), unit 2 (seconds), and lane 2 prints BPTMP's INTERV as 15; RTSLI's INTERV prints 0
(nd-lang `docs/measurements/rtsli-time-slicer-2026-12-09.md`), so LIST-RT-PROGRAMS prints the interval in whole
seconds - read from those lines, not from LRTPR. Which S3CP routine 106260B belongs to (start-up, or a command) is
[OPEN]: the code before it is a loop over RT descriptions (step 26B, 106222B-106243B) not read further.

How the scan was done: every `MON 100`-`106` in every carved segment, with a P-relative load in the 12 words before
it whose pool word points into 146075B-146135B. Hits only in S3CP/S3SCP (106260B, 106313B with PPBPT/PAPRS,
105545B PARRT, 106633B PARER) and S3SM/S3SSM 113560B (PPBPT). A scan for the word `012351` gave only data hits
(the RT description itself, S3ISYS 146126B, S3RTFIL, S3RTD) and two instruction words in S3SM5.

## 6. Lane 2 against the carve (2026-12-09)

Nine LIST-RT-PROGRAMS samples of BAK01 (nd-lang `docs/measurements/rtsli-time-slicer-2026-12-09.md`): 45, 36, 36,
32, 45, 36, ESC, 45, 36, 36 = elements 1, 2, 2, 3, 1, 2, -, 1, 2, 2 of class 0. After 40B the next RETURN (a break
character) gave 55B; after 44B it did not. This confirms the **break limit `TSLLO` = 40B** of the L07 bytes against
the Tuning Guide's 44B. BCH01 (batch, class 1) printed 16 (20B, element 10) and 37 (45B, element 7).

## 7. Open

- **Who sets the break and escape bits.** In the NPL source [S]: the ND-500 side sets `5BRKF` on the RT program of a
  process when it gives the process break priority (`CC-P2-N500.NPL` 023463-023467, `RP-P2-N500.NPL` 130424) and
  sets `5ESCF` through `S5ESCF` (`MP-P2-N500.NPL` 132303, `5P-P2-MON60.NPL` 032630). Log-in sets `5TSLICED` and
  `5ESCF` (`MP-P2-1.NPL` OVFILL 051316/051344). The ND-100 terminal routines named in the symbol list (`TSTBA 005177B`,
  `STBAC 005175B`, `XSTBA 005170B`, `S5ESC 005223B`, `XS5ES 005212B`) are MAC, not in the NPL source, and their bodies
  were not found in a carved segment (the addresses lie in the resident area; which overlay holds them is not known).
- **What log-out does.** Not in the NPL read (`MP-P2-1.NPL` only shows log-in: put in `DTSLPRTAB`, or taken out and
  the table compressed when the class has `5NOSLICE`). Not measured: needs a second terminal.
- **Where CPUTI is counted in L07 bytes.** Only the NPL [S] (`MP-P2-2.NPL` ENT13 071013-071026: on every level-13
  tick, if the interrupted level is ALEVB or BLEVB, CPUTI of `CURPROG` + 1).
- Word 2 of the RT description.
