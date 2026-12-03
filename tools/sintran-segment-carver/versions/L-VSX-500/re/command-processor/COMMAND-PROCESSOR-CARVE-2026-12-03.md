# SINTRAN III L07 command processor - carve, 2026-12-03

Segment `003-S3CP` (base `030000B`, carve `segments/003-S3CP.bin`), helpers in `041-S3IMED`
(`026000B-027777B`) and `006-S3FS`. Disassembly used: `re/003-S3CP.dis`, `re/006-S3FS.dis`.

Proof levels used on every line:
- **byte** - read from the carved words (instruction or data), reproducible with the scripts here.
- **label** - a name from a symbol file (SYMBOL-1-LIST, SYMBOL-2-LIST, FILSYS-SYMBOLS, the S3CP
  ghidra-symbol file). Names are hints only; the S3CP symbol file mixes every overlay.
- **inferred** - my reading of byte-proven code, not checked by running it.

Files in this folder:
- `gen_s3cp_cmdtable.py` -> `cmdtable-L07.generated.md` (the full table, item 1).
- `scan_s3cp_calls.py` -> `command-calls-L07.generated.md` (per-command MON / resident-call list, item 6).

Commands to regenerate (from `versions/L-VSX-500`):

    python re/command-processor/gen_s3cp_cmdtable.py segments/003-S3CP.bin re/003-S3CP.ghidra-symbols.txt re/006-S3FS.ghidra-symbols.txt
    python re/command-processor/scan_s3cp_calls.py segments/003-S3CP.bin re/003-S3CP.ghidra-symbols.txt <L07>/SYMBOL-1-LIST.SYMB.TXT <L07>/SYMBOL-2-LIST.SYMB.TXT <L07>/FILSYS-SYMBOLS.SYMB.TXT

(`<L07>` = `SINTRAN/NPL-SOURCE/SYMBOLS/L07`.)

## 1. The command table 3COMT

- Start `052077B` [byte: the first record's name pointer gives `RECOVER`; label `3COMT`].
  The start address is NOT a literal anywhere in S3CP code [byte: no word `052077` except inside
  text at `034731`]; the dispatcher gets the table address from frame cell `B-75` (section 5).
- 4 words per record [byte: lookup loop steps `AAX 4` at `035422`].
- **End: the first record whose word 0 is `177777`** [byte: loop at `035362`-`035371` loads word 0
  and leaves on `-1`]. That is record `054077`, so the table holds **256 records, 052077-054076**.
  The 177777/other words after `054077` are not part of the table [inferred from the loop].
- Word 0 = name pointer, a WORD address; names are packed 2 chars/word and end with `'`
  [byte]. Several spare records point at `054130` (an empty name, a lone `'`) with routine
  `073527` (label `CCDUM`) [byte; "spare" is inferred].
- Word 1, three kinds [byte, all decided by the dispatcher code at `051637`-`051730`]:
  - `000000` - routine in S3CP, called directly `JPL I ,B -177` (`051717`).
  - `177777` - routine in 006-S3FS, called through resident `FILSYS 016561B` with the inline
    argument `046135B` (`CMMON`) - `051724`-`051726`.
  - anything else (below `177000B`) - **pointer to a parameter list** in S3CP. Word 2 is then
    below `400B` and is a **MON number**: the dispatcher reads up to 5 parameters (one per list
    word, list ends at 0) through `035700` (label `GPAR`) into `B-137`.., then builds the word
    `153000B + n` (`MON 0` + n, literal at `051750`) and runs it with `EXR ST` (`051713`).
    Sixteen commands work this way, e.g. `RT`=MON 100B, `SET`=101B, `ABSET`=102B, `INTV`=103B,
    `CONCT`=106B, `DSCNT`=107B, `PRIOR`=110B, `CLADJ`=112B, `FIX`=115B, `UNFIX`=116B,
    `PRSRV`=124B [byte]. That these are the manual's MON numbers for the same names is label-level
    agreement, and it matches.
  - The parameter list words point at prompt texts, e.g. RT's list at `060227B` = `032353`
    ("...RT-PROGRAM (NAME OR ADDRESS (OCT)): '") then `0` [byte]. The first two characters of
    each prompt ("R ", "ID", "GG") look like a parameter-type code [inferred, not decoded].
- Word 2 = routine address (or MON number, above).
- Word 3 = class 0/1/2. **Rule: the command runs only if frame cell `B-141` >= class**
  (`051646`-`051651`: `LDA class; LDT B-141; SKP IF DT GRE SA`) [byte]. Otherwise error path
  `052054`: `MON 64` (ERMSG) with error number `342B` (literal `052076`) [byte]. What `B-141`
  holds (user=0 / RT-privileged=1 / SYSTEM=2) is [inferred] from which commands have class 2
  (STOP-SYSTEM, ...).
- Routine word `0` -> message "$COMMAND NOT IMPLEMENTED" (`051652`-`051655`, text `051574`) [byte].

Notable rows [byte]: `RT-LOADER` is built-in S3CP code (`071325`, class 1), not a program file;
`ABORT` is S3CP `052007` class 1; `RECOVER` is record 0 (`070134`); `CREATE-FILE`, `DELETE-FILE`
and most file commands are flag `177777` (S3FS).

## 2. The lookup (COMAB 035344B) and what happens on no match

Two entries [byte]: `035344` sets `B-175 := 1`, `035351` (label `ABLOO`) sets `B-175 := 0`.
With `B-175 = 1` a record whose class word has bit 15 set is skipped (`035372`-`035376`).
Loop per record [byte]: save input pointer, call the name compare (`035457`, label `ABL1`),
result:
- compare returns 0 -> immediate return with this record (taken as exact match [inferred]);
- returns 1 -> a partial match: first one remembered (`B-200 := 0`, `B-177 := X`), a second one
  sets `B-200 := -2`;
- else next record.
Returns `B-200` in A (`-1` none, `0` one, `-2` more than one) and the record in X/T [byte for the
cells; the exact register on return is inferred]. The character class test at `035434`
accepts `A-Z`, `0-9` and `*` [byte]; `-` is therefore a separator, which fits SINTRAN's
"LI-FI" style abbreviation per hyphen part [inferred - compare body `035457`.. not fully read].

Dispatcher SINCO `051611` [byte]:
- `X := B-75`, call `COMAB 035344`.
- A = `-1` (no command) -> `X := 144744` (literal `051736`), call **`070134` = the RECOVER
  routine** (pool `051737`), then return through `027417`. So an unknown word is handed to
  RECOVER [byte]; that RECOVER then treats it as a program/subsystem name is [inferred].
- A not 0 and not -1 (ambiguous) -> `052050`: `MON 64` with error number `341B` (literal `052074`)
  [byte]. The text of ERMSG 341B/342B was not looked up.
- A = 0 -> class test, then the three kinds of word 1 (section 1).

Strings present in S3CP [byte]: "ILLEGAL COMMAND" `031073`, "NO SUCH COMMAND" `034655`,
"NO SUCH REENTRANT SEGMENT" `032754`/`033076`, "AMBIGUOUS SUBSYSTEM" `033350`. Who prints the
first two is NOT yet found.

Second lookup site (`051160`-`051350`, inside the code after the label `F1U2O`) [byte]:
- `X := 044002` (literal `051256`), call `ABLOO 035351` - a table at `044002` read with the
  alternate page table (`BSET ZRO/ONE SSPTM` around each read), 4-word records.
- found: index = (record-044002)/4 (`051171`-`051173`), class from a parallel 1-word table at
  `045503`+index (pool `051260`), compared with `B-141` the same way as above.
- ambiguous (-2): message pointer `033350` = **"AMBIGUOUS SUBSYSTEM"** -> so **the table at
  `044002` is the reentrant-subsystem table** [byte for the message; table identity inferred].
- none: `036667` (label `SRCHI`) is called at `051225`, then a `MON 50` (OPEN) at `051243` with
  type `'` handling around it - this is the program-file path [inferred].
- **Order so far: built-in command (3COMT) -> RECOVER routine -> (inside it, inferred) reentrant
  table `044002` -> file.** Not proven: that `051160` is reached from `070134`.

## 3. Reentrant subsystem table - partial

- In memory: address `044002` in the alternate-page-table space, 4-word records, class array at
  `045503` [byte for the code that reads it; inferred that this is the table].
- Not done: record layout beyond the name pointer; on-disk copy; the writers (DUMP-REENTRANT,
  DUMP-PROGRAM-REENTRANT, DELETE-REENTRANT, LIST-REENTRANT); start via REENT `067623B`.

## 4. RT, ABORT, RT-LOADER - partial

- `RT` = record `052203`: MON 100B with one parameter "RT-PROGRAM (NAME OR ADDRESS (OCT))"
  [byte]. The command body is the MON call itself - the RT-description work is in the MON 100B
  worker, not in S3CP.
- `ABORT` = S3CP routine `052007`, class 1 [byte]; body not read.
- `RT-LOADER` = S3CP routine `071325`, class 1 - built in, not a program file [byte]. Where RTFIL
  is read: not found yet.

## 5. FILSYS -> CMMON -> routine

- S3CP side [byte]: `051724 LDX ,B -177` (routine address), `051725 JPL I 25` -> `016561` (FILSYS,
  resident), with the next word `051726 = 046135` as an inline argument (CMMON); return skips it.
- S3FS side, CMMON `046135` [byte]: stores A, does housekeeping calls, then
  `046160 LDX ,B 0` / `046164 JPL ,X 0` - it calls the routine whose address is in cell `B+0`.
  That FILSYS put the caller's X into `B+0` is [inferred]; FILSYS (resident commoncode) was not
  disassembled.

## 6. Per-command MON calls and resident calls

`command-calls-L07.generated.md`, one row per command. Method and its limits:
linear scan from the routine address until `EXIT` or `JMP I ,B -36`, max 300 words, following S3CP
callees 3 levels deep. **This over-counts** (a shared error/OPEN helper puts MON 50 and MON 64 in
81 rows) and **under-counts** (jumps past the end of the scan, S3FS routines not scanned, callees
past depth 3 counted in the last column). Treat as a checklist to verify, not a proof.

Totals over all S3CP commands (byte-level instruction words, inferred reachability):
- MON numbers seen: 64, 50, 122, 43, 164, 123, 1, 104, 113, 152, 105, 111, 157, 151, 140, 200,
  120, 60, 317, 2, 11, 66, 167, 100, 316, 3, 4, 124, 237, 65, 144, 135, 137, 136; plus the 16
  MON-type commands in section 1.
- Calls below 030000B (most-used first): S3IMED `027222 CREAD`, `026060 EDIT`, `027032 TCI`,
  `027245 CWRIT`, `027321 SCAB`, `026777 TCO`, `026750 CRLF`, `027235`, `027314 BACK`, `026766 TCO2`,
  `027227`; resident `010376 LOGPH`, `004414`, `004273`, `015013 GET1L`, `004475 XGTDF`,
  `004116`, `004177`, `022157 FSEMA`, `010610 BRELE`, `015016 PUT1L`, `000215` (error/ERRFATAL),
  `011016 FREXQ`, `017471 FIBCK`, `010563 BRESE`, `010760`, `011312 ANTIJ`, `016561 FILSYS`,
  `013244 RSATE`, `004735`, `017514 GBTIN`, `015435 CHKAD`, `017343 GBPIU`, `006652 XQCOP`,
  `014750 ABADM`, `002406 LODX`, `021140 LAMDI`, `016427 SMCAL`, `017427`, `004515 XSTDF`,
  `016113 CMTNO`, `013631`, `021154`, `021161`, `006625`, `004762`, `010500 LOCK`, `010506 UNLOC`,
  `016046`, `020036 RCTMO`, `002010`, `007763` [addresses byte, names label].

## 7. What a "BAK" in sintranx would need (S3CP on an emulated ND-100, ndmonlib for MON)

Places where S3CP leaves its segments without a MON call:
1. **Resident subroutine calls** - the ~45 addresses in section 6 (queue handling `FREXQ`,
   `TOWQU`, reservation `BRESE`/`BRELE`, `LOCK`/`UNLOC`, datafield get/put `XGTDF`/`XSTDF`,
   `GET1L`/`PUT1L`, file-system entry `FILSYS`, `FSEMA`, `LOGPH`, error `000215`). Each needs
   either the real resident code (commoncode carve) plus the data it touches, or an exact
   replacement. Needs: SINTRAN's resident data structures (RT descriptions, queues, datafields).
2. **S3IMED (041)** - terminal line editing; reads the terminal with MON 1-4 [from the brief], so
   it can run as-is if it is mapped at `026000B`.
3. **Alternate page table** - 204 `BSET ZRO/ONE SSPTM` words: tables (3COMT via `B-75`, the
   reentrant table `044002`, parameter lists) are read through the alternate page table [byte].
   Needs: two page tables set up the way SINTRAN maps the command segment.
4. **`TRR PCR`** at `047371`, `047401`, `050602`, `050612`, `107443` and **`IOXT`** at `060721`,
   `065235`, `100727`, `101255`; `IRW 20`/`IRR` (register block of other levels) at `030152`,
   `041157`, `041676`-`042330`, `102041`, `106011`, `112675`-`112676` [byte for the instruction
   words; that each is reached code and not data is inferred]. Needs: privileged-mode CPU,
   PCR/level register blocks, and whatever device those IOXT address.
5. **Frame cells SINTRAN must have set**: `B-75` (command table address), `B-141` (user class),
   `B-145` input pointer, `B-142..-144`, `B-137..` parameters, `B+0` (FILSYS/CMMON) [byte that
   they are read; their setter is the background-program start-up, not found].
6. **`EXR` of a built MON word** (`051713`) - fine under ndmonlib as long as MON 100B-124B etc.
   are implemented there.
7. **RT-description fields** - not reached in S3CP directly as far as read; RT/ABORT go through
   MON calls or resident routines [inferred].

Plain judgement: running S3CP for real needs much more than ndmonlib. It needs the ND-100 in
privileged mode with SINTRAN's two-page-table mapping, the resident common code (at least the
~45 routines above) and the resident data they walk (RT descriptions, queues, datafields,
segment table), and the background program's frame set up. The cheap part is MON calls and
S3IMED. In practice it is close to booting a cut-down SINTRAN; a narrower first step would be
the 16 MON-type commands plus commands whose rows in section 6 show only S3IMED calls.

## What is left (stop rule reached)

- Decode the compare body `035457`.. (abbreviation rule exact) and the ERMSG texts 341B/342B.
- Prove the call path SINCO -> `070134` (RECOVER) -> `051160` and the file lookup `SRCHI 036667`.
- Reentrant table: layout, disk copy, writers, start via REENT `067623B`.
- ABORT body, RT-LOADER and where RTFIL is read.
- FILSYS `016561B` in commoncode, to prove what it puts in `B+0`.
- Who sets `B-75`, `B-141` at BAK start.
- Scan S3FS routines for section 6 (they are listed as "not scanned").
