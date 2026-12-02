<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# FORTRAN-500 K02: files, install and state

FORTRAN for ND-500 (ND-210190), ND-500, versions K02.

The ND-500 FORTRAN compiler, an old-format domain (:PSEG, :DSEG, :LINK and a DESCRIPTION-FILE), with its run-time library FORTRAN-LIB-K02 and the trap handler library EXCEPT-LIB-D02.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs**. nd500x --monitor (nd500x c51f895, ndmonlib 060a532), compiler installed in `~/ND500USERS` DOMAIN-USER from HD00_imaged.img, run as user DOMAIN-USER: program F5IO (terminal input, OPEN STATUS='UNKNOWN', write and read back a data file) compiles with an NRF byte-equal to lane 2, links, and runs with terminal output and data file equal to lane 2. Fixed on the way: 1B on device 0 parity, 12B ending the command line (double FTN: prompt), typed-ahead bytes after the linker (316B), and 50B with a file number given (174B). Evidence: nd-lang docs/measurements/fortran500-2026-12-02.md. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. Installed with ND's own installer IN-FORT-XX-K02:PROG on a copy of the COBOL-500 lane-2 pack (nd100x tools/installs/fortran-500-k02/install.py): the compiler starts as standard domain FORTRAN-500-K02 ("ND-500 ANSI 77 FORTRAN COMPILER - 210190K02") after the install and after a second boot, and F5IO compiles, links and runs there (run as DOMAIN-USER). The earlier pack with the HD00_imaged.img files put on with ndtool (`~/lane2-packs/fortran500/FORTRAN500.IMG`) runs it too. Evidence: nd-lang docs/measurements/fortran500-2026-12-02.md; nd100x tools/installs/fortran-500-k02/install.py. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(DOMAIN-USER)FORTRAN-500-K02:PSEG` | 309413 | `e651f66cb34e185bb61898a84c74b455` | binary | n/a | Program segment of the compiler, as installed on HD00 (differs from the floppy copies). |
| `(DOMAIN-USER)FORTRAN-500-K02:DSEG` | 548865 | `238d76bd83f638d81038a62ddd9683a9` | binary | n/a | Data segment of the compiler. |
| `(DOMAIN-USER)FORTRAN-500-K02:LINK` | 18561 | `ac084179c66de49e4cd92522d2a40a52` | binary | n/a | Link information of the compiler domain. |
| `(DOMAIN-USER)DESCRIPTION-FILE:DESC` | 22528 | `fda44fe71912d86bf5f1af22fb5c1fc5` | binary | n/a | Domain table of DOMAIN-USER on HD00; names FORTRAN-500-K02 and its segments. |
| `(SYSTEM)FORTRAN-LIB-K02:NRF` | 104134 | `4ee216a60f52534a24fcaeb085aa9d1b` | binary | n/a | FORTRAN run-time library; the auto job loads it as (SYSTEM)FORTRAN-LIB. |
| `(SYSTEM)EXCEPT-LIB-D02:NRF` | 19013 | `ffe9771e3cd3dd00d05350afc551f3b5` | binary | n/a | Trap handlers named by the FORTRAN auto job (product 210511, floppy 210511D02-XX-01D). |
| `(FLOPPY-USER)IN-FORT-XX-K02:PROG` | 193658 | `98a633a571368e6b5aff783719e21bd8` | binary | n/a | The installer, with :INIT and :RSRC on the same floppy; run on lane 2 by nd100x tools/installs/fortran-500-k02/install.py. |

### Where each file comes from and where the shell has it

- `(DOMAIN-USER)FORTRAN-500-K02:PSEG`
  - from image: `HDD/HD00_imaged.img`, as `DOMAIN-USER/FORTRAN-500-K02:PSEG`
  - from archive: `images/7cde7e416ca1ec59c9698dc06896d4a0/ND-disk-00093.img.gz`, volume `210190K02-XX-01D`, as `FLOPPY-USER/FORTRAN-500-K02:PSEG`, md5 here `cb614fc8eeba166b165ba50350408252`, floppy copy differs
  - shell root: not installed there
- `(DOMAIN-USER)FORTRAN-500-K02:DSEG`
  - from image: `HDD/HD00_imaged.img`, as `DOMAIN-USER/FORTRAN-500-K02:DSEG`
  - from archive: `images/7cde7e416ca1ec59c9698dc06896d4a0/ND-disk-00093.img.gz`, volume `210190K02-XX-01D`, as `FLOPPY-USER/FORTRAN-500-K02:DSEG`
  - shell root: not installed there
- `(DOMAIN-USER)FORTRAN-500-K02:LINK`
  - from image: `HDD/HD00_imaged.img`, as `DOMAIN-USER/FORTRAN-500-K02:LINK`
  - from archive: `images/7cde7e416ca1ec59c9698dc06896d4a0/ND-disk-00093.img.gz`, volume `210190K02-XX-01D`, as `FLOPPY-USER/FORTRAN-500-K02:LINK`
  - shell root: not installed there
- `(DOMAIN-USER)DESCRIPTION-FILE:DESC`
  - from image: `HDD/HD00_imaged.img`, as `DOMAIN-USER/DESCRIPTION-FILE:DESC`
  - shell root: not installed there
- `(SYSTEM)FORTRAN-LIB-K02:NRF`
  - from archive: `images/7cde7e416ca1ec59c9698dc06896d4a0/ND-disk-00093.img.gz`, volume `210190K02-XX-01D`, as `FLOPPY-USER/FORTRAN-LIB-K02:NRF`
  - from image: `HDD/HD00_imaged.img`, as `SYSTEM/FORTRAN-LIB-K02:NRF`
  - shell root: nd500users: `SYSTEM/FORTRAN-LIB-K02.NRF`
- `(SYSTEM)EXCEPT-LIB-D02:NRF`
  - from archive: `images/a1ffea6503f22440d06217873f3c0039/ND-disk-00048.img.gz`, volume `210511D02-XX-01D`, as `FLOPPY-USER/EXCEPT-LIB-D02:NRF`
  - from image: `HDD/HD00_imaged.img`, as `SYSTEM/EXCEPT-LIB-D02:NRF`
  - shell root: nd500users: `SYSTEM/EXCEPT-LIB-D02.NRF`
- `(FLOPPY-USER)IN-FORT-XX-K02:PROG`
  - from archive: `images/7cde7e416ca1ec59c9698dc06896d4a0/ND-disk-00093.img.gz`, volume `210190K02-XX-01D`, as `FLOPPY-USER/IN-FORT-XX-K02:PROG`
  - shell root: not installed there

## Install on SINTRAN III

The floppy `210190K02-XX-01D` has an installer, `IN-FORT-XX-K02:PROG` with `:INIT` and `:RSRC`
(see [ND-210190K02](ND-210190K02/README.md)). It was run on lane 2 on 2026-12-02 by nd100x
`tools/installs/fortran-500-k02/install.py`, as SYSTEM, after `@ENTER-DIRECTORY` of the floppy.
One MESSAGE box, then a main menu "Select module": 1 Get information (user for the files, default
SYSTEM; install FORTRAN-TPS: 1 No, 2 Yes, 3 Only the TPS version), 2 Delete product files
(previous version, former revision, current version), 3 Check environment and resources, 4 Copy
product files, 5 Exit (save the installation parameters?). The default offered is the module
expected next.

Module 3 needs `(SYSTEM)EXCEPT-LIB-D:NRF`; without it: "No (SYSTEM)EXCEPT-LIB-D:NRF !" and "The
environment is NOT OK. You cannot COPY before environment is ok!". That library is product
210511 on its own floppy `210511D02-XX-01D` with no installer; copy `EXCEPT-LIB-D02:NRF` to SYSTEM
first. Module 4, from the installer's own log `(SYSTEM)IN-FORT-XX-K02:LOGG`: `@BACKUP-SYSTEM COPY`
of FORTRAN-LIB-K02:NRF to SYSTEM; in the ND-500 monitor, LINKAGE-LOADER `COPY-DOMAIN
(210190K--01D:FLOPPY-USER)FORTRAN-500-K02 "FORTRAN-500-K02"` (to SYSTEM); mode files
IN-FORT-K02-04..01:MODE; `DEFINE-STANDARD-DOMAIN FORTRAN-500-K02 (SYSTEM)FORTRAN-500-K02`. It then
asks the operator to add that definition to `(SYSTEM)ND500-HENT:MODE`; without it the standard
domain was still defined after a second boot. Installed FORTRAN-500-K02 `:PSEG`, `:DSEG`, `:LINK`
and FORTRAN-LIB-K02:NRF are byte-equal to the floppy 7cde7e41.

The shell uses the install found on `HD00_imaged.img`: user DOMAIN-USER holds FORTRAN-500-K02
`:PSEG`, `:DSEG`, `:LINK` and its `DESCRIPTION-FILE:DESC`; user SYSTEM holds FORTRAN-LIB-K02:NRF and
EXCEPT-LIB-D02:NRF. The FORTRAN auto job (ND's original text, on the ND Linker floppy) must be the job
the linking user gets under `LINKER-AUTO-FORT:JOB`, and it loads `(SYSTEM)FORTRAN-LIB` and
`(SYSTEM)EXCEPT-LIB` (see the linker page [ND-211224](../ND-211224/TOOLCHAIN.md)).

HD00's ND500-HENT:MODE sets up more than the installer does: the domain is defined from
DOMAIN-USER, and the Linkage-Loader gets `SET-AUTO-LINK-SEGMENT (DOMAIN-USER)FORTRAN-LIB-K02
FORTRAN`, `SET-AUTO-LOAD-FILE (SYSTEM)FORTRAN-LIB-K02 FORTRAN` and `SET-AUTO-LOAD-FILE
(SYSTEM)EXCEPT-LIB-D02 FORTRAN`. Who made those lines on HD00 is not known.

HD00's :PSEG differs from the 7cde7e41 floppy copy in one byte only (offset 215898: 006 on HD00,
200 on the floppy) and from the f6dc51b1 copy in 151146 bytes (the two archive floppies of the same
volume name differ in :PSEG and :LINK; their installer files are byte-equal). The installer does
not change the segment: the copy it writes is byte-equal to the floppy. Where HD00's one byte comes
from is not known.

Compile: `COMPILE HF,HF:LIST,HF:NRF`. The source needs CR LF line ends and even parity
(`ndparity COPY-IN`), else the compiler sees one line.

## Copy out to the shell root

In the shell the compiler is an old-format domain, started by its DESCRIPTION-FILE name, with the
segments and the DESC in a user that the root's USERS.JSON names:

```
ndtool -x -o /tmp/ndl-x -F 'DOMAIN-USER/FORTRAN-500-K02:*' <ND images>/HDD/HD00_imaged.img
ndtool -x -o /tmp/ndl-x -F 'DOMAIN-USER/DESCRIPTION-FILE:DESC' <ND images>/HDD/HD00_imaged.img
```

`FORTRAN-LIB-K02.NRF` and `EXCEPT-LIB-D02.NRF` are in `~/ND500USERS/SYSTEM` (taken from
HD00_imaged.img, 2026-11-30). The compiler is in `~/ND500USERS/DOMAIN-USER` since 2026-12-02.

## Manuals

- [ND-60.145.7A ND FORTRAN Reference Manual](../../../Reference-Manuals/ND-60.145.7A%20EN%20ND%20FORTRAN%20Reference%20Manual.md)
- [ND-10190D FORTRAN for ND-500](../../../Reference-Manuals/ND-10190D%20FORTRAN%20FOR%20ND-500.md)
- [ND-860289-2-EN ND Linker User Guide and Reference Manual](../../../Reference-Manuals/ND-860289-2-EN%20ND%20Linker%20User%20Guide%20and%20Reference%20Manual.md): section 4.3, the FORTRAN auto job

## Known faults and open questions

- Earlier open point, done 2026-12-02: the installer `IN-FORT-XX-K02:PROG` is now run through on lane 2 by nd100x tools/installs/fortran-500-k02/install.py; the shell still uses the HD00_imaged.img install.
- Earlier fault, fixed: MON 45B gave TYPRING 0 for unit 1 and WRITE(1,..) called address 0 (ndmonlib 52ec740, BUGS.md M27).

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
