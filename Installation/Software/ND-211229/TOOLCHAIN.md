<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# CONVERT-DOMAIN: files, install and state

CONVERT-DOMAIN (Linkage-Loader domains to ND Linker format) (ND-211229), ND-500, versions A03.

Converts old-format domains and segments (:PSEG/:DSEG/:LINK, made by the Linkage-Loader) to the :DOM/:SEG format of the ND Linker.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **not tried**. CONVERT-DOM-A03 with its HELP and INIT is in ~/ND500USERS/SYSTEM; no run is recorded. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **not tried**. ND5000.IMG has CONVERT-DOM-A03:DOM on user DOMAIN-USER and its HELP and INIT on SYSTEM; no run is recorded. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)CONVERT-DOM-A03:DOM` | 339968 | `bc372ea07271bb5766fc2afd5e138b3d` | binary | n/a | The program. |
| `(SYSTEM)CONVERT-DOM-A03:HELP` | 16159 | `6eac1653cdb4d0b418fc699620745e67` | text | plain | Text for its HELP command. |
| `(SYSTEM)CONVERT-DOM-A03:INIT` | 144 | `cbfac4a75c8c1cf90d9dd73005663e89` | text | plain | Commands it runs at its start. |

### Where each file comes from and where the shell has it

- `(SYSTEM)CONVERT-DOM-A03:DOM`
  - from archive: `images/58ef6f66c9c48f79b1ead3fcc6f2d098/ND-disk-00037.img.gz`, volume `211229A03-XX-01D`, as `FLOPPY-USER/CONVERT-DOM-A03:DOM`
  - from nd100x-pack: `ND5000.IMG`, as `DOMAIN-USER/CONVERT-DOM-A03:DOM`
  - shell root: nd500users: `SYSTEM/CONVERT-DOM-A03.DOM`
- `(SYSTEM)CONVERT-DOM-A03:HELP`
  - from archive: `images/58ef6f66c9c48f79b1ead3fcc6f2d098/ND-disk-00037.img.gz`, volume `211229A03-XX-01D`, as `FLOPPY-USER/CONVERT-DOM-A03:HELP`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/CONVERT-DOM-A03:HELP`
  - shell root: nd500users: `SYSTEM/CONVERT-DOM-A03.HELP`
- `(SYSTEM)CONVERT-DOM-A03:INIT`
  - from archive: `images/58ef6f66c9c48f79b1ead3fcc6f2d098/ND-disk-00037.img.gz`, volume `211229A03-XX-01D`, as `FLOPPY-USER/CONVERT-DOM-A03:INIT`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/CONVERT-DOM-A03:INIT`
  - shell root: nd500users: `SYSTEM/CONVERT-DOM-A03.INIT`

## What the text files say

### `(SYSTEM)CONVERT-DOM-A03:INIT`

| Line | What it does |
|---|---|
| `LIST` | list each command as it runs |
| `% This program converts domains and segments ...` | a comment shown at the start |

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
LIST
% This program converts domains and segments from :PSEG/:DSEG/:LINK
% format to :DOM/:SEG format. If you need help, press the help key.
```

</details>

File: [files/CONVERT-DOM-A03.INIT.txt](files/CONVERT-DOM-A03.INIT.txt)

## Install on SINTRAN III

Floppy `211229A03-XX-01D` (user FLOPPY-USER) holds CONVERT-DOM-A03:DOM, :HELP and :INIT. Whether it
has an installer was not checked in this work; ND5000.IMG has the :DOM on DOMAIN-USER and the HELP and
INIT on SYSTEM, the same bytes as the floppy.

## Copy out to the shell root

```
zcat <archive>/images/58ef6f66c9c48f79b1ead3fcc6f2d098/ND-disk-00037.img.gz > /tmp/ndl-x/cd.img
ndtool -x -o /tmp/ndl-x/out /tmp/ndl-x/cd.img
```
then copy CONVERT-DOM-A03.DOM, .HELP and .INIT into `~/ND500USERS/SYSTEM/`
(`populate-system.sh` copies them from the vendor folder `ND/500/CONVERT-DOMAIN`).

## Manuals

- [ND-860289-2-EN ND Linker User Guide and Reference Manual (the PI sheet names CONVERT-DOMAIN as part of the ND Linker family)](../../../Reference-Manuals/ND-860289-2-EN%20ND%20Linker%20User%20Guide%20and%20Reference%20Manual.md)

## Known faults and open questions

- Not run in either place yet.

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
