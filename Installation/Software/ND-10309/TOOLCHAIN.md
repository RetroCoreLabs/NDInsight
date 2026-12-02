<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# PLANC-100: files, install and state

PLANC for ND-100 (ND-10309), ND-100, versions C (version E banner), F00, A-I01, B-I01.

The ND-100 PLANC compilers, 2-bank :PROG files. PLANC-100-C prints "ND-100 PLANC COMPILER - JANUARY 20, 1984 VERSION E" and must be installed as PLANC-100:PROG, because it opens its own file by that name.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs, byte-equal**. nd100x --shell: PLANC-100-C (installed as PLANC-100:PROG) and PLANC-100-F00 compile tests/oracle100/AS1.PLNC; AS1.LIST (632 bytes) and AS1.BRF (250 bytes) are byte-equal to lane 2. PLANC-100-A-I01 (ndmonlib 95bcdca, 321B function 7) compiles nine sources of nd-lang tests/oracle100 (AS1, CHATLIB, PQ1, LVP, PKN6, PKN4, LS, EL8, EL5): the nine LIST and nine BRF files are byte-equal to lane 2. It runs without PLANC-100-B-I01 loaded: none of these compiles calls 322B GetSegmentNo, which is not built and stops by name (section 24). Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md sections 9, 11, 13, 24. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. PLANC-100-C compiles AS1.PLNC (the reference for the shell); nd-lang's planc100-oracle.sh runs PLANC-100 F/I there. PLANC-100-A-I01 and -B-I01, dumped reentrant as PLANC-100-I01 (nd-lang tools/image/lane2-planc100-i.sh), print "- ND-100 Planc Compiler - July 22, 1988   Version I" and compile the same nine sources. Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 13; nd-lang docs/measurements/planc100-f-vs-g-2026-10-18.md. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)PLANC-100:PROG` | 169984 | `284b53c6348ef0989f6cc4bcb5a9c7a7` | binary | n/a | PLANC-100-C (version E), installed under the name PLANC-100:PROG. |
| `(SYSTEM)PLANC-100-F00:PROG` | 169984 | `4794f7248f1e2f28c580ec5155dc0d91` | binary | n/a | PLANC-100 F00. |
| `(SYSTEM)PLANC-100-A-I01:PROG` | 397312 | `5545a832eefcbd58d05580e8dbdec68c` | binary | n/a | PLANC-100 I01, the main program (segment XPLANC1). |
| `(SYSTEM)PLANC-100-B-I01:PROG` | 395264 | `b5cd8969289f7c54a7027f5f5819888a` | binary | n/a | PLANC-100 I01, the second segment (XPLANC2). |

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
  - from image: `c3/2024/c3-recovered.img`, as `SYSTEM/PLANC-100-A-I01:PROG`
  - shell root: not installed there
- `(SYSTEM)PLANC-100-B-I01:PROG`
  - from image: `c3/2024/c3-recovered.img`, as `SYSTEM/PLANC-100-B-I01:PROG`
  - shell root: not installed there

## Install on SINTRAN III

Version pages: [ND-10309A](ND-10309A/README.md), [ND-10309B](ND-10309B/README.md),
[ND-10309F](ND-10309F/README.md). The copies used here are taken from disk images and floppies:

- PLANC-100-C: floppy `ND-10309E` (archive NDDISK20) and installed on BIGDISK0-L and BD.IMG, the same
  bytes. **Install it as `PLANC-100:PROG`** (it opens `PLANC-100:PROG` with MON 50B; under the name
  PLANC-100-C it calls 65B and stops).
- PLANC-100-F00: floppy `10309F00-1S` (archive DISK35), the same bytes as on Mega64 WD0.IMG.
- PLANC-100-A-I01 / -B-I01: c3/2024/c3-recovered.img. The copies on the five other 2024 reads of the same
  disk (c3_2024_1, _2, _5, _6, _7) are the same bytes. **Not the ones on c3/1325.img**: that read lost
  pages (11 pages of A are zero there, 29 of A and 1 of B differ), and they loop with no output.
  They are the main program and the second segment of one program, not two compilers. The lines ND
  installed them with, as they stand on the disk (HENT-MODE text):

  ```
  @DUMP-PROGRAM-REENTRANT PLANC-100-I01 (SYSTEM)PLANC-100-A-I01,XPLANC1
  @LOAD-REENTRANT-SEGMENT (SYSTEM)PLANC-100-B-I01,XPLANC2
  ```

  Then `PLANC-100-I01` at the @ prompt starts it. In the nd100x shell: `RUN-PROGRAM PLANC-100-A-I01`.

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

- PLANC-100-A-I01, -B-I01 from c3/1325.img loop with no output (27B, 323B with segment 0, 34B, 33B) on lane 2 and in the shell: the read of the disk lost pages. Use c3/2024/c3-recovered.img.
- Fixed earlier: PLANC-100-F00 looped because nd100x loaded Bank 2 of a 2-bank :PROG from the wrong file offset (it is at 0x20200; nd100x 5a2ea22).
- Faults of the real compiler: nd-lang docs/real-compiler-faults.md.

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
