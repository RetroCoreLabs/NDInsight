<!-- Made by Installation/Software/toolchain/generate_toolchain_pages.py from toolchain.yaml. Do not edit: change the YAML and run the script. -->

# ND Linker B01: files, install and state

ND LINKER for ND-500/ND-5000 (ND-211224), ND-500, versions B01.

The ND-500 linker (LINKER-B01). It turns NRF objects into :DOM domains. On CLOSE, when entries are still undefined, it runs a per-language "auto job" file (LINKER-AUTO-<lang>:JOB) that loads the run-time library of the language of the main program. Every ND-500 compiler on these pages links through it.

Back to the [compiler and tool overview](../toolchain/README.md). Product page: [README.md](README.md).

## State

| Where | State |
|---|---|
| Shell (nd100x `--shell` / nd500x `--monitor`, ndmonlib answers the monitor calls) | **runs**. In nd500x --monitor it links C (NC-A06), FORTRAN (FORTRAN-500-K02) and PLANC-500 programs, and the programs run. A hello domain differs from the one SINTRAN III makes only in the 2-byte link lock, which the linker takes from the clock. Evidence: nd-lang docs/measurements/linker-auto-job-2026-12-01.md; nd-lang docs/measurements/nc-hello-2026-11-30.md; ~/ND500USERS/README.md "Link auto jobs (2026-12-01)". |
| Lane 2 (SINTRAN III VSX/500 L booted on nd100x) | **runs**. ND5000.IMG has it installed on user SYSTEM; C and PLANC-500 programs link and run. FORTRAN does not link there with the pack's own job file (see the C/FORTRAN rule below). Evidence: nd-lang docs/measurements/linker-auto-job-2026-12-01.md section 5. |

No real ND hardware was used for any result on this page.

## Files

`text` means every byte, with bit 7 cleared, is a printable character, CR, LF, TAB or FF. Parity `even` means every byte carries even parity in bit 7, the way SINTRAN III stores text; `plain` means bit 7 is never set. **NOT ORIGINAL** marks a file that is not as Norsk Data shipped it.

| File | Bytes | md5 | Kind | Parity | What it is for |
|---|---|---|---|---|---|
| `(SYSTEM)LINKER-B01:DOM` | 724992 | `a01e3fd3d307add8b4789e61c2c55e1a` | binary | n/a | The linker program. |
| `(SYSTEM)LINKER-B01:HELP` | 191618 | `c171183fdc2fbcda16a88a0f75493fa1` | text | plain | Text for the linker's HELP command (191 KB; not copied here). |
| `(SYSTEM)LINKER-B01:INIT` | 25 | `3d2c4df1a56f9af52286ff5aecdd457d` | text | plain | Commands the linker runs at its start. |
| `(SYSTEM)LINKER-AUTO:JOB` | 878 | `ca19455641a14e32686fffc77865d78d` | text | even | General auto job, run on CLOSE after the language job. Comment lines only. |
| `(SYSTEM)LINKER-AUTO-FORT:JOB` | 2809 | `65b838ea4b3c3321f1e5a1c397fe6c6f` | text | mixed | ND's FORTRAN auto job: trap block, then SPECIAL-LOAD of FORTRAN-LIB and EXCEPT-LIB. Also the job the linker runs for C objects (language code 1). |
| `(SYSTEM)LINKER-AUTO-C:JOB` | 1613 | `c90b68982a58fb62495699a91a76abd9` | text | mixed | ND's C auto job. Never opened for NC-A06 objects; its text is what a C user needs under the name LINKER-AUTO-FORT:JOB. |
| `(SYSTEM)LINKER-AUTO-PLNC:JOB` | 1431 | `7dbaa121c0e85c451c024327b4db7795` | text | mixed | PLANC auto job. |
| `(SYSTEM)LINKER-AUTO-ADA:JOB` | 1400 | `e4de24db5b16fb53b85efc287f06a91e` | text | mixed | Ada auto job. Loads (SYSTEM)ADA-LIB, which no floppy found holds. |
| `(SYSTEM)LINKER-AUTO-5ASM:JOB` | 1382 | `b7c26de30e41f11a3696c0214e7abd8e` | text | mixed | ND-500 assembler auto job. Not used by any program on these pages. |
| `(SYSTEM)LINKER-AUTO-BASC:JOB` | 1407 | `df9553b66134d8c7207a4763c63f16eb` | text | mixed | BASIC auto job. Not used by any program on these pages. |
| `(SYSTEM)LINKER-AUTO-COB:JOB` | 1416 | `c6976c821968a33f29d27e2b31861a1d` | text | mixed | COBOL auto job. Not used by any program on these pages. |
| `(SYSTEM)LINKER-AUTO-COR:JOB` | 1407 | `06cf373bf004194f16eccb567690691c` | text | mixed | CORAL auto job. Not used by any program on these pages. |
| `(SYSTEM)LINKER-AUTO-PASC:JOB` | 1412 | `21ae9d8830aaaf5bad6d7d6de2ae6ba4` | text | mixed | PASCAL auto job. No ND-500 PASCAL compiler was found on any image. |
| `(SYSTEM)LINKER-AUTO-SIMU:JOB` | 1412 | `ba2325fd1fb2fc781090f8a298e22112` | text | mixed | SIMULA auto job. No ND-500 SIMULA compiler was found on any image. |
| `(FLOPPY-USER)IN-LINK-XX-B01:PROG` | 192510 | `69b23268c891053eb30ff3b6c336c221` | binary | n/a | The installer (not run in this work), with its :XCOM and :INIT on the same floppy. |

### Where each file comes from and where the shell has it

- `(SYSTEM)LINKER-B01:DOM`
  - from archive: `images/1097cc3b230ef5b97582962d842e361d/ND-disk-00029.img.gz`, volume `211224B01-XX-01D`, as `FLOPPY-USER/LINKER-B01:DOM`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/LINKER-B01:DOM`
  - shell root: nd500users: `SYSTEM/LINKER-B01.DOM`
- `(SYSTEM)LINKER-B01:HELP`
  - from archive: `images/1097cc3b230ef5b97582962d842e361d/ND-disk-00029.img.gz`, volume `211224B01-XX-01D`, as `FLOPPY-USER/LINKER-B01:HELP`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/LINKER-B01:HELP`
  - shell root: nd500users: `SYSTEM/LINKER-B01.HELP`
- `(SYSTEM)LINKER-B01:INIT`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/LINKER-B01:INIT`
  - from archive: `images/1097cc3b230ef5b97582962d842e361d/ND-disk-00029.img.gz`, volume `211224B01-XX-01D`, as `FLOPPY-USER/LINKER-B01:INIT`, md5 here `e988119953db9e6a73cc1f4453b02851`, the floppy copy: the same two lines with bit 7 cleared, other bytes (parity and line ends)
  - shell root: nd500users: `SYSTEM/LINKER-B01.INIT`
- `(SYSTEM)LINKER-AUTO:JOB`
  - from archive: `images/1097cc3b230ef5b97582962d842e361d/ND-disk-00029.img.gz`, volume `211224B01-XX-01D`, as `FLOPPY-USER/LINKER-AUTO:JOB`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/LINKER-AUTO:JOB`
  - shell root: nd500users: `SYSTEM/LINKER-AUTO.JOB`
- `(SYSTEM)LINKER-AUTO-FORT:JOB`
  - from archive: `images/1097cc3b230ef5b97582962d842e361d/ND-disk-00029.img.gz`, volume `211224B01-XX-01D`, as `FLOPPY-USER/LINKER-AUTO-FORT:JOB`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/LINKER-AUTO-FORT:JOB`, md5 here `c90b68982a58fb62495699a91a76abd9`, on ND5000.IMG this name holds the C job text (a site edit)
  - shell root: nd500users: `SYSTEM/LINKER-AUTO-FORT.JOB`
  - shell root: nd500users: `SYSTEM/LINKER-AUTO-FORT.JOB.ORIG-PRE-SITE-EDIT`, kept copy of the same bytes
  - shell root: nd500users: `GUEST/LINKER-AUTO-FORT.JOB`, md5 here `c90b68982a58fb62495699a91a76abd9`, GUEST's own copy is the C job text, so GUEST links C
  - shell root: nd500users: `RONNY/LINKER-AUTO-FORT.JOB`, md5 here `c90b68982a58fb62495699a91a76abd9`, C job text
  - shell root: nd500users: `TEST/LINKER-AUTO-FORT.JOB`, md5 here `c90b68982a58fb62495699a91a76abd9`, C job text
- `(SYSTEM)LINKER-AUTO-C:JOB`
  - from archive: `images/1097cc3b230ef5b97582962d842e361d/ND-disk-00029.img.gz`, volume `211224B01-XX-01D`, as `FLOPPY-USER/LINKER-AUTO-C:JOB`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/LINKER-AUTO-C:JOB`
  - shell root: nd500users: `SYSTEM/LINKER-AUTO-C.JOB`
- `(SYSTEM)LINKER-AUTO-PLNC:JOB`
  - from archive: `images/1097cc3b230ef5b97582962d842e361d/ND-disk-00029.img.gz`, volume `211224B01-XX-01D`, as `FLOPPY-USER/LINKER-AUTO-PLNC:JOB`
  - from nd100x-pack: `ND5000.IMG`, as `SYSTEM/LINKER-AUTO-PLNC:JOB`
  - shell root: nd500users: `SYSTEM/LINKER-AUTO-PLNC.JOB`
- `(SYSTEM)LINKER-AUTO-ADA:JOB`
  - from archive: `images/1097cc3b230ef5b97582962d842e361d/ND-disk-00029.img.gz`, volume `211224B01-XX-01D`, as `FLOPPY-USER/LINKER-AUTO-ADA:JOB`
  - shell root: nd500users: `SYSTEM/LINKER-AUTO-ADA.JOB`
- `(SYSTEM)LINKER-AUTO-5ASM:JOB`
  - from archive: `images/1097cc3b230ef5b97582962d842e361d/ND-disk-00029.img.gz`, volume `211224B01-XX-01D`, as `FLOPPY-USER/LINKER-AUTO-5ASM:JOB`
  - shell root: nd500users: `SYSTEM/LINKER-AUTO-5ASM.JOB`
- `(SYSTEM)LINKER-AUTO-BASC:JOB`
  - from archive: `images/1097cc3b230ef5b97582962d842e361d/ND-disk-00029.img.gz`, volume `211224B01-XX-01D`, as `FLOPPY-USER/LINKER-AUTO-BASC:JOB`
  - shell root: nd500users: `SYSTEM/LINKER-AUTO-BASC.JOB`
- `(SYSTEM)LINKER-AUTO-COB:JOB`
  - from archive: `images/1097cc3b230ef5b97582962d842e361d/ND-disk-00029.img.gz`, volume `211224B01-XX-01D`, as `FLOPPY-USER/LINKER-AUTO-COB:JOB`
  - shell root: nd500users: `SYSTEM/LINKER-AUTO-COB.JOB`
- `(SYSTEM)LINKER-AUTO-COR:JOB`
  - from archive: `images/1097cc3b230ef5b97582962d842e361d/ND-disk-00029.img.gz`, volume `211224B01-XX-01D`, as `FLOPPY-USER/LINKER-AUTO-COR:JOB`
  - shell root: nd500users: `SYSTEM/LINKER-AUTO-COR.JOB`
- `(SYSTEM)LINKER-AUTO-PASC:JOB`
  - from archive: `images/1097cc3b230ef5b97582962d842e361d/ND-disk-00029.img.gz`, volume `211224B01-XX-01D`, as `FLOPPY-USER/LINKER-AUTO-PASC:JOB`
  - shell root: nd500users: `SYSTEM/LINKER-AUTO-PASC.JOB`
- `(SYSTEM)LINKER-AUTO-SIMU:JOB`
  - from archive: `images/1097cc3b230ef5b97582962d842e361d/ND-disk-00029.img.gz`, volume `211224B01-XX-01D`, as `FLOPPY-USER/LINKER-AUTO-SIMU:JOB`
  - shell root: nd500users: `SYSTEM/LINKER-AUTO-SIMU.JOB`
- `(FLOPPY-USER)IN-LINK-XX-B01:PROG`
  - from archive: `images/1097cc3b230ef5b97582962d842e361d/ND-disk-00029.img.gz`, volume `211224B01-XX-01D`, as `FLOPPY-USER/IN-LINK-XX-B01:PROG`
  - shell root: not installed there

## What the text files say

### `(SYSTEM)LINKER-B01:INIT`

| Line | What it does |
|---|---|
| `LIST` | list each command as it runs |
| `SET-ADVANCED-MODE` | allow the advanced linker commands |

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
LIST
SET-ADVANCED-MODE
```

</details>

File: [files/LINKER-B01.INIT.txt](files/LINKER-B01.INIT.txt)

### `(SYSTEM)LINKER-AUTO:JOB`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
% ********************************************************************
% ***        LINKER-AUTO:JOB  - Linker job file for ND LINKER.     ***
% ********************************************************************
% This file is optional, but the ND LINKER will try to invoke it during
% the CLOSE command, if an undefined trap block or entries exists, after
% invoking the proper language auto job file.
% The ND LINKER first searches for this file under the user currently executing
% the ND LINKER. If not found there, it searches for it under user SYSTEM.
% If present under user SYSTEM, the file must have public read access.
% The file should contain standardized actions on CLOSE, regardless of the
% language of the main start address (usually the language of the main program).
% For further information, see the ND Linker User Guide and Reference Manual.
```

</details>

File: [files/LINKER-AUTO.JOB.txt](files/LINKER-AUTO.JOB.txt)

### `(SYSTEM)LINKER-AUTO-FORT:JOB`

| Line | What it does |
|---|---|
| `SET-TRAP-CONDITION OWN, ENAB, #INVALOP, ...` | 15 lines that enable the FORTRAN trap conditions; their handlers are in EXCEPT-LIB |
| `REFER-ENTRY #MAINGRA, #THA, D, D` | trap handler entry |
| `SPECIAL-LOAD (SYSTEM)FORTRAN-LIB LIBRARY` | load the FORTRAN run-time library (FORTRAN-LIB-K02); the manual's sample says FORTRAN-LIB-K |
| `SPECIAL-LOAD (SYSTEM)EXCEPT-LIB LIBRARY` | load the trap handlers (EXCEPT-LIB-D02) |
| `SET-IO-BUFFERS` | set up the FORTRAN I/O buffers |

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
% ********************************************************************
% ***       LINKER-AUTO-FORT:JOB  - FORTRAN auto job file.         ***
% ********************************************************************
% The file is optional, but the ND LINKER will try to invoke it during
% the CLOSE command ( with parameter <Perform auto job..>=YES ) if
% undefined trap block/entries exists and the module containing the main 
% start address (usally the main program) is defined by FORTRAN.
% The ND LINKER first searches for the file under the user currently executing
% the ND LINKER . If not found there, it searches for the file under user SYSTEM.
% If present under user SYSTEM, the file must have public read access.
% The file should, if used, be edited to reflect the wanted environment
% with respect to runtime library user(s) and version(s).
% The trap definition part is according to FORTRAN runtime library standard
% and must, if the file is not present, be done in a seperate job prior to
% the CLOSE command.
% Advice:
% If this file is stored under user (SYSTEM) a local file with the same name
% under the user currently executing the ND LINKER may contain:
% LOAD MYLIB1                   % loading MYLIB1 on own user.
% LOAD MYLIB2                   % loading MYLIB2 on own user.
% (SYSTEM)LINKER-AUTO-FORT:JOB  % Invoke system file.
% For further info. see the ND LINKER User Guide/Reference Manual and
% the User Manual for FORTRAN.

SET-ADVANCED-MODE

%  The trap handler routines are defined in EXCEPTION-LIBRARY.
%  See the Linker manual.

MESSAGE  'FORTRAN Auto Job  -  Trap definition part.'

SET-TRAP-CONDITION OWN, ENAB, #INVALOP, INVALID-OPERATION
SET-TRAP-CONDITION OWN, ENAB, #INVALDI, DIVIDE-BY-ZERO
SET-TRAP-CONDITION OWN, ENAB, #FLTOFLW, FLOATING-OVERFLOW
SET-TRAP-CONDITION OWN, ENAB, #ILLOPER, ILLEGAL-OPERAND-VALUE
SET-TRAP-CONDITION OWN, ENAB, #ILLINDX, ILLEGAL-INDEX
SET-TRAP-CONDITION OWN, ENAB, #STKOFLW, STACK-OVERFLOW
SET-TRAP-CONDITION OWN, ENAB, #STKUFLW, STACK-UNDERFLOW
SET-TRAP-CONDITION OWN, ENAB, #PROGTRA, PROGRAMMED-TRAP
SET-TRAP-CONDITION OWN, ENAB, #DISPSWT, DISABLE-PROCESS-SWITCH-TIMEOUT
SET-TRAP-CONDITION OWN, ENAB, #DISPSWE, DISABLE-PROCESS-SWITCH-ERROR
SET-TRAP-CONDITION OWN, ENAB, #INXSCAL, INDEX-SCALING-ERROR
SET-TRAP-CONDITION OWN, ENAB, #ILINCOD, ILLEGAL-INSTRUCTION-CODE
SET-TRAP-CONDITION OWN, ENAB, #ILOPSPE, ILLEGAL-OPERAND-SPECIFIER
SET-TRAP-CONDITION OWN, ENAB, #INSEQUE, INSTRUCTION-SEQUENCE-ERROR
SET-TRAP-CONDITION OWN, ENAB, #PVIOLAT, PROTECT-VIOLATION

REFER-ENTRY             #MAINGRA, #THA, D, D

MESSAGE 'FORTRAN Auto Job  -  Link/load part.'

LIST

SPECIAL-LOAD            (SYSTEM)FORTRAN-LIB  LIBRARY
SPECIAL-LOAD            (SYSTEM)EXCEPT-LIB   LIBRARY

SET-IO-BUFFERS
```

</details>

File: [files/LINKER-AUTO-FORT.JOB.txt](files/LINKER-AUTO-FORT.JOB.txt)

### `(SYSTEM)LINKER-AUTO-C:JOB`

| Line | What it does |
|---|---|
| `LOAD (SYSTEM)NC-LIB` | the NC-A06 run-time library |
| `LOAD (SYSTEM)CAT-LIB` | the CAT-500 code generator's run-time library |
| `DEFINE-ENTRY stack-space,400000,d / heap-space,400000,d` | stack and heap sizes |
| `REFER stack-space,rts_stack_size,d,d` | gives the run time its stack size; without it the link reports No symbol RTS_STACK_SIZE |

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
% ********************************************************************
% ***           LINKER-AUTO-C:JOB  - C auto job file.              ***
% ********************************************************************
% The file is optional, but the ND LINKER will try to invoke it during
% the CLOSE command ( with parameter <Perform auto job..>=YES ) if
% undefined trap block/entries exists and the module containing the main 
% start address (usally the main program) is defined by C.
% The ND LINKER first searches for the file under the user currently executing
% the ND LINKER . If not found there, it searches for the file under user SYSTEM.
% If present under user SYSTEM, the file must have public read access.
% The file should, if used, be edited to reflect the wanted environment
% with respect to runtime library user(s) and version(s).
% Advice:
% If this file is stored under user (SYSTEM) a local file with the same name
% under the user currently executing the ND LINKER may contain:
% LOAD MYLIB1                   % loading MYLIB1 on own user.
% LOAD MYLIB2                   % loading MYLIB2 on own user.
% (SYSTEM)LINKER-AUTO-C:JOB     % Invoke system file.
% For further info. see the ND LINKER User Guide/Reference Manual and
% the User Manual for C.

MESSAGE 'C Auto Job  -  Link/load part.'

LIST

SET-ADVANCED-MODE
LOAD              (SYSTEM)NC-LIB
LOAD              (SYSTEM)CAT-LIB
DEFINE-ENTRY       stack-space,400000,d
DEFINE-ENTRY       heap-space,400000,d
REFER              stack-space,rts_stack_size,d,d
REFER              heap-space,rts_heap_size,d,d
```

</details>

File: [files/LINKER-AUTO-C.JOB.txt](files/LINKER-AUTO-C.JOB.txt)

### `(SYSTEM)LINKER-AUTO-PLNC:JOB`

| Line | What it does |
|---|---|
| `SPECIAL-LOAD (SYSTEM)PLANC-LIB LIBRARY` | the PLANC-500 run-time library |

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
% ********************************************************************
% ***       LINKER-AUTO-PLNC:JOB  - PLANC auto job file.           ***
% ********************************************************************
% The file is optional, but the ND LINKER will try to invoke it during
% the CLOSE command ( with parameter <Perform auto job..>=YES ) if
% undefined trap block/entries exists and the module containing the main 
% start address (usally the main program) is defined by PLANC.
% The ND LINKER first searches for the file under the user currently executing
% the ND LINKER . If not found there, it searches for the file under user SYSTEM.
% If present under user SYSTEM, the file must have public read access.
% The file should, if used, be edited to reflect the wanted environment
% with respect to runtime library user(s) and version(s).
% Advice:
% If this file is stored under user (SYSTEM) a local file with the same name
% under the user currently executing the ND LINKER may contain:
% LOAD MYLIB1                   % loading MYLIB1 on own user.
% LOAD MYLIB2                   % loading MYLIB2 on own user.
% (SYSTEM)LINKER-AUTO-PLNC:JOB  % Invoke system file.
% For further info. see the ND LINKER User Guide/Reference Manual and
% the User Manual for PLANC.

MESSAGE 'PLANC Auto Job  -  Link/load part.'

SET-ADVANCED-MODE

LIST

SPECIAL-LOAD            (SYSTEM)PLANC-LIB    LIBRARY
```

</details>

File: [files/LINKER-AUTO-PLNC.JOB.txt](files/LINKER-AUTO-PLNC.JOB.txt)

### `(SYSTEM)LINKER-AUTO-ADA:JOB`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
% ********************************************************************
% ***         LINKER-AUTO-ADA:JOB  - ADA auto job file.            ***
% ********************************************************************
% The file is optional, but the ND LINKER will try to invoke it during
% the CLOSE command ( with parameter <Perform auto job..>=YES ) if
% undefined trap block/entries exists and the module containing the main 
% start address (usally the main program) is defined by ADA.
% The ND LINKER first searches for the file under the user currently executing
% the ND LINKER . If not found there, it searches for the file under user SYSTEM.
% If present under user SYSTEM, the file must have public read access.
% The file should, if used, be edited to reflect the wanted environment
% with respect to runtime library user(s) and version(s).
% Advice:
% If this file is stored under user (SYSTEM) a local file with the same name
% under the user currently executing the ND LINKER may contain:
% LOAD MYLIB1                   % loading MYLIB1 on own user.
% LOAD MYLIB2                   % loading MYLIB2 on own user.
% (SYSTEM)LINKER-AUTO-ADA:JOB   % Invoke system file.
% For further info. see the ND LINKER User Guide/Reference Manual and
% the User Manual for ADA.

MESSAGE 'ADA Auto Job  -  Link/load part.'

LIST

SPECIAL-LOAD            (SYSTEM)ADA-LIB  LIBRARY
```

</details>

File: [files/LINKER-AUTO-ADA.JOB.txt](files/LINKER-AUTO-ADA.JOB.txt)

### `(SYSTEM)LINKER-AUTO-5ASM:JOB`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
% ********************************************************************
% ***  LINKER-AUTO-5ASM:JOB  - ND-500x ASSEMBLER auto job file     ***
% ********************************************************************
% The file is optional, but the ND LINKER will try to invoke it during
% the CLOSE command ( with parameter <Perform auto job..>=YES ) if
% undefined trap block/entries exists and the module containing the main
% start address (usally the main program) is defined by ASSEMBLER.
% The ND LINKER first searches for the file under the user currently executing
% the ND LINKER . If not found there, it searches for the file under user SYSTEM.
% If present under user SYSTEM, the file must have public read access.
% The file should, if used, be edited to reflect the wanted environment
% with respect to runtime library user(s) and version(s).
% Advice:
% If this file is stored under user (SYSTEM) a local file with the same name
% under the user currently executing the ND LINKER may contain:
% LOAD MYLIB1                   % loading MYLIB1 on own user.
% LOAD MYLIB2                   % loading MYLIB2 on own user.
% (SYSTEM)LINKER-AUTO-5ASM:JOB  % Invoke system file.
% For further info. see the ND LINKER User Guide/Reference Manual and
% the User Manual for the ND-500 Assembler.

MESSAGE 'ND-500x Assembler Auto Job  -  Link/load part.'
```

</details>

File: [files/LINKER-AUTO-5ASM.JOB.txt](files/LINKER-AUTO-5ASM.JOB.txt)

### `(SYSTEM)LINKER-AUTO-BASC:JOB`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
% ********************************************************************
% ***       LINKER-AUTO-BASC:JOB  - BASIC auto job file.           ***
% ********************************************************************
% The file is optional, but the ND LINKER will try to invoke it during
% the CLOSE command ( with parameter <Perform auto job..>=YES ) if
% undefined trap block/entries exists and the module containing the main
% start address (usally the main program) is defined by BASIC.
% The ND LINKER first searches for the file under the user currently executing
% the ND LINKER . If not found there, it searches for the file under user SYSTEM.
% If present under user SYSTEM, the file must have public read access.
% The file should, if used, be edited to reflect the wanted environment
% with respect to runtime library user(s) and version(s).
% Advice:
% If this file is stored under user (SYSTEM) a local file with the same name
% under the user currently executing the ND LINKER may contain:
% LOAD MYLIB1                   % loading MYLIB1 on own user.
% LOAD MYLIB2                   % loading MYLIB2 on own user.
% (SYSTEM)LINKER-AUTO-BASC:JOB  % Invoke system file.
% For further info. see the ND LINKER User Guide/Reference Manual and
% the User Manual for BASIC.

MESSAGE 'BASIC Auto Job  -  Link/load part.'

LIST

SPECIAL-LOAD            (SYSTEM)BASIC-LIB  LIBRARY
```

</details>

File: [files/LINKER-AUTO-BASC.JOB.txt](files/LINKER-AUTO-BASC.JOB.txt)

### `(SYSTEM)LINKER-AUTO-COB:JOB`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
% ********************************************************************
% ***       LINKER-AUTO-COB:JOB  - COBOL auto job file.            ***
% ********************************************************************
% The file is optional, but the ND LINKER will try to invoke it during
% the CLOSE command ( with parameter <Perform auto job..>=YES ) if
% undefined trap block/entries exists and the module containing the main 
% start address (usally the main program) is defined by COBOL.
% The ND LINKER first searches for the file under the user currently executing
% the ND LINKER . If not found there, it searches for the file under user SYSTEM.
% If present under user SYSTEM, the file must have public read access.
% The file should, if used, be edited to reflect the wanted environment
% with respect to runtime library user(s) and version(s).
% Advice:
% If this file is stored under user (SYSTEM) a local file with the same name
% under the user currently executing the ND LINKER may contain:
% LOAD MYLIB1                   % loading MYLIB1 on own user.
% LOAD MYLIB2                   % loading MYLIB2 on own user.
% (SYSTEM)LINKER-AUTO-COB:JOB   % Invoke system file.
% For further info. see the ND LINKER User Guide/Reference Manual and
% the User Manual for COBOL.

MESSAGE 'COBOL Auto Job  -  Link/load part.'

SET-ADV-MODE

LIST

SPEC-LOAD      (SYSTEM)COBOL-LIB   LIBRARY
```

</details>

File: [files/LINKER-AUTO-COB.JOB.txt](files/LINKER-AUTO-COB.JOB.txt)

### `(SYSTEM)LINKER-AUTO-COR:JOB`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
% ********************************************************************
% ***       LINKER-AUTO-COR:JOB  - CORAL auto job file.            ***
% ********************************************************************
% The file is optional, but the ND LINKER will try to invoke it during
% the CLOSE command ( with parameter <Perform auto job..>=YES ) if
% undefined trap block/entries exists and the module containing the main
% start address (usally the main program) is defined by CORAL.
% The ND LINKER first searches for the file under the user currently executing
% the ND LINKER . If not found there, it searches for the file under user SYSTEM.
% If present under user SYSTEM, the file must have public read access.
% The file should, if used, be edited to reflect the wanted environment
% with respect to runtime library user(s) and version(s).
% Advice:
% If this file is stored under user (SYSTEM) a local file with the same name
% under the user currently executing the ND LINKER may contain:
% LOAD MYLIB1                   % loading MYLIB1 on own user.
% LOAD MYLIB2                   % loading MYLIB2 on own user.
% (SYSTEM)LINKER-AUTO-COR:JOB   % Invoke system file.
% For further info. see the ND LINKER User Guide/Reference Manual and
% the User Manual for CORAL.

MESSAGE 'CORAL Auto Job  -  Link/load part.'

LIST

SPECIAL-LOAD            (SYSTEM)CORAL-LIB  LIBRARY
```

</details>

File: [files/LINKER-AUTO-COR.JOB.txt](files/LINKER-AUTO-COR.JOB.txt)

### `(SYSTEM)LINKER-AUTO-PASC:JOB`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
% ********************************************************************
% ***       LINKER-AUTO-PASC:JOB  - PASCAL auto job file.          ***
% ********************************************************************
% The file is optional, but the ND LINKER will try to invoke it during
% the CLOSE command ( with parameter <Perform auto job..>=YES ) if
% undefined trap block/entries exists and the module containing the main 
% start address (usally the main program) is defined by PASCAL.
% The ND LINKER first searches for the file under the user currently executing
% the ND LINKER . If not found there, it searches for the file under user SYSTEM.
% If present under user SYSTEM, the file must have public read access.
% The file should, if used, be edited to reflect the wanted environment
% with respect to runtime library user(s) and version(s).
% Advice:
% If this file is stored under user (SYSTEM) a local file with the same name
% under the user currently executing the ND LINKER may contain:
% LOAD MYLIB1                   % loading MYLIB1 on own user.
% LOAD MYLIB2                   % loading MYLIB2 on own user.
% (SYSTEM)LINKER-AUTO-PASC:JOB  % Invoke system file.
% For further info. see the ND LINKER User Guide/Reference Manual and
% the User Manual for PASCAL.

MESSAGE 'PASCAL Auto Job  -  Link/load part.'

LIST

SPECIAL-LOAD            (SYSTEM)PASCAL-LIB  LIBRARY
```

</details>

File: [files/LINKER-AUTO-PASC.JOB.txt](files/LINKER-AUTO-PASC.JOB.txt)

### `(SYSTEM)LINKER-AUTO-SIMU:JOB`

<details><summary>Full text (bit 7 cleared, LF line ends)</summary>

```text
% ********************************************************************
% ***       LINKER-AUTO-SIMU:JOB  - SIMULA auto job file.          ***
% ********************************************************************
% The file is optional, but the ND LINKER will try to invoke it during
% the CLOSE command ( with parameter <Perform auto job..>=YES ) if
% undefined trap block/entries exists and the module containing the main 
% start address (usally the main program) is defined by SIMULA.
% The ND LINKER first searches for the file under the user currently executing
% the ND LINKER . If not found there, it searches for the file under user SYSTEM.
% If present under user SYSTEM, the file must have public read access.
% The file should, if used, be edited to reflect the wanted environment
% with respect to runtime library user(s) and version(s).
% Advice:
% If this file is stored under user (SYSTEM) a local file with the same name
% under the user currently executing the ND LINKER may contain:
% LOAD MYLIB1                   % loading MYLIB1 on own user.
% LOAD MYLIB2                   % loading MYLIB2 on own user.
% (SYSTEM)LINKER-AUTO-SIMU:JOB  % Invoke system file.
% For further info. see the ND LINKER User Guide/Reference Manual and
% the User Manual for SIMULA.

MESSAGE 'SIMULA Auto Job  -  Link/load part.'

LIST

SPECIAL-LOAD            (SYSTEM)PASCAL-LIB  LIBRARY
```

</details>

File: [files/LINKER-AUTO-SIMU.JOB.txt](files/LINKER-AUTO-SIMU.JOB.txt)

## Install on SINTRAN III

The floppy `211224B01-XX-01D` carries an installer, `IN-LINK-XX-B01:PROG` with `:XCOM` and `:INIT`.
It has **not been run** in this work; its dialogue is not known. The version page
[ND-211224B01](ND-211224B01/README.md) describes the installer by its likeness to the
Linkage-Loader installer, and says that is analogy, not fact.

What is known to work, because it is what ND5000.IMG holds: the files below on user SYSTEM with
public read access (the manual: a SYSTEM job file "must have public read access"). `LINKER-B01`
is then started with `@ND LINKER-B01` (or by name in the nd500x shell); it asks the terminal type
first on lane 2.

**The C/FORTRAN rule (measured 2026-12-01).** The linker picks the job by the language code in the
NRF BEG group of the module with the main start address. NC-A06 (C) and FORTRAN-500-K02 both write
code 1 = FORTRAN, so for C as well the linker opens `LINKER-AUTO-FORT:JOB` and **never**
`LINKER-AUTO-C:JOB`. A user's own job file is taken before SYSTEM's. So:

- a user who links C needs its own `LINKER-AUTO-FORT:JOB` holding the **C** job text;
- a user who links FORTRAN needs the FORTRAN job text (ND's original) under that name, plus
  `(SYSTEM)FORTRAN-LIB` and `(SYSTEM)EXCEPT-LIB`;
- one user cannot link both C and FORTRAN by auto job; such a user loads the libraries with
  explicit `LOAD` / `SPECIAL-LOAD` commands.

ND5000.IMG (the only real ND-500 installation at hand) has the C text under the FORTRAN name on
SYSTEM and no FORTRAN at all: a site edit. ND's floppy has the FORTRAN text under that name.

## Copy out to the shell root

Take every file off without parity handling (no `-p`), so the bytes stay as stored. The ND job files
have bit 7 set in some bytes and not in others (parity `mixed` in the table, measured); copied as they are,
the linker reads them in the shell:

```
zcat <archive>/images/1097cc3b230ef5b97582962d842e361d/ND-disk-00029.img.gz > /tmp/ndl-x/lnk.img
ndtool -x -o /tmp/ndl-x/out /tmp/ndl-x/lnk.img          # no -p: keep the bytes as stored
cp /tmp/ndl-x/out/LINKER-B01.DOM ~/ND500USERS/SYSTEM/   # names UPPERCASE, NAME.TYPE
```

Layout in `~/ND500USERS` (2026-12-01): SYSTEM holds the FORTRAN job as `LINKER-AUTO-FORT.JOB` and the
C job as `LINKER-AUTO-C.JOB`; GUEST, RONNY and TEST each hold a copy of the C job named
`LINKER-AUTO-FORT.JOB`, so they link C. **A new user who links C needs that copy too.**

## Manuals

- [ND-860289-2-EN ND Linker User Guide and Reference Manual](../../../Reference-Manuals/ND-860289-2-EN%20ND%20Linker%20User%20Guide%20and%20Reference%20Manual.md): section 4 (auto job files, LINKER-AUTO- plus the language abbreviation of the main start address; own user first, then SYSTEM), 4.3 (sample FORTRAN job), Appendix G (link information)

## Known faults and open questions

- `LINKER-AUTO-C:JOB` can never be reached from NC-A06 output (language code 1 in its objects). Measured: nd-lang docs/measurements/linker-auto-job-2026-12-01.md.
- `~/ND500USERS/SYSTEM/LINKER-AUTO-FORT.JOB.PRE-C-WORKAROUND` is a local edit (a `%` before the two SPECIAL-LOAD lines) found on no image. It is not a real file; left in place.
- The installer `IN-LINK-XX-B01:PROG` has not been run; its dialogue is not known.
- `LINKER-AUTO-ADA:JOB` loads `(SYSTEM)ADA-LIB`, which no floppy found holds; ND-Ada links with its own LINK-LOAD-ADA instead (see ND-10745).
- The link lock (bytes 0 and 1 of a new :DOM) differs between runs; the linker takes it from the clock (inference: 11B is the only time call in a link). nd-lang docs/measurements/nc-hello-2026-11-30.md section 2.

---
Data: [toolchain.yaml](toolchain.yaml). Check: `python3 Installation/Software/toolchain/check_toolchain_files.py`.
