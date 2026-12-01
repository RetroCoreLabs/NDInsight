<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# LED: files, install and state

LED for ND-500/5000 (with LED-FORTRAN, ND-211159, and the LED-DEBUGGER, ND-211157) (ND-211160), ND-500, versions LED-B03, LED-FORTRAN-A01, LED-CONV (shell name LED-NEW), LED-DEBUGGER-B03.

The ND-500 language editor LED, shipped as a :PSEG/:DSEG pair, and its variants on ND5000.IMG. Editors, not compilers; listed because the compilers' users edit with them and they use the same terminal tables.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs**. nd500x --monitor: LED-B03 typed at the prompt as GUEST is found and placed and sets up the terminal; LED-FORTRAN-A01 draws its screen, reads commands with MON 503B under its own tables, and EXIT leaves it. Evidence: ~/ND500USERS/README.md "SYSTEM changes 2026-11-30"; nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 15. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **not tried**. ND5000.IMG has LED-B03, LED-FORTRAN-A01 and LED-CONV on SYSTEM; no run is recorded. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)LED-B03:PSEG` | 223695 | `8164748ed0350afc849cabfb535d9b72` | binary | n/a | LED program segment. |
| `(SYSTEM)LED-B03:DSEG` | 394525 | `dfc0b064d34d987c349a53969bdc8f7e` | binary | n/a | LED data segment. |
| `(SYSTEM)DESCRIPTION-FILE:DESC` | 22528 | `f5764200b751eda7bf5d96e210612298` | binary | n/a | SYSTEM's domain table on ND5000.IMG; names LED-B03. |
| `(SYSTEM)LED-FORTRAN-A01:DOM` | 1302269 | `825ab7d2cd9a3d224ba9ce4a3be7b315` | binary | n/a | LED with FORTRAN support (ND-211159). The floppy 211159A01-XX-01D holds it in another form, not compared. |
| `(SYSTEM)LED-CONV:DOM` | 625949 | `b62bdcb3fee3487331ac19170861f50b` | binary | n/a | An LED domain on ND5000.IMG; in the shell root under the name LED-NEW.DOM. |
| `(SYSTEM)LED-DEBUGGER-B03:PSEG` (origin not known) | 351588 | `acb68b8b48691d3319f95933282dcc11` | binary | n/a | LED-DEBUGGER program segment (ND-211157); with LED-DEBUGGER-B03:DSEG and DEBUGGER-B:NRF. Origin not known. |

### Where each file comes from and where the shell has it

- `(SYSTEM)LED-B03:PSEG`
  - from archive: `images/093104881b4ab680f981dab775106267/ND-disk-00095.img.gz`, volume `211160B03-XX-01D`, as `FLOPPY-USER/LED-B03:PSEG`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/LED-B03:PSEG`
  - shell root: nd500users: `SYSTEM/LED-B03.PSEG`
- `(SYSTEM)LED-B03:DSEG`
  - from archive: `images/093104881b4ab680f981dab775106267/ND-disk-00095.img.gz`, volume `211160B03-XX-01D`, as `FLOPPY-USER/LED-B03:DSEG`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/LED-B03:DSEG`
  - shell root: nd500users: `SYSTEM/LED-B03.DSEG`
- `(SYSTEM)DESCRIPTION-FILE:DESC`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/DESCRIPTION-FILE:DESC`
  - shell root: nd500users: `SYSTEM/DESCRIPTION-FILE.DESC`
- `(SYSTEM)LED-FORTRAN-A01:DOM`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/LED-FORTRAN-A01:DOM`
  - shell root: nd500users: `SYSTEM/LED-FORTRAN-A01.DOM`
- `(SYSTEM)LED-CONV:DOM`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/LED-CONV:DOM`
  - shell root: nd500users: `SYSTEM/LED-NEW.DOM`
- `(SYSTEM)LED-DEBUGGER-B03:PSEG`
  - from nd500users: `SYSTEM/LED-DEBUGGER-B03.PSEG`, the only copy found
  - from host-folder: `ND-500 Symbolic Debugger/led-debugger-b03.pseg`
  - shell root: not installed there

## Install on SINTRAN III

The PD sheet procedure for LED-B03 (floppy `211160B03-XX-01D`, copy the domain with the
Linkage-Loader) is on the version page [ND-211160B03](ND-211160B03/README.md). It has not been run
in this work. ND5000.IMG has the files on SYSTEM, and its `(SYSTEM)DESCRIPTION-FILE:DESC` names LED-B03.

## Copy out to the shell root

```
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/LED-B03:*' ND5000.IMG
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/DESCRIPTION-FILE:DESC' ND5000.IMG
```
The shell root has LED-B03.PSEG/.DSEG and the ND5000.IMG DESCRIPTION-FILE.DESC in SYSTEM (replaced
2026-11-30; the old one, which named LINKAGE-LOAD-H02, kept as DESCRIPTION-FILE.DESC.OLD).
`(SYSTEM)LED-CONV:DOM` of ND5000.IMG is in the shell root as `LED-NEW.DOM` (same bytes, other name).
LED needs the terminal tables DDBTABLES-*.VTM.

## Manuals

- [ND-60.266.2 LED User Guide](../../../Reference-Manuals/ND-60.266.2-EN%20LED%20User%20Guide.md)

## Known faults and open questions

- LED-DEBUGGER-B03 and DEBUGGER-B.NRF in the shell root match no image read; they came from the owner's vendor folder (`ND-500 Symbolic Debugger`), whose origin is not known.
- Shell: the echo of a typed character comes when a call reads it, not when it is typed (ndmonlib BUGS.md M36).

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
