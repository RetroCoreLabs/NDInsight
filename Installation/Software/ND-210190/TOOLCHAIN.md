<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# FORTRAN-500 K02: files, install and state

FORTRAN for ND-500 (ND-210190), ND-500, versions K02.

The ND-500 FORTRAN compiler, an old-format domain (:PSEG, :DSEG, :LINK and a DESCRIPTION-FILE), with its run-time library FORTRAN-LIB-K02 and the trap handler library EXCEPT-LIB-D02.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs**. nd500x --monitor, in a private root with the HD00_imaged.img DOMAIN-USER files: a 4-line program compiles (`- NO MESSAGES`), links with the FORTRAN auto job (FORTRAN-LIB and EXCEPT-LIB through SPECIAL-LOAD) and prints HELLO. `FORMAT(5HHELLO)` prints ELLO (first character taken as carriage control; inference, not compared on lane 2). The compiler is NOT in `~/ND500USERS`. Evidence: nd-lang docs/plan-monitor-calls.md M6b (FORTRAN-500-K02 row); nd-lang docs/measurements/linker-auto-job-2026-12-01.md section 4; ~/ND500USERS/README.md "Link auto jobs (2026-12-01)". |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **fails**. ND5000.IMG has no FORTRAN compiler, no FORTRAN-LIB and no EXCEPT-LIB. An object made in the shell and put on a pack copy does not link there with the pack's job file (3 undefined: #CLS, #EXCEPT, #FIO) and the domain stops with PROTECT VIOLATION. Evidence: nd-lang docs/measurements/linker-auto-job-2026-12-01.md sections 2 and 5. |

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
| `(FLOPPY-USER)IN-FORT-XX-K02:PROG` | 193658 | `98a633a571368e6b5aff783719e21bd8` | binary | n/a | The installer (not run), with :INIT and :RSRC on the same floppy. |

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
(see [ND-210190K02](ND-210190K02/README.md)). It has **not been run** in this work.

What runs is the install found on `HD00_imaged.img`: user DOMAIN-USER holds FORTRAN-500-K02
`:PSEG`, `:DSEG`, `:LINK` and its `DESCRIPTION-FILE:DESC`; user SYSTEM holds FORTRAN-LIB-K02:NRF and
EXCEPT-LIB-D02:NRF. The FORTRAN auto job (ND's original text, on the ND Linker floppy) must be the job
the linking user gets under `LINKER-AUTO-FORT:JOB`, and it loads `(SYSTEM)FORTRAN-LIB` and
`(SYSTEM)EXCEPT-LIB` (see the linker page [ND-211224](../ND-211224/TOOLCHAIN.md)).

The installed :PSEG differs from both floppy copies (the two archive floppies of the same volume
name also differ from each other in :PSEG and :LINK). Whether the installer changes the segment
on install is not known.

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
HD00_imaged.img, 2026-11-30). The compiler itself is not.

## Manuals

- [ND-60.145.7A ND FORTRAN Reference Manual](../../../Reference-Manuals/ND-60.145.7A%20EN%20ND%20FORTRAN%20Reference%20Manual.md)
- [ND-10190D FORTRAN for ND-500](../../../Reference-Manuals/ND-10190D%20FORTRAN%20FOR%20ND-500.md)
- [ND-860289-2-EN ND Linker User Guide and Reference Manual](../../../Reference-Manuals/ND-860289-2-EN%20ND%20Linker%20User%20Guide%20and%20Reference%20Manual.md): section 4.3, the FORTRAN auto job

## Known faults and open questions

- The compiler is not in `~/ND500USERS`; runs so far used a private root.
- Lane 2 has no FORTRAN at all (ND5000.IMG), so shell output cannot be compared there.
- The installer `IN-FORT-XX-K02:PROG` was not run.
- Earlier fault, fixed: MON 45B gave TYPRING 0 for unit 1 and WRITE(1,..) called address 0 (ndmonlib 52ec740, BUGS.md M27).

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
