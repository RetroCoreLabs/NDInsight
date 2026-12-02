<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# GPM (macro processor): files, install and state

GPM-2365B general purpose macro processor for the ND-100 (not known), ND-100, versions 2365B.

The macro processor GPM, a 1-bank :PROG. It checks the parity of what it reads: input without even parity gives `PARITY ERROR. ? INSERTED.` for each byte.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs, byte-equal**. nd100x --shell: input `Y"GPMOUT"` (the name on the line of the Y answer), `GSRC`, an empty line writes GPMOUT.SYMB (37 bytes) byte-equal to lane 2 and prints the same text. Given `Y` alone, both lanes take the CR as an empty output file name and print AMBIGUOUS FILE NAME (the shell printed NO SUCH FILE NAME until ndmonlib 5827146). Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 7; nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 20. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. The reference for the shell run. Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 7. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)GPM-2365B:PROG` | 3800 | `83e493d6d52059e17e1343ea31be2cd0` | binary | n/a | The macro processor. |
| `(FLOPPY-USER)GPM-2365B:BPUN` | 3852 | `a627bb9e0c22a47ff50608c1f5fb699c` | binary | n/a | The macro processor as a :BPUN. |

### Where each file comes from and where the shell has it

- `(SYSTEM)GPM-2365B:PROG`
  - from image: `SI1.img`, as `SYSTEM/GPM-2365B:PROG`
  - shell root: not installed there
- `(FLOPPY-USER)GPM-2365B:BPUN`
  - from archive: `images/443fa6d40243280f4b73d658bb1493c1/ND-10005U.img.gz`, volume `ND-10005U`, as `FLOPPY-USER/GPM-2365B:BPUN`
  - shell root: not installed there

## Install on SINTRAN III

The :PROG used is installed on SI1.img (the same bytes on HD00, WD0-M and c3-recovered; BD.IMG has other
bytes). The :BPUN is on archive floppies ND-10005U and ND-disk-00083. How the :PROG was made is not known.

## Copy out to the shell root

```
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/GPM-2365B:PROG' <ND images>/SI1.img     # never -p
cp /tmp/ndl-x/GPM-2365B.PROG ~/ND100USERS/
```
Its input files need even parity in bit 7.

## Manuals

- not known

## Known faults and open questions

- none recorded

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
