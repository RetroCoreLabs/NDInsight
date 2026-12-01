<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# AUTOMAKE-500: files, install and state

AUTOMAKE for ND-500 (ND-210887), ND-500, versions C00 (in use); B00 (PD sheet).

A make program for the ND-500. The C00 domain is on ND5000.IMG and in the shell root; the PD sheet for B00 is on the version page.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **not tried**. AUTOMAKE-500-C00.DOM is in ~/ND500USERS/SYSTEM; no run is recorded. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **not tried**. ND5000.IMG has AUTOMAKE-500-C00:DOM on SYSTEM; no run is recorded. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)AUTOMAKE-500-C00:DOM` | 108544 | `726e901d1e87bd9e7a5ae6c901c43e5b` | binary | n/a | The program. |

### Where each file comes from and where the shell has it

- `(SYSTEM)AUTOMAKE-500-C00:DOM`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/AUTOMAKE-500-C00:DOM`
  - from host-folder: `FraTor/automake-500-c00/automake-500-c00.dom`
  - shell root: nd500users: `SYSTEM/AUTOMAKE-500-C00.DOM`

## Install on SINTRAN III

The PD sheet procedure for B00 (copy the domain with the Linkage-Loader, copy the rule file
`AUTO-RULES-5:MAKE`) is on [ND-210887B00](ND-210887B00/README.md). For C00 no floppy was found;
ND5000.IMG has the :DOM on SYSTEM. Whether C00 needs a rule file, and where it looks for it, is not known
(ND5000.IMG was not searched for one in this work).

## Copy out to the shell root

```
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/AUTOMAKE-500-C00:DOM' ND5000.IMG
cp /tmp/ndl-x/AUTOMAKE-500-C00.DOM ~/ND500USERS/SYSTEM/
```

## Manuals

- not known

## Known faults and open questions

- Not run in either place yet.

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
