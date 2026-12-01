<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# NDP compiler: files, install and state

NDP Table Compiler for the ND-100 (not known), ND-100, versions E (Version 5.3, AUGUST 1, 1986).

NDP-COMPILER-E ("NDP Table Compiler - Version 5.3 AUGUST 1, 1986") compiles a menu description (:MENU) into a table in a BRF file. Found on user USER-ENVIRONMENT of SI1.img. Whether this NDP is the product ND-250009 is not known; an archive floppy 210518C03-XX-02D has a file of the same name with other bytes and another size.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs, byte-equal**. nd100x --shell with UE-ERMSG-EN-C05:ERR and the DDBTABLES VTM files in the root and NDMON_TERMINAL_TYPE=0: lists the terminal types, takes `6`, `COMPILE SPILL-MENY-NO:MENU,SPILL,"NDPOUT"` gives `Compilation complete. Table name: SPILL.` and NDPOUT:BRF of 12324 bytes. With the clock pinned the output is byte-equal; unpinned it differs in one time word and the BRF checksum. Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md sections 9, 11, 12. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. Lists the terminal types and asks the terminal type; the same COMPILE job gives the same message. Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 11. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(USER-ENVIRONMENT)NDP-COMPILER-E:PROG` | 67584 | `c1952f10921d70aea994b88180fa7395` | binary | n/a | The compiler. |
| `(SYSTEM)UE-ERMSG-EN-C05:ERR` | 224512 | `9addc2159b3e7a1025f1eee90b514c3a` | binary | n/a | Error texts of the user environment. |
| `(USER-ENVIRONMENT)SPILL-MENY-NO:MENU` | 12606 | `2512e42a05d619298d21eb37d47214d9` | binary | n/a | The menu source used as test input. |

### Where each file comes from and where the shell has it

- `(USER-ENVIRONMENT)NDP-COMPILER-E:PROG`
  - from image: `SI1.img`, as `USER-ENVIRONMENT/NDP-COMPILER-E:PROG`
  - from image: `HDD/HD00_imaged.img`, as `USER-ENVIRONMENT/NDP-COMPILER-E:PROG`
  - shell root: not installed there
- `(SYSTEM)UE-ERMSG-EN-C05:ERR`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/UE-ERMSG-EN-C05:ERR`
  - shell root: not installed there
- `(USER-ENVIRONMENT)SPILL-MENY-NO:MENU`
  - from image: `SI1.img`, as `USER-ENVIRONMENT/SPILL-MENY-NO:MENU`
  - shell root: not installed there

## Install on SINTRAN III

not known: no install text was found. The copy used is on user USER-ENVIRONMENT of SI1.img (the same
bytes on HD00_imaged.img), with the test input SPILL-MENY-NO:MENU beside it. It needs
`(SYSTEM)UE-ERMSG-EN-C05:ERR` and the DDBTABLES VTM files (it asks for `DDBTABLES-D/E:VTM`).

## Copy out to the shell root

```
ndtool -x -o /tmp/ndl-x -F 'USER-ENVIRONMENT/NDP-COMPILER-E:PROG' <ND images>/SI1.img      # never -p
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/UE-ERMSG-EN-C05:ERR' ND5000.IMG
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/DDBTABLES-*' ND5000.IMG
```
The program goes into the root (`~/ND100USERS/`), the ERR and VTM files into `SYSTEM/`. Run with
`NDMON_TERMINAL_TYPE=0`, so 16B gives 0 as on lane 2.

## Manuals

- not known

## Known faults and open questions

- Without the VTM files: `'DDBTABLES-D/E   :VTM' FILE DOES NOT EXIST`, then NO ROUTINEERROR HANDLER and it leaves.

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
