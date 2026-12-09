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
Word 2 is also 100B: it is the program's own priority, which RTENT copies into word 3 at every start (section 3).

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
- **CPUTI** is counted by the level-13 clock routine `ENT13` (071153B, SYMBOL-2-LIST) in `026-S3IMPIT.bin`
  (load 032000B) [V]:

  ```
  071153 044044 LDA 44        ; M[071217] = 062001
  071154 164013 IOX 13        ; clock control
  071155 025043 LDD I 43      ; -> 004136, the system clock (double)
  071156/57     +1 with carry
  071160 021040 STD I 40      ; back into 004136
  071161 150004 TRA PVL       ; the interrupted level
  071162 070037 AND 37        ; AND M[071221] = 170B: the level in bits 3-6
  071163-070    if it is 10B (ALEVB, level 1) or 40B (BLEVB, level 4) go on, else to 071212
  071171 045031 LDA I 31      ; CURPR (004010)
  071172 065031 SUB I 31      ; - RTSTA (004020), the first RT description
  071173-176    D := A, A := 0, T := 26B, RDIV: the RT description's number
  071177 120025 MPY 25        ; * 5 (TSLSI)
  071200 061025 ADD I 25      ; + GTSLT (007246)
  071201 146157 COPY SA DX
  071202 051024 LDT I 24      ; GLTMB (007244), the bank
  071203 143322 LDDTX 2       ; CPUTI
  071204/05     +1 with carry
  071206 143326 STDTX 2
  071207-211    if RTACC (004220) is not 0: JPL NACCO 053547B
  071212 135017 JPL I 17      ; 013552B (RTACT/XRTAC) - on every tick, whatever level was interrupted
  071213 135017 JPL I 17      ; 054174B (SHIST)
  071214 124335 JMP 071151
  ```

  So on every 20 ms tick that interrupts level 1 or level 4, words 2-3 of the record of the RT description in
  `CURPR` go up by 1 (a 32-bit count). The record is found from the RT description's own number
  ((address - RTSTA) / 26B), so every RT description has one, in the list or not. The level in bits 3-6 of
  `TRA PVL` is as nd100x `cpu_instr.c` reads PVL (`(PVL & 17B) << 3`).
- **Flags in the RT description's status word (word 1)** [V: bits tested in `STSLI`; numbers from the
  symbol list `5TSLI=2 5ESCF=3 5BRKF=4 5SPRF=5`]: bit 2 time-sliced, bit 3 escape wanted, bit 4 break wanted,
  bit 5 owns a waited-for system resource (the slicer leaves such a program alone). Log-in sets bits 2 and
  3 [S: MP-P2-1 OVFILL], so the first slicer run after log-in gives escape priority.
  The setters are in the resident code (`resident/SINTRAN-DATA_commoncode.bin`, base 0) [V]; their entry
  points fall exactly on the symbol values:

  ```
  005170 XSTBA: LDA ,X 3 ; BSKP ONE 130 DA ; JMP 005174 ; LDX ,X 0 ; JMP 005200
  005175 STBAC: COPY SB DX ; JMP 005200
  005177 TSTBA: LDX ,B 0
  005200        LDA ,X 4 ; JAZ exit ; LDX ,X 1 ; JXZ exit   ; X := word 1 of the datafield (its RT program)
  005204        LDA ,X 1 ; BSKP ONE 20 DA ; JMP exit         ; only when status bit 2 (time-sliced) is set
  005207        BSET ONE 40 DA ; STA ,X 1                    ; status bit 4 (break) := 1
  005211        EXIT
  005212 XS5ES: ... ; 005217 LDX ,B 0 or COPY SB DX ; 005222 LDX ,X 1
  005223 S5ESC: JXZ exit ; LDA ,X 1 ; BSKP ONE 20 DA ; JMP exit
  005227        BSET ONE 30 DA ; STA ,X 1 ; EXIT              ; status bit 3 (escape) := 1, only when time-sliced
  ```

  A pool scan of every carved segment for those five addresses finds them used from `026-S3IMPIT` (TSTBA 12
  times, e.g. 055347B; XSTBA 061635B; S5ESC 033071B, 033342B, 132555B), `025-S3IRPIT` (XSTBA 073341B,
  073402B, 073455B, 073772B; XS5ES 073611B; S5ESC 077653B, 100035B, 100241B, 100323B, 102264B), `003-S3CP`
  (XSTBA 042746B; S5ESC 103207B, 104777B), `007-S3DMAC` 120341B and the resident 007222B.

  The calls themselves in `026-S3IMPIT` (a scan for `JPL I` whose pool word is one of the five entries) [V]:
  TSTBA from 055276B, 056611B, 060156B, 060560B, 062130B, 063322B, 065331B, 066450B, 070211B, 076213B, 076241B;
  S5ESC from 033060B, 033311B, 132504B. (055347B in the list above is the pool word of the call at 055276B.)

- **The break-character test is the terminal input driver, 055244B-055276B in `026-S3IMPIT`** [V, read against
  `MP-P2-TERM-DRIV.NPL` 055066-055120, which is the same code 156B lower; field values from SYMBOL-1-LIST:
  `CFREE=20`, `BRECHOFL=177756` (B-22B), `5BREAK=1`, `DFLAG=177766` (B-12B), `5XOFF=10`]:

  ```
  055244 LDA ,B 20 ; SAT 20 ; SKP IF DA LST ST ; JMP 055253   ; CFREE < 20B (buffer nearly full) ...
  055250 LDA ,B -22 ; BSKP ONE 10 DA ; JMP 055276             ; ... and no break: straight to BFULL
  055253 LDA ,B -22 ; BSKP ONE 10 DA ; JMP 055272             ; BRECHOFL bit 1 (5BREAK): the character breaks
  055256-055271  DFLAG: echo bit 0 off, bit 6 (5ALEC) from FYLLE = HENTE; RSISTE := X; JMP 055276
  055272 LDA ,B -12 ; BSKP ZRO 100 DA ; JMP 055276 ; JMP 055327 ; not a break: BFULL only if DFLAG bit 8 (5XOFF)
  055276 JPL I 51   ; BFULL: TSTBA (005177B), then the restart of the waiting program
  ```

  So a time-sliced program gets status bit 4 (break wanted) when its terminal's input driver takes a character
  that is a break character by the program's break strategy (BRECHOFL bit 1, set before 055244B by the strategy
  test, [S] "BREAK ACCORDING TO STRATEGY"), and also when the input buffer has fewer than 20B free places, or
  when XOFF is set. A character that is not a break character, with room in the buffer and no XOFF, does not set
  it. TSTBA sets the bit on the RT program of word 1 of the datafield, only when word 4 is not 0 and the program
  is time-sliced (section 3). The other TSTBA callers are the same BFULL test of the other terminal drivers of
  the same file ([S] BFULL at 060000, 061752, 065153, 070033 and the "IORESTART" paths) - not read one by one.

- **Word 2 of the RT description is the program's own priority; a start copies it into word 3** [V: `RTENT`
  011647B, resident code]: when RTENT starts a program that is not already in the execution queue (word 13B
  = 0) it clears status bit 14, then (status bit 13 clear) `LDA ,X 2 ; AND 377B ; STA ,X 3` (priority := the
  low byte of word 2), `LDD ,X 11 ; STD ,X 14` (actual segments := the initial ones), and clears words 2-3 of
  the program's slicer record (`(X - RTSTA) / 26B * TSLSI + GTSLT`, bank `GLTMB`: `STZTX 2 ; STZTX 3`), so
  CPUTI starts from 0 at every start of the program (011703B-011726B).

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

## 5a. From the clock tick to RTSLI: the time queue (read 2026-12-09) [V]

- **ENT13 queues the clock on every tick.** The `JPL I` at 071212B (`026-S3IMPIT`) is reached on both paths
  of the level test (section 3), so every clock interrupt calls `RTACT`/`XRTAC` 013552B, whatever level was
  interrupted - also when only the idle loop runs.
- **RTACT** (resident code, 013553B-013566B): `IOF`; if word 5 (MLINK) of the datafield in B is 0, MLINK :=
  `MQUEU` (004011B) and `MQUEU` := B (the datafield goes on the monitor queue); `SAA 4 ; MST PID` (sets the
  interrupt request of the level whose PID bit is bit 2); `ION`; `EXIT`. Word 013552B itself (176770B) was not
  decoded.
- **The monitor loop** (`026-S3IMPIT` 032000B): while `MQUEU` is not -1 it walks to the last datafield on the
  queue (word 5 = -1), takes it off (the one before gets -1, its own word 5 := 0) and jumps to its word 6 (MFUNC)
  - first in, first out.
- **ICLK** 033073B (`026-S3IMPIT`, SYMBOL-1-LIST) is word 6 of the datafield at 042400B in `044-S3IDPIT` (words
  042400B-042417B: `0 0 0 0 0 0 033073 0 0 042407 110002 0 0 033477 026237 045266`). ICLK calls KALDR
  027345B, then with interrupts off 500HI 133024B and CLXMS 007254B, then steps the time queue:

  ```
  033100 LDX I 26          ; X := BTIMQ (004012B), the first RT description in the time queue
  033101 SAT -1 ; SKP IF DX UEQ ST ; JMP 033122   ; -1: the queue is empty, back to the monitor loop
  033104 LDF I -12         ; T A := MTIME (004140B, 004141B)
  033105 SUB ,X 5 ; LDA ,X 4 ; RADD ADC CM1 SA DT ; T := high word of MTIME - DTIME (words 4-5)
  033110 BSKP ZRO 170 DT ; JMP 033122             ; negative: not due yet, stop (the queue is in time order)
  033112 LDA ,X 1 ; BSKP ZRO 140 DA ; JMP 033120  ; status bit 12 set: to RTENT as it is
  033115 LDA ,X 0 ; STA I 10 ; STZ ,X 0           ; BTIMQ := TLINK, TLINK := 0 (off the time queue)
  033120 JPL I 7           ; RTENT 011647B
  033121 JMP 033100
  ```

  So every program whose time has come is started from the clock's monitor-level routine, whether or not any
  other program runs. RTSLI (INTV 25 basic units, section 5) is therefore started every 500 ms also on an idle
  machine; a run then finds nothing to do for programs not in the execution queue (section 4 step 1).
- **[OPEN]:** that the B register of level 13 holds 042400B (that ENT13's RTACT queues exactly this datafield)
  is not read: no byte that loads B for level 13 was found. Who counts MTIME up was not read either.

## 6. Lane 2 against the carve (2026-12-09)

Nine LIST-RT-PROGRAMS samples of BAK01 (nd-lang `docs/measurements/rtsli-time-slicer-2026-12-09.md`): 45, 36, 36,
32, 45, 36, ESC, 45, 36, 36 = elements 1, 2, 2, 3, 1, 2, -, 1, 2, 2 of class 0. After 40B the next RETURN (a break
character) gave 55B; after 44B it did not. This confirms the **break limit `TSLLO` = 40B** of the L07 bytes against
the Tuning Guide's 44B. BCH01 (batch, class 1) printed 16 (20B, element 10) and 37 (45B, element 7).

With two terminals (nd-lang `docs/measurements/rtsli-time-slicer-2026-12-09.md` section 6): a CPU-bound program
walked 44B, 30B, 30B, 24B and stayed at 24B (element 5) for 20 s more; a program waiting for input kept its
priority (24B for 20 s); log-out left BAK01 at 55B, PASSIVE; the next log-in gave 60B; 24 `A` characters and a
RETURN typed into a busy program's input gave no break priority (24B under the 40B limit stayed in the chain).

## 7. Open

- The break-character test is read (section 3, 055244B). Still not read: the strategy test that sets BRECHOFL
  bit 1, and the S5ESC callers (033060B, 033311B, 132504B) one by one.
- **What log-out does to the list entry.** Measured (section 6): the priority stays as it was (BAK01 55B, PASSIVE,
  7 s after LOGOUT), and the next log-in gives 60B. Whether the list entry or the record is changed is not read.
- **Why a RETURN typed into a busy program's input gave no break priority** (section 6) while one typed at the @
  prompt did: the break-strategy test that sets BRECHOFL bit 1 was not read.
- The idle question is answered from the bytes (section 5a) except for which datafield level 13's B holds.
