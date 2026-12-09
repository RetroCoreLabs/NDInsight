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

## 5. Open

- **What starts RTSLI and how often.** LIST-RT-PROGRAMS on lane 2 shows RTSLI PASSIVE with interval 0, so
  it is not in the time queue with a period. The Tuning Guide says twice a second. Not found in the bytes.
  `045-S3ISYS` 146126B holds `012351B` followed by `000031B` (25 = 500 ms of 20 ms ticks) in a table that
  has not been decoded; the code that reads it is not found.
- Who sets the escape and break bits (section 3 symbols), and what log-out does to the priority and the list.
- Word 2 of the RT description.
