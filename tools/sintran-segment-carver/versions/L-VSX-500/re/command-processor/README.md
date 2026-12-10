# SINTRAN III L07 command processor (segment 003-S3CP) - index

Carve of the command processor that every background program (BAKnn) runs. Base `030000B`, carve
`segments/003-S3CP.bin`; line reading in `041-S3IMED` (base `026000B`); file commands in `006-S3FS`.

Marks used in every file: **[byte]** read from the carved words in order; **[label]** a name from a
symbol file (only a hint); **[inferred]** a reading of byte-proven code, not run; **[not known]**.
Addresses are proven by bytes, names are not.

| File | Contents |
|---|---|
| `COMMAND-PROCESSOR-CARVE-2026-12-03.md` | first pass: 3COMT table, dispatcher overview, per-command call lists, what a BAK in sintranx would need |
| `ITEM1-MAIN-COMMAND-LOOP.md` | the calling convention (3ENTE/3LEAV, locals B-200..B-170), the loop OPCOR/OPCOM `050273`/`050316`, line reader GCOM `035567`, dispatcher SINCO `051611` step by step |
| `ITEM2-NAME-COMPARE-COMAB.md` | CLASS `035434`, the compare ABL1 `035457`, the table walk COMAB/ABLOO `035344`/`035351`: the exact abbreviation rule, ambiguous and unknown |
| `ITEM3-ILLEGAL-COMMAND-AND-ERRORS-341-342.md` | ILLEGAL COMMAND printer `066755`, errors 341B (ambiguous) / 342B (class) / 343B, where B-141 comes from |
| `ITEM4-MODE.md` | MODE `102555`: the input/output file switch, the MODE stack, end of file, what aborts a mode job |
| `ITEM5-BATCH.md` | BATCH / APPEND-BATCH: what is proven (B-103 = 1, batch end and abort texts); most of it still open |
| `ITEM6-PROGRAM-START-RECOVER.md` | an unknown word -> RECOVER `070134` -> reentrant table `044002` -> program file (last step not read) |
| `REENTRANT-START/` | a found subsystem: S3CP `070213`, resident `021140` and `014164` (MON 167), lane-2 measurements of the registers, the start and restart words and the class check |
| `S3CP-PARSER/` | the whole path from `@` to a command body for a port: line editor EDIT, GCOM, lookup, the two parameter readers GPAR (S3CP) and CLPAR (S3FS), COLFI, RECOVER, CC, error-text table, test vectors, differences with ndmonlib. Corrects ITEM1 sections 3 and 4 (GCOM's two paths were swapped; SINCO looks the word up from position 0) |
| `cmdtable-L07.generated.md` | 3COMT, all 256 records (from `gen_s3cp_cmdtable.py`) |
| `command-calls-L07.generated.md` | per-command MON and resident calls, crude scan (from `scan_s3cp_calls.py`) |

## Routines that can run as real code on an emulated ND-100 (self-contained)

"Self-contained" = no call into resident SINTRAN, no monitor call, no privileged I/O instruction.
The only special instruction left is `BSET ZRO/ONE SSPTM` (the PTM status bit that picks the page
table for data reads); with both page tables mapping the same memory it changes nothing.

| Routine | Address | Needs |
|---|---|---|
| CLASS (letter/digit/`*` test) | S3CP `035434`-`035456` | nothing |
| ABL1 (compare one name) | S3CP `035457`-`035563` | S3IMED loaded; frame B = `144200`, B-37 = `027346`, B-36 = `027430` [values inferred], B-116 stack pointer |
| COMAB (walk the command table) | S3CP `035344` | as ABL1, X = table (`052077`) |
| ABLOO (walk, no skipping) | S3CP `035351` | as COMAB, plus reads resident word `004325` (no call) |
| 3ENTE, 3LEAV, LEAV2, LEAVX, L3EAV | S3IMED `027346`, `027430`, `027417`, `027404`, `027371` | B-116 stack, B-153/B-150 scratch |
| CREAD, OREAD, O1REA, CWRIT, OWRIT, BACK, SCAB | S3IMED `027222`, `027227`, `027235`, `027245`, `027252`, `027314`, `027321` | buffers in B-143/B-145 and B-142/B-144; CREAD's overflow branch at index 150 prints through B-35 |

Not self-contained: the loop, GCOM (terminal path), SINCO, MODE, BATCH, RECOVER, the ILLEGAL COMMAND
printer.

## Still open (summary; details in each file)

- S3IMED EDIT `026060`: how a mode/batch job line is read (the key missing piece for items 4 and 5).
- The error-number -> text index in `014-S3ERRP` (texts of 341B/342B/343B are only adjacent strings).
- Resident `015772` (JABOR): what it does after ILLEGAL COMMAND / in a job.
- BATCH and APPEND-BATCH bodies; the code that sets B-103 := 1 (`0617xx`).
- RECOVER: program-file path and the resident routines read (`S3CP-PARSER/RECOVER-AND-CC.md` sections 2a,
  2b; B-174 is set by the entry: 0 `(`, 1 unknown word, 2 PLACE-PROGRAM, 3 the log-in start `070575`).
  Not read: `004735`, `002063`, `004116`, `014220` (the loader's helpers). Reentrant start: `REENTRANT-START/`.
- APPEND-BATCH and the queue ring: `MODE-BATCH/APPEND-BATCH-103354.md` (outline, partly read); the batch
  log-in sits after LOGIN `060616` (B-103 := 1 at `061721`), its entry and who reads the queue: not read.
- Lane-2 bytes for E1 (MODE jobs, batch jobs, program start), recorded with sintranx `tools/bak_compare.py`:
  nd-lang `tests/bak-corpus/` (nd-lang 262e9908; batch1 recorded twice, nd-lang 4f8109a8).
- Who sets B-35, B-36, B-37, B-40, B-75 and B-140 (all zero in the carve).
- Lane 2 vs bytes: "space after @ runs nothing" (job path) against SCAB skipping spaces (terminal path);
  lower case accepted on lane 2 against CLASS accepting only `A-Z`.
