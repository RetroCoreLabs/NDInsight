<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# BASIC (ND-100): files, install and state

BASIC compiler for the ND-100 ("BASIC COMPILER, JANUARY 85") (not known), ND-100, versions not known (banner "BASIC COMPILER, JANUARY 85").

(SYSTEM)BASIC:PROG on BIGDISK0-L.IMG, a 1-bank :PROG. Which ND article it is (ND-210024 and ND-210034 are both "ND-100 BASIC" in the catalog) is not known.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs**. nd100x --shell: a FOR loop printing I*I, LIST, RUN, BYE. With the machine of lane 2 (ND-120/CX, 32-bit floating point) both print 0 0 0; with 48-bit floating point the shell prints 1 4 9. This BASIC (January 85) needs 48-bit floating point. The shell does not echo piped input; lane 2 does. Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 7; nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 20. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. The reference for the shell run. Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 7. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)BASIC:PROG` | 56834 | `6f08a41ab5b1b8a6da07df45ac1ba202` | binary | n/a | The compiler. |

### Where each file comes from and where the shell has it

- `(SYSTEM)BASIC:PROG`
  - from image: `HDD/BIGDISK0-L.IMG`, as `SYSTEM/BASIC:PROG`
  - shell root: not installed there

## Install on SINTRAN III

not known: no floppy was found. The copy used is installed on SYSTEM of BIGDISK0-L.IMG.

## Copy out to the shell root

```
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/BASIC:PROG' <ND images>/HDD/BIGDISK0-L.IMG     # never -p
cp /tmp/ndl-x/BASIC.PROG ~/ND100USERS/
```

## Manuals

- [ND-60.040.02 NORD BASIC Reference Manual](../../../Reference-Manuals/ND-60.040.02%20NORD%20BASIC%20Reference%20Manual.md)

## Known faults and open questions

- The shell does not echo piped input; lane 2 does.

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
