# MODE test vectors: job files and the exact output of SINTRAN III

Measured by Claude on lane 2: SINTRAN III VSX/500 L on the nd100x emulator with its emulated ND-5000, a
private copy of nd100x's `ND5000.IMG`, user LANE2 at terminal 1, files put with `ndtool --put`, run with
nd-lang `tools/image/lane2-commands.sh`. No real ND hardware. Bytes shown with bit 7 cleared unless said;
`\r` CR, `\n` LF, `\t` TAB. "Output" is the job's output file taken back off the pack, byte for byte.

The job files are written with **even parity** (bit 7 set where the 7-bit code has an odd number of ones),
as SINTRAN's own text files are, unless a vector says otherwise.

## Set Q (2026-12-09, this carve)

| Vector | Command | Job file(s) | Output | Shows (routine) |
|---|---|---|---|---|
| Q1 | `MODE MQA,"OQA"` | MQA `@CC QA\r@MODE MQB\r@CC QA END\r`; MQB `"OQB"\r@CC QB\r` | `\r\n@CC QA\r\r\n\r\n@MODE MQB\r\r\nOUTPUT FILE: "OQB"\r\r\n\r\nILLEGAL COMMAND\r\n *** BATCH JOB ABORTED ***\r\n\r\n`; no OQB made | the OUTPUT FILE question reads the **new** input MQB (MODE `102640` before `102644`); a question in a job takes a command line, so an answer without `@` is ILLEGAL COMMAND and aborts (GCOM `035641`); the abort text goes to the outer output |
| Q1t | `MODE MQA,TERMINAL` | as Q1 | the same lines at the terminal | the same |
| Q2 | `MODE MQC,"OQC"` | MQC `@CC QC\r@MODE MQD,\r@CC QC END\r`; MQD `@CC QD\r` | `\r\n@CC QC\r\r\n\r\n@MODE MQD,\r\r\n\r\n@CC QD\r\r\n\r\n@CC QC END\r\r\n\r\n\r\n` | an empty output parameter in a job is the job's current output (`102660`-`102666`); the end of the inner job prints nothing of its own and the outer output file is not closed (NWBPA `042452`) |
| Q3 | `MODE MQE,"OQE"` | MQE `@CC E1\r   \r@cc e2\r@CC\tE3\r\t@CC E4\r@CC NOTRUN\r` | `\r\n@CC E1\r\r\n\r\n   \r\r\n@cc e2\r\r\n\r\n@CC\tE3\r\r\n\r\n\t@CC E4\r\r\n\r\nILLEGAL COMMAND\r\n *** BATCH JOB ABORTED ***\r\n\r\n` | a line of spaces is echoed and passed over, lower case runs, TAB inside a line is a space, TAB first is not `@` (GCOM, TCI) |
| Q3t | `MODE MQE,TERMINAL` | as Q3 | the same at the terminal | |
| Q4 | `MODE MQF,"OQF"` | MQF raw octal: `@CC F1` with parity, then `215 015 012`, then `@CC F2\r` with parity | raw octal `215 012 300 303 303 240 306 261 215 215 012 215 012 015 215 012 300 303 303 240 306 262 215 215 012 215 012 215 012`, i.e. `\r\n@CC F1\r\r\n\r\n\r\r\n@CC F2\r\r\n\r\n\r\n` | a parity CR (`215`) ends the line (TCI `027065`); the bare CR that follows is skipped by GCOM but **echoed as it is in the file, `015` without parity**, then CR LF; the LF never reaches GCOM |
| Q4t | `MODE MQF,TERMINAL` | as Q4 | the same at the terminal | |
| Q5 | `MODE MQG,TERMINAL` | MQG `@MODE MQG,TERMINAL\r` (the file runs itself) | at the terminal: `@MODE MQG,TERMINAL` echoed 11 times, each followed by an empty line, then `\r\n MODE STACK OVERFLOW\r\n *** BATCH JOB ABORTED ***\r\n\r\n` | 11 jobs can be open, the 12th MODE overflows: the limit M[`145444`] is 20 (decimal) words, 10 saved levels; overflow text `102510`, then JABOR |

Transcript and files of this run: kept only for the run (`/tmp`), the bytes above are copied from them.

## Earlier lane-2 vectors (nd-lang docs/measurements/sintran-command-lines-2026-12-02.md section 3)

Mode files MMA to MML and MP1 to MP8 with their exact output: a line without `@`, a missing inner file
(MMB: `\r\nNO SUCH FILE NAME\r\n\r\n *** BATCH JOB ABORTED ***\r\n\r\n`), a last line without CR (MMF: echoed,
not run), LF line ends (MMG: one line, nothing runs), CR LF line ends (MMH: run), an empty file (MMI:
`\r\n\r\n`), questions inside a job (MMK, MP1-MP8). They are the same rules as the routines here; MP6 (`@MODE MPI`
with MPI an empty file) is Q1 with the answer taken from the outer file once the empty inner file ended.

## The 8 COSMOS mode files (`SYSTEM` user of the sintranx test root, read only)

These are real ND job files. Their output on real SINTRAN needs the COSMOS programs installed, which the
lane-2 pack has not, so **no output was measured**; what the carve says each line does:

| File | Line ends | What the carve says |
|---|---|---|
| COS-COSP-VSX-E02 | CR LF, no parity | `@cc` lines run as CC (TCI makes capitals); `@RT-loader` starts RT-LOADER, whose lines (CHANGE-RT-DESCRIPTION ... EXIT-LOADER, no `@`) are read by the program by MON 1 on file 1 = the job file; after EXIT-LOADER the job is at its end |
| COS-DEF-PRIN-E02 | CR LF | `@(COSMOS-BASIC)COS-SPOO-SER` starts the program; every other line (Help, Def-pri, ex) is its input |
| COS-FA-SERV-E04 | CR LF | `@FS-ADMINISTRATOR` reads SELECT-FSA, START-SERVER, EXIT; then `@SET-UNAVAILABLE` at command level |
| COS-FAU-VSX-E03 | parity CR then CR LF (`\r\r\n`), part with parity | every line ends in a parity CR; the bare CR after it is passed over by GCOM at command level (an extra echoed empty line, vector Q4), but **a program reading its lines gets it**: RT-LOADER after `READ-BINARY ...` reads `\r` (an empty line), then `Y` - [not measured what RT-LOADER does with the empty line]; `@SINTRAN-SERVICE-PROGRAM` then gets `@SEGMENT-WRITE-PROTECT 22` and `@EXIT` as its input lines, `@` included - how it treats the `@` is [not measured] |
| COS-FSART-E02 | CR LF | as COSP |
| COS-HENT-E04 | `\r\r\n`, parity | command lines only, nested `@MODE (COSMOS-BASIC)...:MODE,,,` (empty output = the current output, `102660`); a line of `\r\r\n` alone is passed over |
| COS-START-E04 | `\r\r\n`, parity | command lines and nested MODE |
| COS-XFTRA-E02 | CR LF | `@ENTER RT,,,10` (in a MODE job, not batch: see BATCH-103047.md, not walked); RT-LOADER lines including `YES`; an empty line `\r\n` at command level is passed over; `@LOOK S XFTRAD` reads `61465/1241`, `61641/74`, `.` |

Open: whether a program reading file 1 gets the bare CR of a `\r\r\n` line end (it is a real byte in the
file and only GCOM skips CRs). A lane-2 vector with a program that prints what it reads is needed.
