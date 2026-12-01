<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# PED: files, install and state

PED (NORD Program Editor) (ND-10080), ND-100, versions J (PED-ENG-J, "Version J - 1983-06-30").

The screen program editor PED, English version J, with its HELP file and error text file.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs**. nd100x --shell as SYSTEM, with UE-ERRORS-ENG-A:ERR and DDBTABLES-C:VTM: with terminal type 0 (NDMON_TERMINAL_TYPE=0) it prints `Format error in 'DDB-TABLES:VTM' file`, ` - ND Program Editor - Version J - 1983-06-30` and `PED:`, takes EXIT, with the same input registers on every call as lane 2. With terminal type 6 (the shell's default) it prints empty lines and leaves, and so does lane 2 after `@SET-TERMINAL-TYPE,,6`. Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md sections 13, 14, 18, 19. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. With the ERR file on the pack it asks the terminal type and draws its screen (`Line 1-20 Column 1-80 Region MAIN`, `PED:`). Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 14. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)PED-ENG-J:PROG` | 131072 | `b477447bbef339e256219338eb1fb5a9` | binary | n/a | The editor. |
| `(SYSTEM)PED-ENG-J:HELP` | 96256 | `9ddec1644fff72a53777edcceddac44f` | binary | n/a | Help texts. |
| `(SYSTEM)UE-ERRORS-ENG-A:ERR` | 21248 | `fbdc84d461f70612435f44805cc0b44f` | binary | n/a | Error texts PED needs at its start. |
| `(SYSTEM)DDBTABLES-C:VTM` | 27798 | `b6f9107fc4bd075ffbb6e59066b7ab7c` | binary | n/a | Terminal tables PED reads (version C). |
| `(FLOPPY-USER)PED-ENG-J:BPUN` | 131114 | `2d769404e78095bc0d9129fa7a30cebc` | binary | n/a | The editor as a :BPUN on the floppy. |

### Where each file comes from and where the shell has it

- `(SYSTEM)PED-ENG-J:PROG`
  - from image: `SI1.img`, as `SYSTEM/PED-ENG-J:PROG`
  - shell root: not installed there
- `(SYSTEM)PED-ENG-J:HELP`
  - from archive: `images/52b47e3c6e66cc07afbc1a173e5133eb/ND-210080J00-XX-01S.img.gz`, volume `ND-10080J`, as `FLOPPY-USER/PED-ENG-J:HELP`
  - from image: `SI1.img`, as `SYSTEM/PED-ENG-J:HELP`
  - shell root: not installed there
- `(SYSTEM)UE-ERRORS-ENG-A:ERR`
  - from archive: `images/52b47e3c6e66cc07afbc1a173e5133eb/ND-210080J00-XX-01S.img.gz`, volume `ND-10080J`, as `FLOPPY-USER/UE-ERRORS-ENG-A:ERR`
  - from image: `SI1.img`, as `SYSTEM/UE-ERRORS-ENG-A:ERR`
  - shell root: not installed there
- `(SYSTEM)DDBTABLES-C:VTM`
  - from image: `cv/BD.IMG`, as `SYSTEM/DDBTABLES-C:VTM`
  - shell root: not installed there
- `(FLOPPY-USER)PED-ENG-J:BPUN`
  - from archive: `images/52b47e3c6e66cc07afbc1a173e5133eb/ND-210080J00-XX-01S.img.gz`, volume `ND-10080J`, as `FLOPPY-USER/PED-ENG-J:BPUN`
  - shell root: not installed there

## Install on SINTRAN III

Floppy `ND-10080J` (archive ND-210080J00-XX-01S) holds PED-ENG-J:BPUN, :HELP and UE-ERRORS-ENG-A:ERR.
The :PROG used is installed on SI1.img; its :HELP and the ERR file are the floppy's bytes. Without
`UE-ERRORS-ENG-A:ERR` it prints `UE-ERRORS-ENG-A:ERR missing, PED terminated`.

## Copy out to the shell root

```
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/PED-ENG-J:*' <ND images>/SI1.img        # never -p on the :PROG
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/UE-ERRORS-ENG-A:ERR' <ND images>/SI1.img
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/DDBTABLES-C:VTM' <ND images>/cv/BD.IMG
```
PED-ENG-J.PROG goes into the root, the HELP, ERR and VTM files into `SYSTEM/`.

## Manuals

- [ND-60.121.4 PED User's Guide](../../../Reference-Manuals/ND-60.121.4%20PED%20User's%20Guide.md)

## Known faults and open questions

- Data word 021627B ends 147410B in the shell and 147411B on lane 2, written during the reads and writes on file 100B; nothing seen depends on it, what writes it is not found (nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 19).
- Fixed earlier: a 1-bank program gets page table 2 of zero pages under SINTRAN; nd100x now does the same (992bb21), before that PED's writes cleared its own code.

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
