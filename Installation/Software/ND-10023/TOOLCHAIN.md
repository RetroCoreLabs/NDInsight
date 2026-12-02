<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# FTN (NORD FORTRAN): files, install and state

FTN-2090I, the 1-bank NORD FORTRAN compiler (ND-10023), ND-100, versions FTN-2090I (also FTN-2090H as :BPUN).

The old 1-bank FORTRAN compiler FTN. The archive floppy ND-10023K (product ND-10023, FORTRAN 48-bit) holds FTN-2090I:BPUN, which is why it is filed here.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs, byte-equal**. nd100x --shell: `COMPILE FSRC,1,"FOBJ"`, `EXIT` on a 5-line source prints the listing and `5 LINES COMPILED . OCTAL SIZE= 46` as lane 2; FOBJ.BRF (142 bytes) byte-equal to lane 2 (rerun 2026-12-02). Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 7; nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 20. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. The reference for the shell run. Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 7. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)FTN-2090I:PROG` | 64498 | `407f794ff61b173c7abceb6b63082434` | binary | n/a | The compiler. |
| `(FLOPPY-USER)FTN-2090I:BPUN` | 64550 | `931b1316d03850d61bcb0a0cc73a1f73` | binary | n/a | The compiler as a :BPUN. |

### Where each file comes from and where the shell has it

- `(SYSTEM)FTN-2090I:PROG`
  - from image: `c3/Tingo-HDD/raw/tingo_raw_debug.img`, as `SYSTEM/FTN-2090I:PROG`
  - shell root: not installed there
- `(FLOPPY-USER)FTN-2090I:BPUN`
  - from archive: `images/3ee862f4e718bbcc69da70f06bc7a88a/ND-10023K.img.gz`, volume `ND-10023K`, as `FLOPPY-USER/FTN-2090I:BPUN`
  - from image: `c3/Tingo-HDD/raw/tingo_raw_debug.img`, as `BPUN-FILES/FTN-2090I:BPUN`
  - shell root: not installed there

## Install on SINTRAN III

The :PROG used is installed on tingo_raw_debug.img (SYSTEM); the :BPUN is on floppy ND-10023K and in
BPUN-FILES of the same image. How the :PROG was made from the :BPUN is not known. Version page:
[ND-10023K](ND-10023K/README.md).

## Copy out to the shell root

```
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/FTN-2090I:PROG' <ND images>/c3/Tingo-HDD/raw/tingo_raw_debug.img   # never -p
cp /tmp/ndl-x/FTN-2090I.PROG ~/ND100USERS/
```

## Manuals

- [ND-60.074.01 NORD-10 FORTRAN SYSTEM Reference Manual](../../../Reference-Manuals/ND-60.074.01%20NORD-10%20FORTRAN%20SYSTEM%20Reference%20Manual.md)
- [ND-60.011.04 NORD Standard FORTRAN Reference Manual](../../../Reference-Manuals/ND-60.011.04%20NORD%20Standard%20FORTRAN%20Reference%20Manual.md)

## Known faults and open questions

- none recorded

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
