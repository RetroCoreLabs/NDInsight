<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# FORTRAN-100: files, install and state

FORTRAN for ND-100 (FORTRAN-100 F02, E00, E-FORTRAN-100, G02) (ND-210191), ND-100, versions F02 (works), E00, E-FORTRAN-100, G02.

The ND-100 FORTRAN compilers, 2-bank :PROG files. F02 compiles in the shell with output byte-equal to lane 2. E-FORTRAN-100 is a front program that opens and reads FORTRAN-100-E00:PROG.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs, byte-equal**. nd100x --shell: FORTRAN-100-F02 prints its banner and `FTN:`; `COMPILE FSRC,1,"FOBJ"` gives 4 LINES COMPILED and FOBJ.BRF (218 bytes) byte-equal to lane 2. E-FORTRAN-100 opens and reads FORTRAN-100-E00 and then runs without a monitor call, the same as on lane 2 (E00 is parked). Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 11. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. FORTRAN-100-F02 compiles the same source (the reference for the shell). Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 11. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)FORTRAN-100-F02:PROG` | 655360 | `4004c2ba5d0c22964a0072cf503885c3` | binary | n/a | The F02 compiler. |
| `(SYSTEM)E-FORTRAN-100:PROG` | 608256 | `599f3377843dd69336b1e1b0ae04d5fd` | binary | n/a | Front program for E00. |
| `(SYSTEM)FORTRAN-100-E00:PROG` | 608256 | `24da9080a9a6947d916dff276d3892b2` | binary | n/a | E00 compiler body, read by E-FORTRAN-100. |

### Where each file comes from and where the shell has it

- `(SYSTEM)FORTRAN-100-F02:PROG`
  - from archive: `images/ac319603d15800e964730583ed9db588/8_nd_f0b_210191f02-xx-01s.img.gz`, volume `210191F02-XX-01S`, as `FLOPPY-USER/FORTRAN-100-F02:PROG`
  - from image: `Frode2/Studio-54/adventure/nd100x/SMD0.IMG`, as `SYSTEM/FORTRAN-100-F02:PROG`
  - shell root: not installed there
- `(SYSTEM)E-FORTRAN-100:PROG`
  - from image: `c3/1325.img`, as `SYSTEM/E-FORTRAN-100:PROG`
  - shell root: not installed there
- `(SYSTEM)FORTRAN-100-E00:PROG`
  - from image: `c3/1325.img`, as `SYSTEM/FORTRAN-100-E00:PROG`
  - shell root: not installed there

## Install on SINTRAN III

Floppy `210191F02-XX-01S` (archive) holds FORTRAN-100-F02:PROG; the same bytes are installed on SYSTEM of
the Frode2 SMD0.IMG used in the measurement. Version page: [ND-210191F02](ND-210191F02/README.md).
E00 and E-FORTRAN-100: 1325.img (each image holds other bytes). E-FORTRAN-100 needs FORTRAN-100-E00:PROG
on the pack (without it: NO SUCH FILE NAME and a run-time error). The G02 copies differ on every image
and one is broken (nd-lang plan M6).

## Copy out to the shell root

```
zcat <archive>/images/ac319603d15800e964730583ed9db588/8_nd_f0b_210191f02-xx-01s.img.gz > /tmp/ndl-x/f.img
ndtool -x -o /tmp/ndl-x/out -F 'FLOPPY-USER/FORTRAN-100-F02:PROG' /tmp/ndl-x/f.img   # never -p
cp /tmp/ndl-x/out/FORTRAN-100-F02.PROG ~/ND100USERS/
```

## Manuals

- [ND-10191A Fortran for ND-100/NORD-10](../../../Reference-Manuals/ND-10191A%20Fortran%20for%20ND-100-NORD-10.md)
- [ND-60.145.7A ND FORTRAN Reference Manual](../../../Reference-Manuals/ND-60.145.7A%20EN%20ND%20FORTRAN%20Reference%20Manual.md)

## Known faults and open questions

- Fixed earlier: Bank 2 of a 2-bank :PROG is at file offset 0x20200 (nd100x 5a2ea22); before, F02 printed nothing.
- E-FORTRAN-100 / FORTRAN-100-E00: runs without a monitor call after reading E00, on both lanes; parked.

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
