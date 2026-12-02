<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# COBOL-85: files, install and state

ND COBOL-85 for ND-500/ND-5000 (ND-210177), ND-500, versions K01 (installed on a lane-2 pack, runs there); J02 (floppy, not used).

The ND-500 COBOL-85 compiler COBOL-85-K01, an old-format domain (:PSEG/:DSEG/:LINK with an entry in DESCRIPTION-FILE:DESC), and its run-time library COBOL-85-LIB-K01, from floppy 210177K01-XX-01D. Meant as a second oracle (after PLANC-500) for ndmonlib's file and terminal paths.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs**. nd500x --monitor (nd500x f8353a1), run as LANE2 with the domain files and the DESC of the lane-2 install in SYSTEM: COMPILE of nd-lang probe CIO1 gives 0 errors, 1 warning, 1 obsolete; the NRF is byte-equal to SINTRAN III's and the listing differs only in the clock (date, CPU time). Linked with COBOL-85-LIB-K01 and EXCEPT-LIB-D02, CIO1 runs to its end with the output and the data file CIO1-D:DATA (49 bytes) of SINTRAN III on lane 2, its console bytes without bit 7; the READ splits the text file at CR LF (RECORDS 0004). Fixed on the way: 421B for segment files of another user and for scratch and file segments (COBOL asks 422B for the segment after the named ones; ILLEGAL PARAMETER before), 256B the stored file type, the segment write-back (only pages written into), 144B function 1 (the sequential file is written at CLOSE), 45B status of a read-only open, 336B function 12B (356B on the 7-bit console; the ND Linker's call had left 8-bit mode on for the next program). Evidence: nd-lang docs/measurements/planc-cobol-io-2026-12-01.md section 4; nd-lang docs/measurements/moncall-421b-old-format-2026-12-01.md sections 5 and 6; nd-lang docs/measurements/moncall-144b-write-2026-12-02.md; nd-lang docs/BUGS.md P15. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. Installed with ND's COPY-DOMAIN way (below) on a pack with the reentrant ND-500-MONITOR and the LINKAGE-LOADER. Since nd100x db2b11b (a DMEMRD on a page not in memory answers a page fault) "@ND COBOL" starts; as LANE2 CIO1 compiles, links with COBOL-85-LIB-K01 and EXCEPT-LIB-D02 and runs: DISPLAYs, OPEN/WRITE/CLOSE status 00, CIO1-D:DATA 49 bytes, four records read (RECORDS 0004), then status 10 and runtime error 46 on the read past the end, as in the nd500x shell. Before nd100x a2922d8 (nd500x f8353a1) the READ gave the whole file as one record: the run-time looks for LF with SLOCA in the file's segment page, that page was not in memory, and the emulated ND-5000 restarted the SLOCA at the end of the record (an emulator fault, not SINTRAN's). Evidence: nd-lang docs/measurements/planc-cobol-io-2026-12-01.md section 4; nd-lang docs/BUGS.md P15; nd100x tools/installs/cobol-85-k01/install.py. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)COBOL-85-K01:PSEG` | 265213 | `769267d48a44b9f96738037b8d841ae9` | binary | n/a | The compiler, program segment. |
| `(SYSTEM)COBOL-85-K01:DSEG` | 129253 | `a07fa9424b128e594dd565db3464097b` | binary | n/a | The compiler, data segment. |
| `(SYSTEM)COBOL-85-K01:LINK` | 17089 | `818e183bba429bcdddc948e5f46c9012` | binary | n/a | The compiler, link information. |
| `(SYSTEM)COBOL-85-LIB-K01:NRF` | 289308 | `c3a8c2b00fc5d2496ec32c0fac1adade` | binary | n/a | COBOL-85 run-time library (also holds the VTM routines). |

### Where each file comes from and where the shell has it

- `(SYSTEM)COBOL-85-K01:PSEG`
  - from archive: `images/6a774ca2eac376a4a060d5a375d6ad2c/ND-disk-00092.img.gz`, volume `210177K01-XX-01D`, as `FLOPPY-USER/COBOL-85-K01:PSEG`
  - shell root: not installed there
- `(SYSTEM)COBOL-85-K01:DSEG`
  - from archive: `images/6a774ca2eac376a4a060d5a375d6ad2c/ND-disk-00092.img.gz`, volume `210177K01-XX-01D`, as `FLOPPY-USER/COBOL-85-K01:DSEG`
  - shell root: not installed there
- `(SYSTEM)COBOL-85-K01:LINK`
  - from archive: `images/6a774ca2eac376a4a060d5a375d6ad2c/ND-disk-00092.img.gz`, volume `210177K01-XX-01D`, as `FLOPPY-USER/COBOL-85-K01:LINK`
  - shell root: not installed there
- `(SYSTEM)COBOL-85-LIB-K01:NRF`
  - from archive: `images/6a774ca2eac376a4a060d5a375d6ad2c/ND-disk-00092.img.gz`, volume `210177K01-XX-01D`, as `FLOPPY-USER/COBOL-85-LIB-K01:NRF`
  - shell root: nd500users: `SYSTEM/COBOL-85-LIB.NRF`

## Install on SINTRAN III

The floppy `210177K01-XX-01D` has no installer and no install mode file. ND's documented way to move
a domain to another installation is the Linkage-Loader's COPY-DOMAIN with the source prefixed by
directory and user (ND-60.136.04 6.1.8). Script: nd100x `tools/installs/cobol-85-k01/install.py`,
after `nd500-monitor-reentrant` and `linkage-loader-h02`. As SYSTEM, it types:

```
@ENTER-DIRECTORY,,FLOPPY-DISC-1,0
@COPY-FILE "COBOL-85-LIB-K01:NRF",(210177K01-XX-01D:FLOPPY-USER)COBOL-85-LIB-K01:NRF
@ND-500-MONITOR
ND-5000: LINKAGE-LOADER
Nll: COPY-DOMAIN (210177K01-XX-01D:FLOPPY-USER)COBOL-85-K01,"COBOL-85-K01"
Nll: EXIT
ND-5000: DEFINE-STANDARD-DOMAIN COBOL,(SYSTEM)COBOL-85-K01
ND-5000: EXIT
```

The result: the three domain files on SYSTEM, byte-equal to the floppy, and an entry in SYSTEM's
DESCRIPTION-FILE:DESC (`Domain no. 2: COBOL-85-K01`). Measured 2026-12-01 by Claude on nd100x.
The pack is kept (WSL) as `~/lane2-packs/cobol500/COBOL500.IMG`, with a README.

Link: ND Linker B01, `OPEN-DOMAIN "NAME"`, `LOAD NAME`, `LOAD (SYSTEM)COBOL-85-LIB-K01`, `CLOSE`.
The pack has no LINKER-AUTO-COB:JOB; the linker warns and goes on. EXCEPT-LIB-D02 must be loaded
too, or names stay undefined.

## Copy out to the shell root

```
ndtool -x -o /tmp/ndl-x -F 'FLOPPY-USER/COBOL-85*' 210177K01-XX-01D.img
```
The shell needs the domain's entry in a DESCRIPTION-FILE:DESC too: take SYSTEM's DESC off the
installed pack (`ndtool -x -F 'SYSTEM/DESCRIPTION-FILE:DESC'`) and put it with the three files in
the shell root's SYSTEM. `~/ND500USERS/SYSTEM/COBOL-85-LIB.NRF` is the same file as
COBOL-85-LIB-K01:NRF.

## Manuals

- [ND-60.144.3 ND COBOL Reference Manual](../../../Reference-Manuals/ND-60.144.3%20EN%20COBOL%20Reference%20Manual.md): 1.3.1 (@ND COBOL, COMPILE), 1.3.4 (link with the Linkage-Loader), 5.3.1 (RECORDING MODE T, text files with CR LF)
- [ND-60.136.04 ND-500 Loader Monitor](../../../Reference-Manuals/ND-60.136.04A%20ND-500%20Loader%20Monitor.md): 6.1.8 COPY-DOMAIN (moving a domain to another installation)

## Known faults and open questions

- none recorded

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
