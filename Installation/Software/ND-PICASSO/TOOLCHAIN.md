<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# PICASSO: files, install and state

PICASSO compiler for the ND-100 (not known), ND-100, versions not known.

PICASSO-COMPILER, a 2-bank :PROG found on user OTS-PICASSO of c3-recovered.img. It compiles FORTRAN source to a .PICO file. What the product is beyond that is not known here.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs, byte-equal**. nd100x --shell: banner, `=>`, and for the FORTRAN test source the same messages as lane 2; FOBJE.PICO (1024 bytes) byte-equal to lane 2. It prints a NUL byte 24 times in its statistics on both lanes. Given `HELP` at `=>` it asks `COMMAND:`; a COMPILE line typed there makes it open its work file PICASSO-01:WORK for sequential write, read it with 117B (126B, as SINTRAN gives), write the 25-byte help text of COMPILE (`COMPILE <inp,list,obj.>`) into the first file named on the line (FSRC:SYMB) and return to `=>`: the same on lane 2, and the file is byte-equal. Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md sections 11, 18, 19. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. The reference for the shell run. Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 11. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(OTS-PICASSO)PICASSO-COMPILER:PROG` | 206336 | `d9cff868efd215c01fdd83f3a80662a7` | binary | n/a | The compiler. |

### Where each file comes from and where the shell has it

- `(OTS-PICASSO)PICASSO-COMPILER:PROG`
  - from image: `c3/2024/c3-recovered.img`, as `OTS-PICASSO/PICASSO-COMPILER:PROG`
  - shell root: not installed there

## Install on SINTRAN III

not known: no floppy or install text was found. The copy used is installed on user OTS-PICASSO of
c3-recovered.img.

## Copy out to the shell root

```
ndtool -x -o /tmp/ndl-x -F 'OTS-PICASSO/PICASSO-COMPILER:PROG' <ND images>/c3/2024/c3-recovered.img   # never -p
cp /tmp/ndl-x/PICASSO-COMPILER.PROG ~/ND100USERS/
```

## Manuals

- not known

## Known faults and open questions

- Where SINTRAN drops the 24 NUL bytes it prints (terminal driver or the lane-2 log) was not looked at; the nd100x terminal card drops a 0 byte itself.

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
