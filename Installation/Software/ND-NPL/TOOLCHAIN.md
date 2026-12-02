<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# NPL (NORD PL): files, install and state

NORD PL compiler NPL-1896D for the ND-100 (not known), ND-100, versions 1896D.

The NORD PL compiler, which turns NPL source into MAC text. It is the oracle for the nd-lang NPL compiler (519 of 522 probes equal). Reentrant on the oracle pack.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs, byte-equal**. nd100x --shell: NPL-1896D:PROG with `@DEV NSRC:NPL,"NSRC:LIST","NSRC:MAC"` on a file source prints END OF COMPILATION, 0 ERRORS DETECTED as lane 2 (the same :PROG on SYSTEM); NSRC:LIST byte-equal, NSRC:MAC equal with the parity bit put back (the shell keeps it in the .xat flag ndfs.parity). Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 4 (second run); nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 20. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. nd-lang's NPL oracle runs the real NPL-1896D under SINTRAN (tools/oracle/npl-oracle.sh). Evidence: nd-lang tools/oracle/README.md. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)NPL-1896D:PROG` | 62236 | `ae1f8f3934c641328c6be9483ecf44d5` | binary | n/a | The compiler, 1-bank program. |
| `(FLOPPY-USER)NPL-1896D:BPUN` | 62288 | `54bf7acd966fb33479db92e07f61f94b` | binary | n/a | The compiler as a :BPUN. |

### Where each file comes from and where the shell has it

- `(SYSTEM)NPL-1896D:PROG`
  - from image: `SI1.img`, as `SYSTEM/NPL-1896D:PROG`
  - from image: `HDD/HD00_imaged.img`, as `SYSTEM/NPL-1896D:PROG`
  - shell root: not installed there
- `(FLOPPY-USER)NPL-1896D:BPUN`
  - from archive: `images/10d6c2c73db9101f9e8ff484917e8128/ND-10400A.img.gz`, volume `ND-10400A`, as `FLOPPY-USER/NPL-1896D:BPUN`
  - from archive: `images/9cb614a4585fba6cca25c2ca5d69381e/ND-disk-00078.img.gz`, volume `210400B00-XX-01D`, as `FLOPPY-USER/NPL-1896D:BPUN`
  - shell root: not installed there

## Install on SINTRAN III

The :BPUN is on three archive floppies; :PROG copies are installed on several disk images (two
different byte sets: SI1, HD00, WD0-M and c3-recovered agree; 1325.img differs). How the oracle pack
had it installed is in nd-lang docs/npl.

## Copy out to the shell root

```
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/NPL-1896D:PROG' <ND images>/SI1.img     # never -p on a :PROG
cp /tmp/ndl-x/NPL-1896D.PROG ~/ND100USERS/
```
Then `RUN-PROGRAM NPL-1896D` in the nd100x shell.

## Manuals

- [ND-60.047.03 NORD PL User's Guide](../../../Reference-Manuals/ND-60.047.03%20NORD%20PL%20User's%20Guide.md)

## Known faults and open questions

- Faults of the real compiler: nd-lang docs/real-compiler-faults.md.

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
