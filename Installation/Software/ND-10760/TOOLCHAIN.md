<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# CC-100 (ND-100 C): files, install and state

C-Compiler for ND-100 (CC-100) (ND-10760), ND-100, versions A.

The ND-100 C compiler: CC-100-A (the driver) writes the source to the scratch file and starts CC-COM-100 (the compiler) through MON 70B; CC-BRF-100 handles BRF files. Header files 100-*:H go under user C-INCLUDE; the CC-*-A.BRF files are its run-time parts.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs, byte-equal**. nd100x --shell: four test sources (HELLO:C to HELLO4:C) print the same text as lane 2 (banner, Errors: none, Code, Data, Chks) and give byte-equal .BRF files. CC-BRF-100 prints the same usage and -H text. Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 10. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. Installed on a pack copy from BIGDISK0-L.IMG (SYSTEM); the reference for the shell. Evidence: nd-lang docs/measurements/nd100-compilers-shell-2026-11-30.md section 10. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)CC-100-A:PROG` | 205824 | `40b084b2868ea5bfeabe11bcfe2aa5b7` | binary | n/a | The driver. |
| `(SYSTEM)CC-COM-100:PROG` | 243200 | `b4c5191257dc242fbed6d56a522a22bf` | binary | n/a | The compiler. |
| `(SYSTEM)CC-BRF-100:PROG` | 143360 | `368cf1a129732b603f9dd48316843d9a` | binary | n/a | BRF tool of the C system. |
| `(SYSTEM)CC-1BANK-A:BRF` | 58568 | `6534537ae8ee8e3ff6e9c57ba478ae52` | binary | n/a | Run-time part for 1-bank programs; CC-1HEADER-A, CC-1TRAILER-A, CC-2BANK-A, CC-2HEADER-A and CC-2TRAILER-A are on the same floppy and image. |
| `(C-INCLUDE)100-STDIO:H` | 1076 | `f1b5caaeeadd2cd94869db96aee2ca18` | text | plain | stdio header (with 100-CTYPE, -ERRNO, -FCNTL, -MATH, -SETJMP, -VARARGS on the same floppy). |
| `(C-INCLUDE)100-MATH:H` | 386 | `7c3b5b0f75d22fcbb4b069b0437f3dac` | text | even | math header; the only one of the seven with bit 7 set (in 217 of its 386 bytes) and LF line ends; the other six are plain text with CR LF. |

### Where each file comes from and where the shell has it

- `(SYSTEM)CC-100-A:PROG`
  - from archive: `images/7054b4d5484a10feca5e6b694fc6708e/ND-disk-00273.img.gz`, volume `10760A00-2`, as `FLOPPY-USER/CC-100-A:PROG`
  - from image: `HDD/BIGDISK0-L.IMG`, as `SYSTEM/CC-100-A:PROG`
  - shell root: not installed there
- `(SYSTEM)CC-COM-100:PROG`
  - from archive: `images/6265fdd3cb938a3cd0a6eb3fcd5f852a/ND-disk-00272.img.gz`, volume `10760A00-1`, as `FLOPPY-USER/CC-COM-100:PROG`
  - from image: `HDD/BIGDISK0-L.IMG`, as `SYSTEM/CC-COM-100:PROG`
  - shell root: not installed there
- `(SYSTEM)CC-BRF-100:PROG`
  - from archive: `images/6265fdd3cb938a3cd0a6eb3fcd5f852a/ND-disk-00272.img.gz`, volume `10760A00-1`, as `FLOPPY-USER/CC-BRF-100:PROG`
  - from image: `HDD/BIGDISK0-L.IMG`, as `SYSTEM/CC-BRF-100:PROG`
  - shell root: not installed there
- `(SYSTEM)CC-1BANK-A:BRF`
  - from archive: `images/7054b4d5484a10feca5e6b694fc6708e/ND-disk-00273.img.gz`, volume `10760A00-2`, as `FLOPPY-USER/CC-1BANK-A:BRF`
  - from image: `HDD/BIGDISK0-L.IMG`, as `SYSTEM/CC-1BANK-A:BRF`
  - shell root: not installed there
- `(C-INCLUDE)100-STDIO:H`
  - from archive: `images/6265fdd3cb938a3cd0a6eb3fcd5f852a/ND-disk-00272.img.gz`, volume `10760A00-1`, as `FLOPPY-USER/100-STDIO:H`
  - from image: `HDD/BIGDISK0-L.IMG`, as `C-INCLUDE/100-STDIO:H`
  - shell root: not installed there
- `(C-INCLUDE)100-MATH:H`
  - from archive: `images/6265fdd3cb938a3cd0a6eb3fcd5f852a/ND-disk-00272.img.gz`, volume `10760A00-1`, as `FLOPPY-USER/100-MATH:H`
  - from image: `HDD/BIGDISK0-L.IMG`, as `C-INCLUDE/100-MATH:H`
  - shell root: not installed there

## What the text files say

### `(C-INCLUDE)100-STDIO:H`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
/*      @(#)stdio.h     1.1 (Berkeley) 3/9/81   */
#define BUFSIZ  1024
#define _NFILE  20
# ifndef FILE
extern  struct  _iobuf {
        int     _cnt;
        char    *_ptr;
        char    *_base;
        int     _flag;
        int     _file;
} _iob[_NFILE];
# endif

#define _IOREAD 01
#define _IOWRT  02
#define _IONBF  04
#define _IOMYBUF        010
#define _IOEOF  020
#define _IOERR  040
#define _IOSTRG 0100
#define _IOLBF  0200
#define _IORW   0400
#define _IOTMP  01000
#define _BITIO  020000

#define NULL    0
#define FILE    struct _iobuf
#define EOF     (-1)

#define stdin   (&_iob[0])
#define stdout  (&_iob[1])
#define stderr  (&_iob[2])
#define stdtmp  (&_iob[3])
#define getchar()       getc(stdin)
#define putchar(x)      putc(x,stdout)
#define feof(p)         (((p)->_flag&_IOEOF)!=0)
#define ferror(p)       (((p)->_flag&_IOERR)!=0)
#define fileno(p)       ((p)->_file)

FILE    *fopen();
FILE    *fdopen();
FILE    *freopen();
FILE    *topen();
long    ftell();
char    *fgets();
#undef getc
#undef putc
```

</details>

File: [files/100-STDIO.H.txt](files/100-STDIO.H.txt)

### `(C-INCLUDE)100-MATH:H`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
extern double fabs(), floor(), ceil(), fmod(), ldexp(), frexp();
extern double sqrt(), hypot(), atof();
extern double sin(), cos(), tan(), asin(), acos(), atan(), atan2();
extern double exp(), log(), log10(), pow(), exp10();
extern double sinh(), cosh(), tanh();
extern double gamma();
extern double j0(), j1(), jn(), y0(), y1(), yn();

#define HUGE    1.701411733192644270e38
```

</details>

File: [files/100-MATH.H.txt](files/100-MATH.H.txt)

## Install on SINTRAN III

Floppies `10760A00-1` (CC-COM-100, CC-BRF-100, the 100-*:H headers) and `10760A00-2` (CC-100-A, the
CC-*-A.BRF files); version page [ND-10760A](ND-10760A/README.md). Installed on BIGDISK0-L.IMG: the
programs and BRF files on SYSTEM, the headers on C-INCLUDE, all the same bytes as the floppies.

Put the :PROG files on a pack WITHOUT parity (`ndtool --put` without `-p`); with `-p` CC-100-A stops with
`ERROR 24 AT 31637; PRIVILEGED INSTRUCTION`. Usage: `CC-100-A HELLO:C`.

## Copy out to the shell root

```
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/CC-*' <ND images>/HDD/BIGDISK0-L.IMG       # never -p
cp /tmp/ndl-x/CC-100-A.PROG /tmp/ndl-x/CC-COM-100.PROG /tmp/ndl-x/CC-BRF-100.PROG ~/ND100USERS/
```
CC-100-A starts CC-COM-100 by name through 70B, so both must be in the root. Not installed in
`~/ND100USERS` today (runs used a private root).

## Manuals

- [ND-60.214.01 CC-100 and CC-500 C-Compiler User Manual](../../../Reference-Manuals/ND-60.214.01%20CC-100%20and%20CC-500%20C-Compiler%20User%20Manual.md): 1.2 (C-INCLUDE), 5.4 (`<file>` is `(C-INCLUDE)100-FILE`)

## Known faults and open questions

- Fixed earlier: the scratch file 100B must stay open from CC-100-A to CC-COM-100, and 62B must give the length 73B set (ndmonlib 17a5fe0, 8372677).

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
