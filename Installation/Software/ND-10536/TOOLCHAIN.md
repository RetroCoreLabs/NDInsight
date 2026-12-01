<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# COB-GEN: files, install and state

COB-GEN for ND-100 (COBOL program generator) (ND-10536), ND-100, versions C00.

COB-GEN-C00, a COBOL program generator with a screen dialogue (not a COBOL compiler; no ND-100 COBOL compiler was found on any image). 2-bank :PROG on floppy 10536C00-1D.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs**. nd100x --shell, with UE-ERMSG-EN-B00:ERR and DDBTABLES-E00:VTM of the floppy: draws its first screen (`ND-100 COB-GEN ND-10536C00`, Input file, List file, Result file) and reads the input file name; a name of a file that does not exist gives `No such file name` and the Input field again, as on lane 2 (the same escape sequences). Not yet run with a real COBOL source. Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md sections 13, 14, 15, 18, 19. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. As SYSTEM, terminal type 6, with the floppy's VTM and ERR files put as DDBTABLES-E:VTM and UE-ERMSG-EN-B:ERR (under the floppy names the pack gives AMBIGUOUS FILE NAME for DDBTABLES-E:VTM). ESC does not leave the screen. Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 19. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)COB-GEN-C00:PROG` | 155648 | `3353e376adf9368f763b172d95e946b8` | binary | n/a | The generator. |
| `(SYSTEM)DDBTABLES-E00:VTM` | 19020 | `8f8b04d8124838117f8fb302a2d9db46` | binary | n/a | Terminal tables (asked for as DDBTABLES-E:VTM). |
| `(SYSTEM)UE-ERMSG-EN-B:ERR` | 21248 | `7254cf38a6ef39672e9178ae4dc02f06` | binary | n/a | Error texts; the copy the run used. |

### Where each file comes from and where the shell has it

- `(SYSTEM)COB-GEN-C00:PROG`
  - from archive: `images/674e0780a9837536110ee3775a2987bd/8_nd_f17b_10535c00-xx-1d_fe.img.gz`, volume `10536C00-1D`, as `FLOPPY-USER/COB-GEN-C00:PROG`
  - shell root: not installed there
- `(SYSTEM)DDBTABLES-E00:VTM`
  - from archive: `images/674e0780a9837536110ee3775a2987bd/8_nd_f17b_10535c00-xx-1d_fe.img.gz`, volume `10536C00-1D`, as `FLOPPY-USER/DDBTABLES-E00:VTM`
  - shell root: not installed there
- `(SYSTEM)UE-ERMSG-EN-B:ERR`
  - from image: `cv/BD.IMG`, as `SYSTEM/UE-ERMSG-EN-B:ERR`
  - shell root: not installed there

## Install on SINTRAN III

Floppy `10536C00-1D` (archive) holds COB-GEN-C00:PROG, DDBTABLES-E00:VTM and UE-ERMSG-EN-B00:ERR. The
program asks for `DDBTABLES-E:VTM` and `UE-ERMSG-EN-B:ERR` (shortened names, found as SINTRAN finds
them). The run used `(SYSTEM)UE-ERMSG-EN-B:ERR` of cv/BD.IMG (21248 bytes); whether the floppy's
B00 file (82688 bytes) also works is not known. Version page: [ND-10536C00](ND-10536C00/README.md).

## Copy out to the shell root

```
zcat <archive>/images/674e0780a9837536110ee3775a2987bd/8_nd_f17b_10535c00-xx-1d_fe.img.gz > /tmp/ndl-x/c.img
ndtool -x -o /tmp/ndl-x/out /tmp/ndl-x/c.img                    # never -p on the :PROG
ndtool -x -o /tmp/ndl-x/out -F 'SYSTEM/UE-ERMSG-EN-B:ERR' <ND images>/cv/BD.IMG
```
COB-GEN-C00.PROG into the root, the VTM and ERR files into `SYSTEM/`.

## Manuals

- not known

## Known faults and open questions

- On lane 2 the short names DDBTABLES-E:VTM and UE-ERMSG-EN-B:ERR are ambiguous when the pack holds other files that start with them; put the files under exactly those names.

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
