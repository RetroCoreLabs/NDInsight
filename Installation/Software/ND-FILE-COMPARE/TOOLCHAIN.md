<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# FILE-COMPARE: files, install and state

FILE-COMPARE for the ND-500 (not known), ND-500, versions not known.

A file comparison program as an ND-500 :DOM in the shell root. It matches no file on any disk image or archive floppy read for this page; it comes from the owner's vendor folder.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **not tried**. FILE-COMPARE.DOM is in ~/ND500USERS/SYSTEM; no run is recorded. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **not tried**. Not on ND5000.IMG. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)FILE-COMPARE:DOM` (origin not known) | 2136064 | `d96742d5f1703352c9ed8e16d8e5a02b` | binary | n/a | The program. |

### Where each file comes from and where the shell has it

- `(SYSTEM)FILE-COMPARE:DOM`
  - from nd500users: `SYSTEM/FILE-COMPARE.DOM`
  - from host-folder: `FraTor/file-compare/file-compare.dom`
  - shell root: not installed there

## Install on SINTRAN III

not known: no floppy, PD sheet or installed copy on a SINTRAN pack was found.

## Copy out to the shell root

The shell copy is the vendor folder file `FraTor/file-compare/file-compare.dom`, named in upper case
in `~/ND500USERS/SYSTEM/`. A disassembly (`file-compare.asm`) lies beside it in the vendor folder.

## Manuals

- not known

## Known faults and open questions

- Origin not known: on no image read (ND5000.IMG, 9 of the owner's disk images and 33 archive floppies were indexed for this page).

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
