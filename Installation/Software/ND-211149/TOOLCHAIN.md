<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# ND C (NC-A06 + CAT-500): files, install and state

ND C for ND-500/ND-5000 (ND-211149), ND-500, versions NC-A06, CAT-CAT5-B06.

The ND-500 C compiler that exists on the images: NC-A06 ("Norsk Data C - Version A06 - 1989-01-10") checks the source and starts CAT-CAT5-B06 (the CAT-500 code generator) through MON 317B, which writes the NRF object. NC is K&R C (1978), no prototypes. It is not the CC-500 the manual ND-60.214.01 describes. Linked with the ND Linker and the C run-time libraries NC-LIB and CAT-LIB.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs, byte-equal**. nd500x --monitor: a hello program compiles, links and runs. HW:NRF and HW:LIST are byte-equal to lane 2 when the shell runs as user SYSTEM with its clock set to the lane-2 time (the NRF holds the source name and the date); the :DOM differs only in the link lock. With ND's own headers (floppy cat-nc-500.img, 2026-12-02) and `DIRECTORY` set, `#include <stdio.h>` works: ND's EXAMPLE:C and the probes NCD and FS compile, link and run, and give the same output as lane 2 where lane 2 compiles them. fopen for writing runs since ndmonlib f65f455 (nd500x ac3101c), which keeps each file's access word and builds 237B SFACC: the 237B test program FW prints `OPEN 1` and `END` as on lane 2, and FW1:SYMB (5 bytes `ABC` CR LF) gets public R, friend R, own RWACD, as lane 2 gave it. The stdio program FS (fopen w/r, fprintf, getc, feof, ferror, fileno, putchar) gives the same console bytes as on lane 2 since 2026-12-01 (then with a hand-made header whose FILE layout, 28 bytes and _NFILE 32, was read from NC-LIB's code; ND's STDIO:H has the same layout): putchar and fprintf(stdout) print, fileno(stdout) is 1, feof is 1 after the end. getc counts 12 of the file's 14 bytes on both (a CR LF read as one LF, inference). The empty line before `program ... terminated` is NC-LIB's own text, which starts with CR LF. Evidence: nd-lang docs/measurements/stdio-fs-2026-12-01.md; nd-lang docs/measurements/nc-hello-2026-11-30.md; nd-lang docs/measurements/nd500-c-headers-2026-12-01.md; nd-lang docs/measurements/file-access-2026-12-01.md; nd-lang docs/plan-monitor-calls.md M6b. |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. ND5000.IMG has NC-A06, CAT-CAT5-B06, NC-LIB, CAT-LIB and USLIB3 on SYSTEM: `@NC-A`, `compile HW,"HW","HW"`, link with LINKER-B01, `@ND HW` prints HELLO WORLD. ND5000.IMG has no header file; ~/lane2-packs/nc500/ND5000-NC.IMG is a kept copy with ND's fourteen headers on SYSTEM as NAME:H, and its NC-LIB:NRF is the November 1989 library (NC-LIB-A06-10274), with the January 1989 one as NC-LIB-A06:NRF; ND5000.IMG has the January one as NC-LIB:NRF. With the headers and `DIRECTORY` set, EXAMPLE, NCD and FS (old header) give the same output and the same NRF bytes as the shell. Open: a source that uses ND's putc macro (putchar) stops in CAT-500 with `undeclared CAT identifier` here, while the shell compiles and runs it (nd-lang BUGS.md P19). Evidence: nd-lang docs/measurements/nc-hello-2026-11-30.md section 1; nd-lang docs/measurements/stdio-fs-2026-12-01.md sections 4 and 5. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)NC-A06:DOM` | 333041 | `fef972e52da476cc3ebfc7904056ee2e` | binary | n/a | The C compiler (front end and command shell). Started as NC-A. |
| `(SYSTEM)CAT-CAT5-B06:DOM` | 280957 | `35073c52cf49d10d157d37a04878c4be` | binary | n/a | The CAT-500 code generator; NC starts it with MON 317B, and it starts NC again. |
| `(SYSTEM)NC-LIB:NRF, the January 1989 build (NC-LIB-A06)` | 101442 | `aa7c8c027b363d5e7a85a8f232f99da3` | binary | n/a | C run-time library of January 1989 (first module text NC-LIB-A06.FROM.890116). On ND5000.IMG it is NC-LIB:NRF, which the C auto job loads. In the shell roots it is NC-LIB-A06 since 2026-12-02; NC-LIB there is the November 1989 build. |
| `(SYSTEM)CAT-LIB:NRF` | 220885 | `716ae66fe6245bed8127a59286ec289c` | binary | n/a | CAT-500 run-time library (442 modules), loaded by the C auto job. |
| `(SYSTEM)USLIB3:NRF` | 522441 | `6cea01246937f26c71482e9008dcccfc` | binary | n/a | A library beside the C libraries on the pack; which program needs it is not known. |
| `(CAT-NC-500)CTYPE-A06:H` | 1078 | `00c9137f0b2e0543d15d06ce75614d77` | text | even | character class macros over the table _ctype (indexed with offset 1). Created 1989-06-05 10:59:56; LF line ends. NC finds it as CTYPE:H in the DIRECTORY user. |
| `(CAT-NC-500)ERRNO-A06:H` | 1906 | `86c94c22c77f32efb7d656885983e136` | text | even | errno numbers 1 to 36 and extern errno, OSerrno. Created 1989-06-05 11:00:01; LF line ends. NC finds it as ERRNO:H in the DIRECTORY user. |
| `(CAT-NC-500)FCNTL-A06:H` | 1128 | `c46b2da3d45cddf070df2ee5bbd6630a` | text | even | open and fcntl flags, with the SINTRAN ones O_S3NABBR, O_S3CHAR, O_S3SEG, O_S3COM, O_S3BYTE. Created 1989-06-05 11:00:07; LF line ends. NC finds it as FCNTL:H in the DIRECTORY user. |
| `(CAT-NC-500)FILE-A06:H` | 1111 | `b9897f44de9bc0f27687a89a4cf3b450` | text | even | the open flags of FCNTL:H without the fcntl requests, plus the access test values R_OK..F_OK. Created 1989-06-05 11:00:13; LF line ends. NC finds it as FILE:H in the DIRECTORY user. |
| `(CAT-NC-500)MATH-A06:H` | 1974 | `0f7490fade39e50ddab010c8643c730f` | text | even | maths functions; HARDWARE selects ND-500 micro-code instructions; HUGE = MAXFLOAT 5.78960377169117e76. Created 1989-06-05 11:00:16; LF line ends. NC finds it as MATH:H in the DIRECTORY user. |
| `(CAT-NC-500)MEMORY-A06:H` | 164 | `2d042c2f59bdba7f2498463d0d2f8674` | text | even | memccpy, memchr, memcpy, memset (no memcmp). Created 1989-06-05 11:00:20; LF line ends. NC finds it as MEMORY:H in the DIRECTORY user. |
| `(CAT-NC-500)SETJMP-A06:H` | 334 | `28d195743298161a61c2bdbea180ada5` | text | even | jmp_buf is int[2]. Created 1989-06-05 11:00:29; LF line ends. NC finds it as SETJMP:H in the DIRECTORY user. |
| `(CAT-NC-500)STAT-A06:H` | 1674 | `5676101cdc8908d54b148a1b17711a69` | text | even | struct stat and the file mode bits. Created 1989-06-05 11:00:35; LF line ends. NC finds it as STAT:H in the DIRECTORY user. |
| `(CAT-NC-500)STDIO-A06:H` | 2560 | `2784ed557ac25169fcb56319ed828018` | text | even | FILE = struct _iobuf (28 bytes), _NFILE 32, BUFSIZ 2048 (1024 under ND100), flag bits 0001-01000, getc/putc macros under ND500. Created 1989-06-05 11:00:40; LF line ends. NC finds it as STDIO:H in the DIRECTORY user. |
| `(CAT-NC-500)STRING-A06:H` | 391 | `da25a3f0508fb017022596faed928cd6` | text | even | string functions, also strcpyn, strcatn, index, rindex, strtol, atol. Created 1989-06-05 11:00:45; LF line ends. NC finds it as STRING:H in the DIRECTORY user. |
| `(CAT-NC-500)TIME-A06:H` | 1051 | `7f29666a7c1c41cd89ac8fe612353c60` | text | even | struct tm and the time functions. Created 1989-06-05 11:00:48; LF line ends. NC finds it as TIME:H in the DIRECTORY user. |
| `(CAT-NC-500)TIMEB-A06:H` | 551 | `cfb10fdffb07577c930882b778a885ab` | text | even | struct timeb. Created 1989-06-05 11:00:51; LF line ends. NC finds it as TIMEB:H in the DIRECTORY user. |
| `(CAT-NC-500)TIMES-A06:H` | 427 | `c707663fc9efe7aa65f8cfbe245a560d` | text | even | struct tms. Created 1989-06-05 11:00:56; LF line ends. NC finds it as TIMES:H in the DIRECTORY user. |
| `(CAT-NC-500)TYPES-A06:H` | 570 | `20c63c996598d44e4feba681a65b7ede` | text | even | system types. Created 1989-06-05 11:01:02; LF line ends. NC finds it as TYPES:H in the DIRECTORY user. |
| `(C-INCLUDE)500-VARARGS:H` **NOT ORIGINAL** | 786 | `ec7d4d40688f5cd9264b0a6130c63aa1` | text | plain | MADE BY HAND from 100-VARARGS:H; char, short and double arguments not proven. The NC-A06 floppy has no varargs header, so this is the one header still not original (nd-lang BUGS.md P11). |
| `(CAT-NC-500)NC-LIB-A06-10274:NRF` | 104068 | `9b366bc10a6a4e8f4567259d3d608c8c` | binary | n/a | The default C run-time library since 2026-12-02 (NC-LIB in the shell roots and on the lane-2 pack ND5000-NC.IMG). Its first module text is NC-LIB-A06.FROM.891117 (the January build says FROM.890116). Created 1989-11-22 09:06:32. Same 104 modules; 19 changed, the OPEN module grows from 5187 to 7576 bytes and adds the entry SEGMENT_NUMBER and calls to RESERVERESOURCE, RELEASERESOURCE, CLOSEFILE, MAP_S3_ERROR; also changed FREAD, EXECVE/EXECLP/EXECVP, _FILBUF/GETC/_GETC, _FLSBUF/PUTC/_PUTC, FFLUSH, CLOSE/DUP2/SYNC, READ, WRITE, FSYNC, STAT and friends, POW, STRTOK, ECVT/FCVT, LSEEK, ISATTY, S3__FD, DUP, STRTOL. _IOB is unchanged. nd-lang docs/measurements/stdio-fs-2026-12-01.md sections 5 and 6. |
| `(CAT-NC-500)EXAMPLE:C` | 227 | `07bc0886390790c004c7f5d0acaa355b` | text | even | ND's test program: prints --- Test Example --- and i = n --> j = n*n for 0 to 15. Created 1989-06-05 11:01:04. Same output on both lanes with the real STDIO:H (nd-lang tools/image/nd500-probes/EXAMPLE.C). |
| `(CAT-NC-500)EXAMPLE:MODE` | 322 | `922eaaba815bcb419ec16946f26de99d` | text | even | ND's mode file that compiles EXAMPLE with NC (option d-), links it with LINKER (NC-LIB of CAT-NC-500, CAT-LIB) and runs it. It sets no include DIRECTORY, so #include <stdio.h> is not found unless one is set (measured on both lanes). Created 1989-06-05 11:01:06. |
| `(SYSTEM)DDBTABLES-G06:VTM` | 72186 | `6c147537db056cae6594e72c5a331807` | binary | n/a | Terminal type tables, read by the linker's and editors' terminal set-up (populate-system.sh requires a DDBTABLES*.VTM). |
| `(SYSTEM)UE-ERMSG-EN-C06:ERR` | 240896 | `2064612d2ab7d3ebabc959ed0b04f165` | binary | n/a | Error message texts of the user environment (populate-system.sh requires a UE-ERMSG*.ERR). |

### Where each file comes from and where the shell has it

- `(SYSTEM)NC-A06:DOM`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/NC-A06:DOM`
  - from host-folder: `FraTor/nc/nc-a06.dom`
  - from image: `500/FraTor/nc/cat-nc-500.img`, as `CAT-NC-500/NC-A06:DOM`
  - shell root: nd500users: `SYSTEM/NC-A06.DOM`
- `(SYSTEM)CAT-CAT5-B06:DOM`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/CAT-CAT5-B06:DOM`
  - from host-folder: `CAT5-CAT/cat-cat5-b06.dom`
  - shell root: nd500users: `SYSTEM/CAT-CAT5-B06.DOM`
- `(SYSTEM)NC-LIB:NRF, the January 1989 build (NC-LIB-A06)`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/NC-LIB:NRF`
  - from archive: `images/af1c6cb259465ea03f33d68f7eb32da4/Unique START part 2.img.gz`, volume `UNIQUE`, as `FLOPPY-USER/NC-LIB-A06:NRF`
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
- `(CAT-NC-500)CTYPE-A06:H`
  - from image: `500/FraTor/nc/cat-nc-500.img`, as `CAT-NC-500/CTYPE-A06:H`
  - from nd-lang: `tools/image/nd500-c-include/CTYPE.H`, md5 here `9d80d69b275753c8f74df561945b028c`, bit 7 cleared, nothing else changed
  - shell root: nd500users: `SYSTEM/CTYPE.H`
- `(CAT-NC-500)ERRNO-A06:H`
  - from image: `500/FraTor/nc/cat-nc-500.img`, as `CAT-NC-500/ERRNO-A06:H`
  - from nd-lang: `tools/image/nd500-c-include/ERRNO.H`, md5 here `203969bd47dbef0abf0384f45f0ae22e`, bit 7 cleared, nothing else changed
  - shell root: nd500users: `SYSTEM/ERRNO.H`
- `(CAT-NC-500)FCNTL-A06:H`
  - from image: `500/FraTor/nc/cat-nc-500.img`, as `CAT-NC-500/FCNTL-A06:H`
  - from nd-lang: `tools/image/nd500-c-include/FCNTL.H`, md5 here `29100f8e67ce98b0d6c6c84b6c860667`, bit 7 cleared, nothing else changed
  - shell root: nd500users: `SYSTEM/FCNTL.H`
- `(CAT-NC-500)FILE-A06:H`
  - from image: `500/FraTor/nc/cat-nc-500.img`, as `CAT-NC-500/FILE-A06:H`
  - from nd-lang: `tools/image/nd500-c-include/FILE.H`, md5 here `66573baf7ecca9386a4c8fff951ee74e`, bit 7 cleared, nothing else changed
  - shell root: nd500users: `SYSTEM/FILE.H`
- `(CAT-NC-500)MATH-A06:H`
  - from image: `500/FraTor/nc/cat-nc-500.img`, as `CAT-NC-500/MATH-A06:H`
  - from nd-lang: `tools/image/nd500-c-include/MATH.H`, md5 here `c5a12b73dd1beb5b8b991522c4b92ea3`, bit 7 cleared, nothing else changed
  - shell root: nd500users: `SYSTEM/MATH.H`
- `(CAT-NC-500)MEMORY-A06:H`
  - from image: `500/FraTor/nc/cat-nc-500.img`, as `CAT-NC-500/MEMORY-A06:H`
  - from nd-lang: `tools/image/nd500-c-include/MEMORY.H`, md5 here `3ab9601749b3050669f9dfffcf8d184c`, bit 7 cleared, nothing else changed
  - shell root: nd500users: `SYSTEM/MEMORY.H`
- `(CAT-NC-500)SETJMP-A06:H`
  - from image: `500/FraTor/nc/cat-nc-500.img`, as `CAT-NC-500/SETJMP-A06:H`
  - from nd-lang: `tools/image/nd500-c-include/SETJMP.H`, md5 here `44aadd9029e0949f6203af896b7cb8f8`, bit 7 cleared, nothing else changed
  - shell root: nd500users: `SYSTEM/SETJMP.H`
- `(CAT-NC-500)STAT-A06:H`
  - from image: `500/FraTor/nc/cat-nc-500.img`, as `CAT-NC-500/STAT-A06:H`
  - from nd-lang: `tools/image/nd500-c-include/STAT.H`, md5 here `e874e4c92b316828464662f03059730d`, bit 7 cleared, nothing else changed
  - shell root: nd500users: `SYSTEM/STAT.H`
- `(CAT-NC-500)STDIO-A06:H`
  - from image: `500/FraTor/nc/cat-nc-500.img`, as `CAT-NC-500/STDIO-A06:H`
  - from nd-lang: `tools/image/nd500-c-include/STDIO.H`, md5 here `bbc2225be57c77aeb10391d8cd23cf28`, bit 7 cleared, nothing else changed
  - shell root: nd500users: `SYSTEM/STDIO.H`
- `(CAT-NC-500)STRING-A06:H`
  - from image: `500/FraTor/nc/cat-nc-500.img`, as `CAT-NC-500/STRING-A06:H`
  - from nd-lang: `tools/image/nd500-c-include/STRING.H`, md5 here `9a9a5b75a4bb1035e2b4f0b48513a735`, bit 7 cleared, nothing else changed
  - shell root: nd500users: `SYSTEM/STRING.H`
- `(CAT-NC-500)TIME-A06:H`
  - from image: `500/FraTor/nc/cat-nc-500.img`, as `CAT-NC-500/TIME-A06:H`
  - from nd-lang: `tools/image/nd500-c-include/TIME.H`, md5 here `3583f74eed951f876c96b888f37e2ae1`, bit 7 cleared, nothing else changed
  - shell root: nd500users: `SYSTEM/TIME.H`
- `(CAT-NC-500)TIMEB-A06:H`
  - from image: `500/FraTor/nc/cat-nc-500.img`, as `CAT-NC-500/TIMEB-A06:H`
  - from nd-lang: `tools/image/nd500-c-include/TIMEB.H`, md5 here `0ad68882e93dd4b8a757ef4878138abe`, bit 7 cleared, nothing else changed
  - shell root: nd500users: `SYSTEM/TIMEB.H`
- `(CAT-NC-500)TIMES-A06:H`
  - from image: `500/FraTor/nc/cat-nc-500.img`, as `CAT-NC-500/TIMES-A06:H`
  - from nd-lang: `tools/image/nd500-c-include/TIMES.H`, md5 here `859ea823c0ccc5f6905543f99c2e6f0c`, bit 7 cleared, nothing else changed
  - shell root: nd500users: `SYSTEM/TIMES.H`
- `(CAT-NC-500)TYPES-A06:H`
  - from image: `500/FraTor/nc/cat-nc-500.img`, as `CAT-NC-500/TYPES-A06:H`
  - from nd-lang: `tools/image/nd500-c-include/TYPES.H`, md5 here `215bfc83a71de9ab3564b1d3ad39ac42`, bit 7 cleared, nothing else changed
  - shell root: nd500users: `SYSTEM/TYPES.H`
- `(C-INCLUDE)500-VARARGS:H`
  - from nd-lang: `tools/image/nd500-c-include/500-VARARGS.H`
  - shell root: not installed there
- `(CAT-NC-500)NC-LIB-A06-10274:NRF`
  - from image: `500/FraTor/nc/cat-nc-500.img`, as `CAT-NC-500/NC-LIB-A06-10274:NRF`
  - shell root: nd500users: `SYSTEM/NC-LIB-A06-10274.NRF`
  - shell root: nd500users: `SYSTEM/NC-LIB.NRF`
- `(CAT-NC-500)EXAMPLE:C`
  - from image: `500/FraTor/nc/cat-nc-500.img`, as `CAT-NC-500/EXAMPLE:C`
  - shell root: not installed there
- `(CAT-NC-500)EXAMPLE:MODE`
  - from image: `500/FraTor/nc/cat-nc-500.img`, as `CAT-NC-500/EXAMPLE:MODE`
  - shell root: not installed there
- `(SYSTEM)DDBTABLES-G06:VTM`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/DDBTABLES-G06:VTM`
  - from archive: `images/8bfacec43c6a11c6686a4a83299381b4/ND-disk-00047.img.gz`, volume `210455G06-XX-01D`, as `FLOPPY-USER/DDBTABLES-G06:VTM`
  - shell root: nd500users: `SYSTEM/DDBTABLES-G06.VTM`, copied from the nd500x repository's GUEST folder by populate-system.sh
- `(SYSTEM)UE-ERMSG-EN-C06:ERR`
  - from archive: `images/03a6568773c6ee137e625f722a49f708/ND-disk-00036.img.gz`, volume `211227A00-EN-01D`, as `FLOPPY-USER/UE-ERMSG-EN-C06:ERR`
  - from image: `cv/BD.IMG`, as `SYSTEM/UE-ERMSG-EN-C06:ERR`, md5 here `322655ab4187015d5701d8bb5f65418f`, installed copy, 241664 bytes, other bytes than the floppy
  - shell root: nd500users: `SYSTEM/UE-ERMSG-EN-C06.ERR`, copied from the nd500x repository's GUEST folder by populate-system.sh

## What the text files say

### `(CAT-NC-500)CTYPE-A06:H`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
/* NC - Norsk Data C - "ctype.h" std include file Apr-08-88 */
/* character predicates */
#ifndef _STD_CTYPE_INC
#define _STD_CTYPE_INC
#define _U 01
#define _L 02
#define _N 04
#define _S 010
#define _P 020
#define _C 040
#define _B 0100
#define _X 0200

/* array indexed with offset 1 returning 0 for EOF */
#ifdef ND100
extern unsigned char _ctype[257];
#else
extern unsigned char _ctype[];
#endif

#define isalpha(c)  (_ctype[(c)+1]&(_U|_L))
#define isupper(c)  (((c)>='A')&&((c)<='Z'))
#define islower(c)  (((c)>='a')&&((c)<='z'))
#define isdigit(c)  (((c)>='0')&&((c)<='9'))
#define isxdigit(c) (_ctype[(c)+1]&_X)
#define isalnum(c)  (_ctype[(c)+1]&(_U|_L|_N))
#define isspace(c)  (_ctype[(c)+1]&_S)
#define ispunct(c)  (_ctype[(c)+1]&_P)
#define isprint(c)  (_ctype[(c)+1]&(_P|_U|_L|_N|_B))
#define isgraph(c)  (_ctype[(c)+1]&(_P|_U|_L|_N))
#define iscntrl(c)  (((c)>=0200)||(_ctype[(c)+1]&_C))
#define isascii(c)  (((c)>=0)&&((c)<=0177))
#define _toupper(c) ((c)-32)
#define _tolower(c) ((c)+32)
#define toascii(c)  ((c)&0177)
#endif
```

</details>

File: [files/CTYPE-A06.H.txt](files/CTYPE-A06.H.txt)

### `(CAT-NC-500)ERRNO-A06:H`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
/* NC - Norsk Data C -  "errno.h" standard io include file  Aug-08-86 */
/* error codes returned in "errno" after failed IO operations */

#ifndef _STD_ERRNO_INC
#define _STD_ERRNO_INC
#define EPERM    1   /* Not super-user */
#define ENOENT   2   /* No such file or directory */
#define ESRCH    3   /* No such process */
#define EINTR    4   /* interrupted system call */
#define EIO      5   /* I/O error */
#define ENXIO    6   /* No such device or address */
#define E2BIG    7   /* Arg list too long */
#define ENOEXEC  8   /* Exec format error */
#define EBADF    9   /* Bad file number */
#define ECHILD   10  /* No children */
#define EAGAIN   11  /* No more processes */
#define ENOMEM   12  /* Not enough core */
#define EACCES   13  /* Permission denied */
#define EFAULT   14  /* Bad address */
#define ENOTBLK  15  /* Block device required */
#define EBUSY    16  /* Mount device busy */
#define EEXIST   17  /* File exists */
#define EXDEV    18  /* Cross-device link */
#define ENODEV   19  /* No such device */
#define ENOTDIR  20  /* Not a directory */
#define EISDIR   21  /* Is a directory */
#define EINVAL   22  /* Invalid argument */
#define ENFILE   23  /* File table overflow */
#define EMFILE   24  /* Too many open files */
#define ENOTTY   25  /* Not a typewriter */
#define ETXTBSY  26  /* Text file busy */
#define EFBIG    27  /* File too large */
#define ENOSPC   28  /* No space left on device */
#define ESPIPE   29  /* Illegal seek */
#define EROFS    30  /* Read only file system */
#define EMLINK   31  /* Too many links */
#define EPIPE    32  /* Broken pipe */
#define EDOM     33  /* Math arg out of domain of func */
#define ERANGE   34  /* Math result not representable */
#define ENOMSG   35  /* No message of desired type */
#define EIDRM    36  /* Identifier removed */

extern int errno;
extern int OSerrno;
#endif
```

</details>

File: [files/ERRNO-A06.H.txt](files/ERRNO-A06.H.txt)

### `(CAT-NC-500)FCNTL-A06:H`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
/* NC - Norsk Data C -  "fcntl.h" standard io include file  Aug-08-86 */
/* flags for open and fcntl */

#ifndef _STD_FCNTL_INC
#define _STD_FCNTL_INC
/* flags for open */
#define O_RDONLY    0 /* open for read access */
#define O_WRONLY    1 /* open for write access */
#define O_RDWR      2 /* open for read and write access */
#define O_NDELAY    4 /* don't access locked files */
#define O_APPEND    8 /* set file position to the end-of-file */
#define O_CREAT    16 /* open and create, if necessary */
#define O_TRUNC    32 /* open with truncation */
#define O_EXCL     64 /* exclusive open */
#define O_S3NABBR 128 /* no abbreviated file name allowed */
#define O_S3CHAR  256 /* remove parity bits on read */
#define O_S3SEG   512 /* connect to a segment */
#define O_S3COM  2048 /* open file with common access */
#define O_S3BYTE 4096 /* file of byte (ND100) */

/* flags for fcntl */
#define F_DUPFD 0 /* Duplicate fildes */
#define F_GETFD 1 /* Get fildes flags */
#define F_SETFD 2 /* Set fildes flags */
#define F_GETFL 3 /* Get file flags */
#define F_SETFL 4 /* Set file flags */
#endif
```

</details>

File: [files/FCNTL-A06.H.txt](files/FCNTL-A06.H.txt)

### `(CAT-NC-500)FILE-A06:H`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
/* NC - Norsk Data C -  "file.h" standard io include file  Aug-08-86 */
/* flags for operations on file descriptors */
#ifndef _STD_FILE_INC
#define _STD_FILE_INC
/* flags for open */
#define O_RDONLY    0 /* open for read access */
#define O_WRONLY    1 /* open for write access */
#define O_RDWR      2 /* open for read and write access */
#define O_NDELAY    4 /* don't access locked files */
#define O_APPEND    8 /* set file position to the end-of-file */
#define O_CREAT    16 /* open and create, if necessary */
#define O_TRUNC    32 /* open with truncation */
#define O_EXCL     64 /* exclusive open */
#define O_S3NABBR 128 /* no abbreviated file name allowed */
#define O_S3CHAR  256 /* remove parity bits on read */
#define O_S3SEG   512 /* connect to a segment */
#define O_S3COM  2048 /* open file with common access */
#define O_S3BYTE 4096 /* file of byte (ND100) */

#define R_OK 4 /* test for read  permission */
#define W_OK 2 /* test for write permission */
#define X_OK 1 /* test for execute/search permission */
#define F_OK 0 /* test for presence of file */
#endif
```

</details>

File: [files/FILE-A06.H.txt](files/FILE-A06.H.txt)

### `(CAT-NC-500)MATH-A06:H`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
/* NC - Norsk Data C -  "math.h" standard include file  Nov-13-86 */
/* mathematical functions: use "define HARDWARE 1" to get micro code */
/* versions of sin,cos,etc. */
#ifndef _STD_MATH_INC
#define _STD_MATH_INC
#ifndef HARDWARE
#define _Minstr(no) 
#else
#define _Minstr(no) #no
#endif
#define abs(e) (((e)<0)?-(e):(e))
extern double acos _Minstr(1208)();
extern double asin _Minstr(1206)();
extern double atan _Minstr(1210)();
extern double atan2();
extern double atof();
extern double cabs();
/* #define ceil(x) (-floor(-(x))) */
extern double ceil();
extern double cos _Minstr(1207)();
extern double cosh();
extern double erf();
extern double erfc();
extern double exp _Minstr(1212)();
extern double fabs();
extern double floor();
extern double fmod();
extern double frexp();
extern double gamma();
extern double hypot();
extern double j0();
extern double j1();
extern double jn();
extern double ldexp();
extern double log _Minstr(1213)();
extern double modf();
extern double pow();
extern int    signgam;
extern double sin _Minstr(1205)();
extern double sinh();
extern double sqrt _Minstr(1204)();
extern double tan _Minstr(1209)();
extern double tanh();
extern double y0();
extern double y1();
extern double yn();
extern int ipow _Minstr(1202)();  /* int ** int */
extern double dpow _Minstr(1201)();  /* double ** int */
extern double dint _Minstr(1034)();  /* integer part */
extern double dintr _Minstr(1035)(); /* integer part with rounding */
#ifdef HARDWARE
extern double log2 _Minstr(1214)();
extern double log10 _Minstr(1215)();
#else
#define log2(z) (log(z)/log(2.))
#define log10(z) (log(z)/log(10.))
#endif
#define EDOM     33 /* "errno" value if argument is illegal  */
#define ERANGE   34 /* "errno" value if result would be ill. */
#define MAXDOUBLE 5.78960446186580e76
#define MAXFLOAT  5.78960377169117e76
#define HUGE_VAL  MAXFLOAT
#define HUGE      MAXFLOAT
#undef  _Minstr
#endif
```

</details>

File: [files/MATH-A06.H.txt](files/MATH-A06.H.txt)

### `(CAT-NC-500)MEMORY-A06:H`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
/* NC - Norsk Data C -  "memory.h" standard include file  Dec-16-86 */

extern char
       *memccpy(),
       *memchr(),
       *memcpy(),
       *memset();
```

</details>

File: [files/MEMORY-A06.H.txt](files/MEMORY-A06.H.txt)

### `(CAT-NC-500)SETJMP-A06:H`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
/* NC - Norsk Data C -  "setjmp.h" standard include file  Aug-08-86 */
/* global jumps are handled by :                */
/* int  setjmp (env) jmp_buf env  and           */
/* void longjmp (env, val) jmpbuf env; int val; */
#ifndef _STD_SETJMP_INC
#define _STD_SETJMP_INC
#define _JBLEN 2
typedef int jmp_buf[_JBLEN];
#endif
```

</details>

File: [files/SETJMP-A06.H.txt](files/SETJMP-A06.H.txt)

### `(CAT-NC-500)STAT-A06:H`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
/* NC - Norsk Data C -  "stat.h" standard include file  Aug-08-86 */
/* file descriptor contents returned from "stat" etc. */
/* necessary types are defined in <time.h> and <types.h> */
#ifndef _STD_STAT_INC
#define _STD_STAT_INC
struct stat
{
  dev_t          st_dev;    /* directory index the file resides on */
  short          st_spare0;
  ino_t          st_ino;    /* object index */
  unsigned short st_mode;   /* access protection bits */
  unsigned short st_s3mode; /* sintran access protection bits */
                            /* u dcawr(publ) dcawr(friend) dcawr(own) */
  short          st_nlink;  /* always 1 */
  short          st_uid;    /* user index */
  short          st_gid;    /* user index */
  dev_t          st_rdev;   /* is <> 0 if peripheral device */
  off_t          st_size;   /* number of bytes in file */
  time_t         st_atime;  /* time of last read access */
  int            st_spare1;
  time_t         st_mtime;  /* time of last write access */
  int            st_spare2;
  time_t         st_ctime;  /* time of creation */
  int            st_spare3;
  long           st_blksize; /* optimal blocksize for file io = 2048 */
  long           st_blocks;  /* number of pages allocated for the file */
  long           st_spare4[2];
};

#define  S_IFCHR  020000 /* character device    */
#define  S_IREAD  000400 /* own read access     */
#define  S_IWRITE 000200 /* own write access    */
#define  S_GREAD  000040 /* friend read access  */
#define  S_GWRITE 000020 /* friend write access */
#define  S_PREAD  000004 /* public read access  */
#define  S_PWRITE 000002 /* public write access */
#endif
```

</details>

File: [files/STAT-A06.H.txt](files/STAT-A06.H.txt)

### `(CAT-NC-500)STDIO-A06:H`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
/* NC - Norsk Data C -  "stdio.h" standard io include file  Aug-15-88 */

#ifndef _STD_STDIO_INC
#define _STD_STDIO_INC
/*** size used for IO - buffers ***/
#ifdef ND100
# define BUFSIZ 1024
#else
# define BUFSIZ 2048
#endif
/*** max # of files open at the same time ***/
#define _NFILE   32
/*** file descriptor layout and array of file descriptors ***/
#ifndef FILE
extern struct _iobuf {
 int   _cnt;
 char  *_ptr;
 char  *_base;
 short _flag;
 short _file;
 short _s3fno;
 short _s3flags;
 long  _filend;
 int   _size;
} _iob [_NFILE];
#endif

/*** nil pointer and end-of-file return value ***/
#define NULL 0
#define EOF (-1)
/*** define the standard IO files ***/
#define FILE struct _iobuf
#define stdin (&_iob[0])
#define stdout (&_iob[1])
#define stderr (&_iob[2])
#define stdtmp (&_iob[3])
/*** tests on the open file status in FILE._flag ***/
#define _IOREAD   0001 /* read only access */
#define _IOWRT    0002 /* write only access */
#define _IONBF    0004 /* unbuffered io */
#define _IOMYBUF  0010 /* big buffer allocated */
#define _IOEOF    0020 /* reached end-of-file */
#define _IOERR    0040 /* file error in last operation */
#define _IOLBF    0100 /* line-oriented device */
#define _IORW     0200 /* read/write access */
#define _IOBINY   0400 /* transparent io */
#define _IOTOWRT 01000 /* to be written flag */

/* standard macros for standard input/output */
#ifdef ND500
#define getc(fp) \
(((fp)->_flag&_IOBINY) ? \
 ((--(fp)->_cnt>=0) ? *((unsigned char*)((fp)->_ptr++)) : _filbuf(fp)) : \
 (((--(fp)->_cnt>=0)&&(*(fp)->_ptr&0x7f!='\012'))? \
   *(fp)->_ptr++&0x7f : \
   _getc((fp),++(fp)->_cnt)))

static int _ctmp;
#define putc(c,fp) \
 (_ctmp=(c)&0xff, \
  ((_ctmp!='\n') || ((fp)->_flag&_IOBINY) ? \
       ((--(fp)->_cnt>=0) ? \
           ( (((fp)->_flag&(_IOWRT|_IORW))?(fp)->_flag|=_IOTOWRT:0), \
              *((unsigned char*)((fp)->_ptr++))=_ctmp) : \
       _flsbuf(_ctmp,(fp))) : \
    _putc(_ctmp,(fp)) ))
#endif

#define fgetc(p)   getc(p)
#define fputc(x,p) putc(x,p)
#define getchar()  getc(stdin)
#define putchar(x) putc((x), stdout)

/*** standard test of the open file status ***/
#define clearerr(p)  (((p)->_flag&=~(_IOERR|_IOEOF)))
#define feof(p)      ((p)->_flag&_IOEOF)
#define ferror(p)    ((p)->_flag&_IOERR)
#define fileno(p)    (p)->_file
#define fisbinary(p) ((p)->_flag&_IOBINY)

extern FILE *fopen(),*fdopen(),*freopen();
extern long ftell();
extern void rewind(),setbuf();
extern char *fgets(),*gets();
#endif
```

</details>

File: [files/STDIO-A06.H.txt](files/STDIO-A06.H.txt)

### `(CAT-NC-500)STRING-A06:H`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
/* NC - Norsk Data C -  "string.h" standard include file  Jan-06-87 */
/* standard string functions */
#ifndef _STD_STRING_INC
#define _STD_STRING_INC
extern  char *strcpy(),  *strncpy(), *strcpyn(), *strcat(),
             *strncat(), *strcatn(), *strchr(),  *index(),
             *strrchr(), *rindex(),  *strpbrk(), *strtok();
extern  long strtol();
extern  long atol();
#endif
```

</details>

File: [files/STRING-A06.H.txt](files/STRING-A06.H.txt)

### `(CAT-NC-500)TIME-A06:H`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
/* NC - Norsk Data C -  "time.h" standard include file  Aug-08-86 */
/* time definitions - see also "timeb.h" and "types.h" */
#ifndef _STD_TIME_INC
#define _STD_TIME_INC
struct timeval {
         long tv_sec;  /* seconds since Jan. 1970 */
         long tv_usec; /* microseconds of current second */
       };

struct timezone {
        int tz_minuteswest; /* min westward of Greenwich (always 0) */
        int tz_dsttime;     /* daylight saving flag (always 0) */
       };

/* structure returned by gmtime and localtime */
struct tm {
  int tm_sec;    /* 0..59 */
  int tm_min;    /* 0..59 */
  int tm_hour;   /* 0..23 */
  int tm_mday;   /* 1..31 */
  int tm_mon;    /* 0(jan)..11(dec) */
  int tm_year;   /* year since 1900 */
  int tm_wday;   /* day of the week (0 = Sunday) */
  int tm_yday;   /* day of the year */
  int tm_isdst;  /* daylight saving time flag (always 0) */
};

extern struct tm *gmtime(), *localtime();
extern char      *asctime(), *ctime();
#ifdef ND100
extern long time();
#endif
#endif
```

</details>

File: [files/TIME-A06.H.txt](files/TIME-A06.H.txt)

### `(CAT-NC-500)TIMEB-A06:H`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
/* NC - Norsk Data C -  "timeb.h" standard include file  Aug-08-86 */
/* time definitions for time/ftime - see also "time.h" and "types.h" */
#ifndef _STD_TIMEB_INC
#define _STD_TIMEB_INC
struct timeb {
        time_t         time;     /* seconds since Jan. 1970 */
        unsigned short millitm;  /* milliseconds of current second */
        short          timezone; /* min westward of Greenwich (always 0) */
        short          dstflag;  /* daylight saving flag (always 0) */
       };
extern long time ();
extern ftime ();
#endif
```

</details>

File: [files/TIMEB-A06.H.txt](files/TIMEB-A06.H.txt)

### `(CAT-NC-500)TIMES-A06:H`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
/* NC - Norsk Data C -  "times.h" standard include file  Aug-08-86 */
/* get process times in units of HZ = 1/60 sec */
#ifndef _STD_TIMES_INC
#define _STD_TIMES_INC
struct tms {
        time_t tms_utime;  /* user's time used time */
        time_t tms_stime;  /* user's time used time */
        time_t tms_cutime; /* user's time used time */
        time_t tms_cstime; /* user's time used time */
       };
#endif
```

</details>

File: [files/TIMES-A06.H.txt](files/TIMES-A06.H.txt)

### `(CAT-NC-500)TYPES-A06:H`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
/* NC - Norsk Data C -  "types.h" standard include file  Aug-08-86 */
/* standard types for system functions */
#ifndef _STD_TYPES_INC
#define _STD_TYPES_INC
typedef unsigned char  u_char;
typedef unsigned short u_short;
typedef unsigned int   u_int;
typedef unsigned long  u_long;
typedef unsigned short ushort;

typedef struct _quad { long val[2]; } quad;
typedef long   daddr_t;
typedef char   *caddr_t;
typedef u_long ino_t;
typedef long   swblk_t;
typedef int    size_t;
typedef long   time_t;
typedef short  dev_t;
typedef int    off_t;
#endif
```

</details>

File: [files/TYPES-A06.H.txt](files/TYPES-A06.H.txt)

### `(CAT-NC-500)EXAMPLE:C`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text

#include <stdio.h>

static
f (i,j) int i,j;
{
  printf ("i = %d  -->  j = %d\n", i, j);
}

main ()
{
 int i;
 printf ("--- Test Example ---\n\n");
 i = 0;
 do
  { f (i, i*i);
   i++;
  }
 while (i < 16);
}
```

</details>

File: [files/EXAMPLE.C.txt](files/EXAMPLE.C.txt)

### `(CAT-NC-500)EXAMPLE:MODE`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
@cc --> compile and link test example
@create-file example:nrf,,,,
@nc
option d-
compile (cat-nc-500)example,,example
exit
@link-load
ab-ba-on-err off
rel-dom example
del-dom example
set-dom "example"
open-seg "example",,,
lo-tr-dis all
load example
load (cat-nc-500)nc-lib
load cat-lib
exit
@nd example
```

</details>

File: [files/EXAMPLE.MODE.txt](files/EXAMPLE.MODE.txt)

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
- **Header files: ND's own, from the floppy `cat-nc-500.img`** (1,261,568 bytes, md5
  1ab0752a407b3858537e594c3bdffeea, volume FLOPPY, the owner's vendor folder `500/FraTor/nc`). Its one
  user, CAT-NC-500, holds 18 files:

  | File | Created | Bytes | md5 |
  |---|---|---|---|
  | CTYPE-A06:H | 1989-06-05 10:59:56 | 1078 | 00c9137f0b2e0543d15d06ce75614d77 |
  | ERRNO-A06:H | 1989-06-05 11:00:01 | 1906 | 86c94c22c77f32efb7d656885983e136 |
  | FCNTL-A06:H | 1989-06-05 11:00:07 | 1128 | c46b2da3d45cddf070df2ee5bbd6630a |
  | FILE-A06:H | 1989-06-05 11:00:13 | 1111 | b9897f44de9bc0f27687a89a4cf3b450 |
  | MATH-A06:H | 1989-06-05 11:00:16 | 1974 | 0f7490fade39e50ddab010c8643c730f |
  | MEMORY-A06:H | 1989-06-05 11:00:20 | 164 | 2d042c2f59bdba7f2498463d0d2f8674 |
  | SETJMP-A06:H | 1989-06-05 11:00:29 | 334 | 28d195743298161a61c2bdbea180ada5 |
  | STAT-A06:H | 1989-06-05 11:00:35 | 1674 | 5676101cdc8908d54b148a1b17711a69 |
  | STDIO-A06:H | 1989-06-05 11:00:40 | 2560 | 2784ed557ac25169fcb56319ed828018 |
  | STRING-A06:H | 1989-06-05 11:00:45 | 391 | da25a3f0508fb017022596faed928cd6 |
  | TIME-A06:H | 1989-06-05 11:00:48 | 1051 | 7f29666a7c1c41cd89ac8fe612353c60 |
  | TIMEB-A06:H | 1989-06-05 11:00:51 | 551 | cfb10fdffb07577c930882b778a885ab |
  | TIMES-A06:H | 1989-06-05 11:00:56 | 427 | c707663fc9efe7aa65f8cfbe245a560d |
  | TYPES-A06:H | 1989-06-05 11:01:02 | 570 | 20c63c996598d44e4feba681a65b7ede |
  | EXAMPLE:C | 1989-06-05 11:01:04 | 227 | 07bc0886390790c004c7f5d0acaa355b |
  | EXAMPLE:MODE | 1989-06-05 11:01:06 | 322 | 922eaaba815bcb419ec16946f26de99d |
  | NC-LIB-A06-10274:NRF | 1989-11-22 09:06:32 | 104068 | 9b366bc10a6a4e8f4567259d3d608c8c |
  | NC-A06:DOM | 1990-11-21 13:00:31 | 333041 | fef972e52da476cc3ebfc7904056ee2e |

  The headers have even parity and LF line ends. NC looks for `#include <stdio.h>` as `STDIO:H` in
  the user given with NC's `DIRECTORY` command only, so install them as `NAME:H` (no `-A06`) and type
  `DIRECTORY <user>` first. NC predefines `ND500`, so STDIO:H's getc and putc macros are used. The
  nine hand-made `500-*:H` files of 2026-12-01 are replaced; only `500-VARARGS:H` is left (no varargs
  header on the floppy), still NOT ORIGINAL. NC-A06:DOM on the floppy is the same bytes as the one in
  use; NC-LIB-A06-10274 is a later NC-LIB (see its entry below).
- Sources must carry CR LF line ends; put them in with `ndparity COPY-IN` (even parity).

## Copy out to the shell root

```
ndtool -x -o /tmp/ndl-x -F 'SYSTEM/NC-A06:DOM' ND5000.IMG       # no -p for binary files
cp /tmp/ndl-x/NC-A06.DOM ~/ND500USERS/SYSTEM/
```
The same for CAT-CAT5-B06:DOM, NC-LIB:NRF, CAT-LIB:NRF, USLIB3:NRF. `~/ND500USERS/populate-system.sh`
copies them from the owner's vendor folder (`ND/500/FraTor/nc`, `CAT5-CAT`, `c-libs`) and fails
loudly when one is missing. The shell root's `NC-LIB.NRF` is the November 1989 library, the same bytes as
`NC-LIB-A06-10274.NRF`; `NC-LIB-A06.NRF` is the January 1989 one. `CAT-LIB.NRF` and `CAT-LIB-B06.NRF`
are the same bytes.

NC runs from the shell root's SYSTEM; the C auto job must be the user's own `LINKER-AUTO-FORT.JOB`
(see the linker page). ND's headers are in `~/ND500USERS/SYSTEM` as `NAME.H` (type `DIRECTORY
SYSTEM` in NC). To link with the January 1989 library, type `LOAD NC-LIB-A06` before `CLOSE`.

## Manuals

- [ND-60.214.01 CC-100 and CC-500 C-Compiler User Manual](../../../Reference-Manuals/ND-60.214.01%20CC-100%20and%20CC-500%20C-Compiler%20User%20Manual.md): 1.2 (headers under user C-INCLUDE), 5.2 (ND-500 sizes), 5.4 (`<file>` is `(C-INCLUDE)500-FILE` for CC-500), 7.2-7.4 (library). Describes CC-500, not NC; no NC manual was found.
- [NDInsight guide NC C compiler guide (measured behaviour of NC-A06)](../../../Developer/ND500/NC-C-COMPILER-GUIDE.md): section 8 (how NC looks for include files)

## Known faults and open questions

- ND's own headers were found on the floppy cat-nc-500.img (2026-12-02) and replace the hand-made ones. The hand-made 500-STDIO:H had the FILE layout, _NFILE, BUFSIZ and the decoded flag bits right (read from NC-LIB's code); the copies of ND-100 headers were wrong where the ND-500 differs: jmp_buf (int[10] against ND's int[2]), HUGE (the ND-100 value against MAXFLOAT 5.78960377169117e76), the ctype table name (_ctype_ against _ctype) and toupper/tolower (ND has only _toupper/_tolower), the ctype bit _X (0100 against ND's 0200; ND has _B 0100 for blank), MEMORY:H declared memcmp (ND does not), and FCNTL:H lacked O_CREAT, O_TRUNC, O_EXCL and the SINTRAN O_S3 flags and had BSD's F_GETOWN/F_SETOWN (its O_NDELAY 4 and O_APPEND 8 match ND). ERRNO 1 to 34 match; ND adds ENOMSG 35, EIDRM 36 and declares errno and OSerrno. nd-lang docs/measurements/stdio-fs-2026-12-01.md section 4.
- The floppy's EXAMPLE:MODE sets no include DIRECTORY, and NC then does not find `<stdio.h>` (measured on both lanes); the MODE file only works where a directory is set.
- No varargs header is on the floppy; 500-VARARGS:H stays made by hand (nd-lang docs/BUGS.md P11).
- NC does not put `500-` in front of an angle-bracket include name, unlike what ND-60.214.01 section 5.4 says for CC-500 (measured, nd-lang docs/measurements/nd500-c-headers-2026-12-01.md section 3).
- NC-LIB reads a CR LF from a file as one LF in getc (12 of 14 bytes of `LINE 42` CR LF `TWO` CR LF, the same on lane 2; inference from the count, GETC's code not fully decoded). nd-lang docs/measurements/stdio-fs-2026-12-01.md.
- NC writes FORTRAN's language code 1 into its NRF, so the linker runs LINKER-AUTO-FORT:JOB for C (nd-lang docs/measurements/linker-auto-job-2026-12-01.md; linker page).
- C fed to NC must be K&R 1978 style; ANSI prototypes are refused (~/ND500USERS/README.md).
- Shell root: SYSTEM/DDBTABLES-G06.VTM (72185 bytes) is one byte shorter than the ND5000.IMG and floppy copy (72186) and SYSTEM/UE-ERMSG-EN-C06.ERR matches neither the floppy nor BD.IMG; both came from the nd500x repository's GUEST folder (populate-system.sh). Found by check_toolchain_files.py 2026-12-01; not changed.

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
