<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# QED: files, install and state

QED text editor for the ND-100 (not known), ND-100, versions 1644L (QED 4.3).

The line editor QED, a 1-bank :PROG (and :BPUN on the same archive floppies as MAC and NPL).

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs**. nd100x --shell (2d5712a or later) runs the session A, three lines, L 1,3, L/HERE/, W "QTEST", W"QTEST", W QTEST, W TEL, EX with the same text as lane 2 (20 WORDS WRITTEN; FILE ALREADY EXISTS; NO SUCH FILE NAME) and writes the same QTEST:SYMB (41 bytes; kept on the host without the parity bit and flagged ndfs.parity). QED opens, reports and closes its files with IOT 161042B, 161064B and 161043B, which SINTRAN answers as monitor calls 42B, 64B and 43B; before 2d5712a the shell ignored the IOT and every W printed "?". Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md sections 13 and 19. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. SINTRAN III VSX/500 L, as SYSTEM: the same session gives 20 WORDS WRITTEN, FILE ALREADY EXISTS and ?, 20 WORDS WRITTEN, NO SUCH FILE NAME and ?; QTEST:SYMB is 41 bytes with even parity in every byte. Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 19. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)QED-1644L:PROG` | 17468 | `505a0b7b9fd29e7a88ad15a57621022e` | binary | n/a | The editor. |
| `(FLOPPY-USER)QED-1644L:BPUN` | 17520 | `67c58027bbe884f0e6e79b1c5351e9db` | binary | n/a | The editor as a :BPUN. |

### Where each file comes from and where the shell has it

- `(SYSTEM)QED-1644L:PROG`
  - from image: `SI1.img`, as `SYSTEM/QED-1644L:PROG`
  - shell root: not installed there
- `(FLOPPY-USER)QED-1644L:BPUN`
  - from archive: `images/10d6c2c73db9101f9e8ff484917e8128/ND-10400A.img.gz`, volume `ND-10400A`, as `FLOPPY-USER/QED-1644L:BPUN`
  - shell root: not installed there

## Install on SINTRAN III

The :BPUN is on three archive floppies; the :PROG used is installed on SI1.img (the same bytes on
HD00, WD0-M and c3-recovered). How the :PROG was made from the :BPUN is not known.

## Copy out to the shell root

```
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/QED-1644L:PROG' <ND images>/SI1.img     # never -p
cp /tmp/ndl-x/QED-1644L.PROG ~/ND100USERS/
```

## Manuals

- [ND-60.031.04 QED User Manual](../../../Reference-Manuals/ND-60.031.04%20EN%20QED%20User%20Manual.md)

## Known faults and open questions

- none recorded

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
