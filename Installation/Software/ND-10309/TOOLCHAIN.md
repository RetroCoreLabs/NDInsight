<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# PLANC-100: files, install and state

PLANC for ND-100 (ND-10309), ND-100, versions C (version E banner), F00, A-I01, B-I01.

The ND-100 PLANC compilers, 2-bank :PROG files. PLANC-100-C prints "ND-100 PLANC COMPILER - JANUARY 20, 1984 VERSION E" and must be installed as PLANC-100:PROG, because it opens its own file by that name.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs, byte-equal**. nd100x --shell: PLANC-100-C (installed as PLANC-100:PROG) and PLANC-100-F00 compile tests/oracle100/AS1.PLNC; AS1.LIST (632 bytes) and AS1.BRF (250 bytes) are byte-equal to lane 2. PLANC-100-A-I01 and -B-I01 (ndmonlib a797b0b) pass 27B and 323B and then repeat 27B, 323B, 34B, 33B with no output, the same as under SINTRAN III on lane 2, where they never print a prompt either; so no compile can be compared (section 22). Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md sections 9, 11, 13. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. PLANC-100-C compiles AS1.PLNC (the reference for the shell); nd-lang's planc100-oracle.sh runs PLANC-100 F/I there. Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 13; nd-lang docs/measurements/planc100-f-vs-g-2026-10-18.md. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)PLANC-100:PROG` | 169984 | `284b53c6348ef0989f6cc4bcb5a9c7a7` | binary | n/a | PLANC-100-C (version E), installed under the name PLANC-100:PROG. |
| `(SYSTEM)PLANC-100-F00:PROG` | 169984 | `4794f7248f1e2f28c580ec5155dc0d91` | binary | n/a | PLANC-100 F00. |
| `(SYSTEM)PLANC-100-A-I01:PROG` | 397312 | `4f07299efceb58d2b8f1c43163956e5e` | binary | n/a | PLANC-100 A, I01 (loops with no output, lane 2 and shell). |
| `(SYSTEM)PLANC-100-B-I01:PROG` | 395264 | `2f7325626698969228ef0ece9db9ec70` | binary | n/a | PLANC-100 B, I01 (loops with no output, lane 2 and shell). |

### Where each file comes from and where the shell has it

- `(SYSTEM)PLANC-100:PROG`
  - from archive: `images/20e7dc2b17480b35d321fefc30f60076/NDDISK20.img.gz`, volume `ND-10309E`, as `FLOPPY-USER/PLANC-100-C:PROG`
  - from image: `HDD/BIGDISK0-L.IMG`, as `SYSTEM/PLANC-100-C:PROG`
  - shell root: not installed there
- `(SYSTEM)PLANC-100-F00:PROG`
  - from archive: `images/fd9a9296290fb76318e4ca1fe2a0eb63/DISK35.img.gz`, volume `10309F00-1S`, as `FLOPPY-USER/PLANC-100-F00:PROG`
  - from image: `Mega64/nd120/WD0.IMG`, as `SYSTEM/PLANC-100-F00:PROG`
  - shell root: not installed there
- `(SYSTEM)PLANC-100-A-I01:PROG`
  - from image: `c3/1325.img`, as `SYSTEM/PLANC-100-A-I01:PROG`
  - shell root: not installed there
- `(SYSTEM)PLANC-100-B-I01:PROG`
  - from image: `c3/1325.img`, as `SYSTEM/PLANC-100-B-I01:PROG`
  - shell root: not installed there

## Install on SINTRAN III

Version pages: [ND-10309A](ND-10309A/README.md), [ND-10309B](ND-10309B/README.md),
[ND-10309F](ND-10309F/README.md). The copies used here are taken from disk images and floppies:

- PLANC-100-C: floppy `ND-10309E` (archive NDDISK20) and installed on BIGDISK0-L and BD.IMG, the same
  bytes. **Install it as `PLANC-100:PROG`** (it opens `PLANC-100:PROG` with MON 50B; under the name
  PLANC-100-C it calls 65B and stops).
- PLANC-100-F00: floppy `10309F00-1S` (archive DISK35), the same bytes as on Mega64 WD0.IMG.
- PLANC-100-A-I01 / -B-I01: 1325.img (each image has other bytes; 1325.img is the one measured).

Sources go in with even parity and CR LF line ends; without parity the compiler adds `(PARITY ERRORS)`
to its summary line.

## Copy out to the shell root

```
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/PLANC-100-C:PROG' <ND images>/HDD/BIGDISK0-L.IMG   # never -p
cp /tmp/ndl-x/PLANC-100-C.PROG ~/ND100USERS/PLANC-100.PROG
```
Then `RUN-PROGRAM PLANC-100` and `COMPILE AS1:PLNC,"AS1:LIST","AS1"`, `EXIT`.

## Manuals

- [ND-10309A / ND-10309B PLANC FOR ND-100](../../../Reference-Manuals/ND-10309A%20PLANC%20FOR%20ND-100.md)
- [ND-860117-6-EN PLANC - User Guide and Reference Manual](../../../Reference-Manuals/ND-860117-6-EN%20PLANC%20-%20User%20Guide%20and%20Reference%20Manual.md)

## Known faults and open questions

- PLANC-100-A-I01, -B-I01: run as :PROG files, both loop with no output on lane 2 and in the shell (27B, 323B with segment 0, 34B, 33B). How they are meant to be started (inference: with a reentrant segment, RSEGM not 0) is not found.
- Fixed earlier: PLANC-100-F00 looped because nd100x loaded Bank 2 of a 2-bank :PROG from the wrong file offset (it is at 0x20200; nd100x 5a2ea22).
- Faults of the real compiler: nd-lang docs/real-compiler-faults.md.

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
