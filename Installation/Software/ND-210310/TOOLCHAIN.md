<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# PLANC-500: files, install and state

PLANC for ND-500 (ND-210310), ND-500, versions G00 (in use); H00 (floppy, not used).

The ND-500 PLANC compiler PLANC-500-G00, a :DOM on ND5000.IMG, with its run-time library PLANC-LIB and the monitor call library MON-CALL-LIB-A00. It is the oracle the nd-lang PLANC compiler is compared against, byte for byte.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs, byte-equal**. nd500x --monitor: compile, link (LINKER-B01 with the PLANC auto job) and run work; the NRF of the probes G421 and G421P is byte-equal to lane 2. nd-lang's oracle script planc500-oracle.sh runs it. File and terminal I/O (probes GIO1-GIO3: OUTPUT to the terminal and to a new file, 2B/1B on the file, INPUT 'A80' to the end and past it): output, written files and console bytes equal to lane 2. Evidence: nd-lang docs/plan-monitor-calls.md M6b (PLANC-500-G00 row); nd-lang tools/oracle/README.md; nd-lang docs/measurements/planc-cobol-io-2026-12-01.md section 1. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. ND5000.IMG has PLANC-500-G00 and PLANC-LIB on SYSTEM; the nd-lang probes compile and run there. Evidence: nd-lang docs/measurements/nc-hello-2026-11-30.md section 4 (probes G42A-G42C). |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)PLANC-500-G00:DOM` | 1050031 | `b55b3134315b6a85a0ce6215c723bc0b` | binary | n/a | The compiler. |
| `(SYSTEM)PLANC-LIB:NRF` | 16350 | `df9daeb9733969b6a388f08a6e872b80` | binary | n/a | PLANC run-time library (F00 by its shell name), loaded by the PLANC auto job. |
| `(SYSTEM)PLANC-LIB-B:NRF` (origin not known) | 18465 | `171b5a56739258681fc976d8085b6d49` | binary | n/a | An older PLANC library in the shell root; origin not known (see faults). |
| `(SYSTEM)MON-CALL-LIB-A00:NRF` | 7923 | `4ce5407fe3c0486f3e5e42582c961361` | binary | n/a | Monitor call library for PLANC programs (product 210913). |
| `(SYSTEM)MON-CALL-NAMES-A:DATA` | 7379 | `2723b9400d0f3bf6e17d669d6c5e5233` | text | mixed | Names of the monitor calls, read by the compiler for MONITOR_CALL. |
| `(FLOPPY-USER)PLANC-500-H00:PSEG` | 166530 | `fc916a7ffe8772ccd18730472ca216bf` | binary | n/a | The later H00 compiler (with :DSEG, :LINK, DESCRIPTION-FILE and PLANC-LIB-H00 on the same floppy). Not used. |

### Where each file comes from and where the shell has it

- `(SYSTEM)PLANC-500-G00:DOM`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/PLANC-500-G00:DOM`
  - shell root: nd500users: `SYSTEM/PLANC-500-G00.DOM`
- `(SYSTEM)PLANC-LIB:NRF`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/PLANC-LIB:NRF`
  - shell root: nd500users: `SYSTEM/PLANC-LIB.NRF`
  - shell root: nd500users: `SYSTEM/PLANC-LIB-F00.NRF`
- `(SYSTEM)PLANC-LIB-B:NRF`
  - from nd500users: `SYSTEM/PLANC-LIB-B.NRF`, the only copy found
  - shell root: not installed there
- `(SYSTEM)MON-CALL-LIB-A00:NRF`
  - from archive: `images/ee9a9b4fca692a18e9de5b7b1be9a3ff/210913A00-XX-01D.img.gz`, volume `210913A00-XX-01D`, as `FLOPPY-USER/MON-CALL-LIB-A00:NRF`
  - shell root: nd500users: `SYSTEM/MON-CALL-LIB-A00.NRF`
- `(SYSTEM)MON-CALL-NAMES-A:DATA`
  - from archive: `images/ee9a9b4fca692a18e9de5b7b1be9a3ff/210913A00-XX-01D.img.gz`, volume `210913A00-XX-01D`, as `FLOPPY-USER/MON-CALL-NAMES-A:DATA`
  - shell root: nd500users: `SYSTEM/MON-CALL-NAMES-A.DATA`
- `(FLOPPY-USER)PLANC-500-H00:PSEG`
  - from archive: `images/43b6e5ef9f6f5b85c9cac14833ce69c4/ND-210310H00-XX-01D.img.gz`, volume `210310H00-XX-01D`, as `FLOPPY-USER/PLANC-500-H00:PSEG`
  - shell root: not installed there

## Install on SINTRAN III

No install floppy for G00 was found; the copy in use is on ND5000.IMG, user SYSTEM. The archive
has the later floppy `210310H00-XX-01D` (PLANC-500-H00 as :PSEG/:DSEG/:LINK with a DESCRIPTION-FILE,
and PLANC-LIB-H00:NRF); it has not been installed or run in this work.

Needed on SYSTEM: PLANC-500-G00:DOM, PLANC-LIB:NRF (the PLANC auto job does
`SPECIAL-LOAD (SYSTEM)PLANC-LIB`), MON-CALL-LIB-A00:NRF and MON-CALL-NAMES-A:DATA (a program that
uses MONITOR_CALL needs both: without the names file the compiler says
`THE MON-CALL-NAMES FILE WAS NOT FOUND`), and the ND Linker with LINKER-AUTO-PLNC:JOB.

Compile with the listing in a file, not on the terminal (a bare list name overwrites the source;
use `OPTION OBLIST ON`; nd-lang memory "PLANC-500 compile traps"). The source goes in with even
parity (`ndparity COPY-IN`), as SINTRAN stores text.

## Copy out to the shell root

```
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/PLANC-500-G00:DOM' ND5000.IMG
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/PLANC-LIB:NRF' ND5000.IMG
```
then copy into `~/ND500USERS/SYSTEM/`. `populate-system.sh` checks that PLANC-500-*.DOM,
LINKER-AUTO-PLNC.JOB, PLANC-LIB*.NRF, MON-CALL-LIB-A00.NRF and MON-CALL-NAMES-A.DATA are there and
fails loudly when one is missing (PLANC-LIB is not copied by the script; it came from a disk image).

## Manuals

- [ND-860117-6-EN PLANC - User Guide and Reference Manual](../../../Reference-Manuals/ND-860117-6-EN%20PLANC%20-%20User%20Guide%20and%20Reference%20Manual.md)
- [ND-60.117.5 PLANC Reference Manual](../../../Reference-Manuals/ND-60.117.5%20EN%20PLANC%20Reference%20Manual.md)

## Known faults and open questions

- Faults of the real compiler are listed in nd-lang docs/real-compiler-faults.md.
- `~/ND500USERS/SYSTEM/PLANC-LIB-B.NRF` (18465 bytes) matches no image read; HD00 has a PLANC-LIB-B:NRF of 18466 bytes with other bytes. Where the shell copy came from is not known.

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
