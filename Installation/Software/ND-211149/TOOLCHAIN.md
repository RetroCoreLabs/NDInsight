<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# ND C (NC-A06 + CAT-500): files, install and state

ND C for ND-500/ND-5000 (ND-211149), ND-500, versions NC-A06, CAT-CAT5-B06.

The ND-500 C compiler that exists on the images: NC-A06 ("Norsk Data C - Version A06 - 1989-01-10") checks the source and starts CAT-CAT5-B06 (the CAT-500 code generator) through MON 317B, which writes the NRF object. NC is K&R C (1978), no prototypes. It is not the CC-500 the manual ND-60.214.01 describes. Linked with the ND Linker and the C run-time libraries NC-LIB and CAT-LIB.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs, byte-equal**. nd500x --monitor: a hello program compiles, links and runs. HW:NRF and HW:LIST are byte-equal to lane 2 when the shell runs as user SYSTEM with its clock set to the lane-2 time (the NRF holds the source name and the date); the :DOM differs only in the link lock. With the hand-made headers, `#include <500-stdio.h>` and a string.h program compile, link and run. fopen for writing runs since ndmonlib f65f455 (nd500x ac3101c), which keeps each file's access word and builds 237B SFACC: the 237B test program FW prints `OPEN 1` and `END` as on lane 2, and FW1:SYMB (5 bytes `ABC` CR LF) gets public R, friend R, own RWACD, as lane 2 gave it. The stdio program FS (fopen w/r, fprintf, getc, feof, ferror, fileno, putchar) gives the same console bytes as on lane 2 since 500-STDIO:H has NC-LIB-A06's own FILE layout (28 bytes, _NFILE 32), read from the library's code and data: putchar and fprintf(stdout) print, fileno(stdout) is 1, feof is 1 after the end. getc counts 12 of the file's 14 bytes on both (a CR LF read as one LF, inference). The empty line before `program ... terminated` is NC-LIB's own text, which starts with CR LF. Evidence: nd-lang docs/measurements/stdio-fs-2026-12-01.md; nd-lang docs/measurements/nc-hello-2026-11-30.md; nd-lang docs/measurements/nd500-c-headers-2026-12-01.md; nd-lang docs/measurements/file-access-2026-12-01.md; nd-lang docs/plan-monitor-calls.md M6b. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. ND5000.IMG has NC-A06, CAT-CAT5-B06, NC-LIB, CAT-LIB and USLIB3 on SYSTEM: `@NC-A`, `compile HW,"HW","HW"`, link with LINKER-B01, `@ND HW` prints HELLO WORLD. No header file exists on the pack, so `#include <stdio.h>` fails there. Evidence: nd-lang docs/measurements/nc-hello-2026-11-30.md section 1. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)NC-A06:DOM` | 333041 | `fef972e52da476cc3ebfc7904056ee2e` | binary | n/a | The C compiler (front end and command shell). Started as NC-A. |
| `(SYSTEM)CAT-CAT5-B06:DOM` | 280957 | `35073c52cf49d10d157d37a04878c4be` | binary | n/a | The CAT-500 code generator; NC starts it with MON 317B, and it starts NC again. |
| `(SYSTEM)NC-LIB:NRF` | 101442 | `aa7c8c027b363d5e7a85a8f232f99da3` | binary | n/a | C run-time library (95 modules), loaded by the C auto job. |
| `(SYSTEM)CAT-LIB:NRF` | 220885 | `716ae66fe6245bed8127a59286ec289c` | binary | n/a | CAT-500 run-time library (442 modules), loaded by the C auto job. |
| `(SYSTEM)USLIB3:NRF` | 522441 | `6cea01246937f26c71482e9008dcccfc` | binary | n/a | A library beside the C libraries on the pack; which program needs it is not known. |
| `(C-INCLUDE)500-STDIO:H` **NOT ORIGINAL** | 3685 | `c4532b684809fbef1f669ccb5acf47b1` | text | plain | MADE BY HAND from 100-STDIO:H (floppy 10760A00-1); the FILE layout (28 bytes), _NFILE 32, BUFSIZ 2048 and the flag bits are read from NC-LIB-A06's code and data (nd-lang docs/measurements/stdio-fs-2026-12-01.md section 3). |
| `(C-INCLUDE)500-CTYPE:H` **NOT ORIGINAL** | 1084 | `48d5ec09b53514c8843176c86ba5a361` | text | plain | MADE BY HAND from 100-CTYPE:H, unchanged lines. |
| `(C-INCLUDE)500-ERRNO:H` **NOT ORIGINAL** | 1144 | `25f4c7c9f64a641d86e444b9b5d42e41` | text | plain | MADE BY HAND from 100-ERRNO:H, unchanged lines. |
| `(C-INCLUDE)500-FCNTL:H` **NOT ORIGINAL** | 1288 | `98d6986d6205f1d0bcd37530dededf87` | text | plain | MADE BY HAND from 100-FCNTL:H, unchanged lines. |
| `(C-INCLUDE)500-MATH:H` **NOT ORIGINAL** | 899 | `44c155d5905d2522a5d543c78530826c` | text | plain | MADE BY HAND from 100-MATH:H; HUGE is the ND-100 value. |
| `(C-INCLUDE)500-SETJMP:H` **NOT ORIGINAL** | 516 | `f88c38afb22328037a827c7321f908ef` | text | plain | MADE BY HAND from 100-SETJMP:H; jmp_buf int[10] not proven for the ND-500. |
| `(C-INCLUDE)500-VARARGS:H` **NOT ORIGINAL** | 786 | `ec7d4d40688f5cd9264b0a6130c63aa1` | text | plain | MADE BY HAND from 100-VARARGS:H; char, short and double arguments not proven. |
| `(C-INCLUDE)500-STRING:H` **NOT ORIGINAL** | 538 | `7ed22e27dcd851970522d234d34fd10d` | text | plain | MADE BY HAND from ND-60.214.01 section 7.3.6 (no ND-100 file exists). |
| `(C-INCLUDE)500-MEMORY:H` **NOT ORIGINAL** | 553 | `8faa369a236cd5166c565b8ee7b75898` | text | plain | MADE BY HAND from ND-60.214.01 section 7.3.12 (no ND-100 file exists). |
| `(SYSTEM)DDBTABLES-G06:VTM` | 72186 | `6c147537db056cae6594e72c5a331807` | binary | n/a | Terminal type tables, read by the linker's and editors' terminal set-up (populate-system.sh requires a DDBTABLES*.VTM). |
| `(SYSTEM)UE-ERMSG-EN-C06:ERR` | 240896 | `2064612d2ab7d3ebabc959ed0b04f165` | binary | n/a | Error message texts of the user environment (populate-system.sh requires a UE-ERMSG*.ERR). |

### Where each file comes from and where the shell has it

- `(SYSTEM)NC-A06:DOM`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/NC-A06:DOM`
  - from host-folder: `FraTor/nc/nc-a06.dom`
  - shell root: nd500users: `SYSTEM/NC-A06.DOM`
- `(SYSTEM)CAT-CAT5-B06:DOM`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/CAT-CAT5-B06:DOM`
  - from host-folder: `CAT5-CAT/cat-cat5-b06.dom`
  - shell root: nd500users: `SYSTEM/CAT-CAT5-B06.DOM`
- `(SYSTEM)NC-LIB:NRF`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/NC-LIB:NRF`
  - from archive: `images/af1c6cb259465ea03f33d68f7eb32da4/Unique START part 2.img.gz`, volume `UNIQUE`, as `FLOPPY-USER/NC-LIB-A06:NRF`
  - shell root: nd500users: `SYSTEM/NC-LIB.NRF`
  - shell root: nd500users: `SYSTEM/NC-LIB-A06.NRF`
- `(SYSTEM)CAT-LIB:NRF`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/CAT-LIB:NRF`
  - from archive: `images/af1c6cb259465ea03f33d68f7eb32da4/Unique START part 2.img.gz`, volume `UNIQUE`, as `FLOPPY-USER/CAT-LIB-B06:NRF`
  - shell root: nd500users: `SYSTEM/CAT-LIB.NRF`
  - shell root: nd500users: `SYSTEM/CAT-LIB-B06.NRF`
- `(SYSTEM)USLIB3:NRF`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/USLIB3:NRF`
  - from archive: `images/af1c6cb259465ea03f33d68f7eb32da4/Unique START part 2.img.gz`, volume `UNIQUE`, as `FLOPPY-USER/USLIB3:NRF`
  - shell root: nd500users: `SYSTEM/USLIB3.NRF`
- `(C-INCLUDE)500-STDIO:H`
  - from nd-lang: `tools/image/nd500-c-include/500-STDIO.H`, master, plain text with LF; installed copy has even parity and CR LF
  - shell root: not installed there
- `(C-INCLUDE)500-CTYPE:H`
  - from nd-lang: `tools/image/nd500-c-include/500-CTYPE.H`
  - shell root: not installed there
- `(C-INCLUDE)500-ERRNO:H`
  - from nd-lang: `tools/image/nd500-c-include/500-ERRNO.H`
  - shell root: not installed there
- `(C-INCLUDE)500-FCNTL:H`
  - from nd-lang: `tools/image/nd500-c-include/500-FCNTL.H`
  - shell root: not installed there
- `(C-INCLUDE)500-MATH:H`
  - from nd-lang: `tools/image/nd500-c-include/500-MATH.H`
  - shell root: not installed there
- `(C-INCLUDE)500-SETJMP:H`
  - from nd-lang: `tools/image/nd500-c-include/500-SETJMP.H`
  - shell root: not installed there
- `(C-INCLUDE)500-VARARGS:H`
  - from nd-lang: `tools/image/nd500-c-include/500-VARARGS.H`
  - shell root: not installed there
- `(C-INCLUDE)500-STRING:H`
  - from nd-lang: `tools/image/nd500-c-include/500-STRING.H`
  - shell root: not installed there
- `(C-INCLUDE)500-MEMORY:H`
  - from nd-lang: `tools/image/nd500-c-include/500-MEMORY.H`
  - shell root: not installed there
- `(SYSTEM)DDBTABLES-G06:VTM`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/DDBTABLES-G06:VTM`
  - from archive: `images/8bfacec43c6a11c6686a4a83299381b4/ND-disk-00047.img.gz`, volume `210455G06-XX-01D`, as `FLOPPY-USER/DDBTABLES-G06:VTM`
  - shell root: nd500users: `SYSTEM/DDBTABLES-G06.VTM`, copied from the nd500x repository's GUEST folder by populate-system.sh
- `(SYSTEM)UE-ERMSG-EN-C06:ERR`
  - from archive: `images/03a6568773c6ee137e625f722a49f708/ND-disk-00036.img.gz`, volume `211227A00-EN-01D`, as `FLOPPY-USER/UE-ERMSG-EN-C06:ERR`
  - from image: `cv/BD.IMG`, as `SYSTEM/UE-ERMSG-EN-C06:ERR`, md5 here `322655ab4187015d5701d8bb5f65418f`, installed copy, 241664 bytes, other bytes than the floppy
  - shell root: nd500users: `SYSTEM/UE-ERMSG-EN-C06.ERR`, copied from the nd500x repository's GUEST folder by populate-system.sh

## Install on SINTRAN III

No install floppy for NC-A06 or CAT-CAT5-B06 was found; the only copies are on ND5000.IMG
(user SYSTEM). NC-LIB-A06, CAT-LIB-B06 and USLIB3 are also on the archive floppy "UNIQUE"
(`Unique START part 2`, user FLOPPY-USER). The working layout is that of ND5000.IMG, everything
on user SYSTEM:

```
@NC-A
Norsk Data C - Version: A06 - 1989-01-10
NC: compile HW,"HW","HW"
preprocessing   : ok
syntax check    : ok
semantic check  : ok
code generation : ok
NC: EXIT
@ND LINKER-B01
NDL: OPEN-DOMAIN "HW"
NDL: LOAD HW
NDL: CLOSE
NDL: EXIT
@ND HW
HELLO WORLD
program HW terminated
```

- The library names the C auto job loads are `(SYSTEM)NC-LIB` and `(SYSTEM)CAT-LIB` (no version
  suffix); ND5000.IMG has them under exactly those names.
- **Linking C needs the C auto job text under the name `LINKER-AUTO-FORT:JOB`**, because NC writes
  language code 1 (FORTRAN) into its objects. See the ND Linker page,
  [ND-211224 TOOLCHAIN.md](../ND-211224/TOOLCHAIN.md).
- **Header files.** None exists on any image read (366 NDFS images). The nine `500-*:H` files listed
  below are **made by hand, NOT ORIGINAL**, in nd-lang `tools/image/nd500-c-include/`, each marked in
  its first line. Installed under user C-INCLUDE with even parity and CR LF:
  `ndparity --root <root> COPY-IN <file> "(C-INCLUDE)500-NAME:H"`. NC does **not** add `500-` as the
  manual says CC-500 does: write `DIRECTORY C-INCLUDE` in NC and `#include <500-stdio.h>` in the source.
- Sources must carry CR LF line ends; put them in with `ndparity COPY-IN` (even parity).

## Copy out to the shell root

```
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/NC-A06:DOM' ND5000.IMG       # no -p for binary files
cp /tmp/ndl-x/NC-A06.DOM ~/ND500USERS/SYSTEM/
```
The same for CAT-CAT5-B06:DOM, NC-LIB:NRF, CAT-LIB:NRF, USLIB3:NRF. `~/ND500USERS/populate-system.sh`
copies them from the owner's vendor folder (`ND/500/FraTor/nc`, `CAT5-CAT`, `c-libs`) and fails
loudly when one is missing. The shell root keeps both `NC-LIB.NRF` and `NC-LIB-A06.NRF` (same bytes),
and both `CAT-LIB.NRF` and `CAT-LIB-B06.NRF`.

NC runs from the shell root's SYSTEM; the C auto job must be the user's own `LINKER-AUTO-FORT.JOB`
(see the linker page). The hand-made headers are NOT in `~/ND500USERS`; they were tried in a
private root only.

## Manuals

- [ND-60.214.01 CC-100 and CC-500 C-Compiler User Manual](../../../Reference-Manuals/ND-60.214.01%20CC-100%20and%20CC-500%20C-Compiler%20User%20Manual.md): 1.2 (headers under user C-INCLUDE), 5.2 (ND-500 sizes), 5.4 (`<file>` is `(C-INCLUDE)500-FILE` for CC-500), 7.2-7.4 (library). Describes CC-500, not NC; no NC manual was found.
- [NDInsight guide NC C compiler guide (measured behaviour of NC-A06)](../../../Developer/ND500/NC-C-COMPILER-GUIDE.md): section 8 (how NC looks for include files)

## Known faults and open questions

- No ND-500 C header file exists on any image read (nd-lang docs/BUGS.md P11). The nine hand-made files are NOT ORIGINAL; replace them when the real ones turn up.
- NC does not put `500-` in front of an angle-bracket include name, unlike what ND-60.214.01 section 5.4 says for CC-500 (measured, nd-lang docs/measurements/nd500-c-headers-2026-12-01.md section 3).
- NC-LIB reads a CR LF from a file as one LF in getc (12 of 14 bytes of `LINE 42` CR LF `TWO` CR LF, the same on lane 2; inference from the count, GETC's code not fully decoded). nd-lang docs/measurements/stdio-fs-2026-12-01.md.
- NC writes FORTRAN's language code 1 into its NRF, so the linker runs LINKER-AUTO-FORT:JOB for C (nd-lang docs/measurements/linker-auto-job-2026-12-01.md; linker page).
- C fed to NC must be K&R 1978 style; ANSI prototypes are refused (~/ND500USERS/README.md).
- Shell root: SYSTEM/DDBTABLES-G06.VTM (72185 bytes) is one byte shorter than the ND5000.IMG and floppy copy (72186) and SYSTEM/UE-ERMSG-EN-C06.ERR matches neither the floppy nor BD.IMG; both came from the nd500x repository's GUEST folder (populate-system.sh). Found by check_toolchain_files.py 2026-12-01; not changed.

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
