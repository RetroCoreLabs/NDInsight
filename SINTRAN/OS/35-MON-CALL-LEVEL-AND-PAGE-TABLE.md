# Which level and page table a MON call runs on (K05, L07, M06)

To set a breakpoint on a monitor call, or to read its code from the right carved image, three things
are needed: the **address**, the **interrupt level** and the **page table**. Documents
[31](31-MON-CALL-HANDLER-TABLE.md) and [34](34-MON-CALL-DISPATCH-K05-L07-M06.md) give the address. This
one gives the other two. SINTRAN stores both answers itself, in two byte tables placed right after the
handler table `MCTAB`.

All numbers are octal unless marked otherwise. The addresses in the text are L07; section 3 has the other versions.

## 1. The short answer

- Most monitor calls do **not** run on level 2. Level 2 only passes them on. The handler runs on
  **level 1**, the caller's own level, in the page table named by the table `MPPTA`.
- File system calls run in page table 4 (FPIT), most others in 10 (RPIT), `MON 60` in 5 (5PIT).
- The fast input/output calls (`MON 1`, `MON 2`, ...) run on **level 4** in RPIT.
- A few calls stay on level 2 in page table 12 (MPIT): class 7 (`DIREX`) and `MON 0`, `134`, `135`.

## 2. How the kernel does it

1. The call enters on level 14. A slot in `GOTAB` sends it either to level 4 (`IOB14`, the fast calls) or
   to `CALLP` (`032201`) on level 2. See document 31.
2. `CALLP` stores the handler `MCTAB[n]` in `004204` (`CSTAR`) and the call number in `004205` (`MONNO`).
3. It reads the **class** of the call, one byte per call, from `TMCTA` (`005420`). It then jumps to
   `TYPET[2 * class + BACKG]` (`005310`). `BACKG` (`004004`) selects the first or the second routine of
   the pair. INFERRED from the symbol name and from the routines themselves: first = RT program,
   second = background program.
4. The class routine checks that the program may use the call. `ILMER` refuses it. Many routines also
   reserve something first. INFERRED from the order of the code: classes with a background routine go by level 4.
5. The call is then handed to level 1 by `SWAPP` (`032141`, on level 2), or by the same code at `032000` in RPIT (on level 4):

```
        LDT  (006220)      T = address of MPPTA
        COPY SD DX         X = call number
        LBYT               A = byte n of MPPTA = page table number
        ...
        SHA ROT SHR 5      put the number in PCR bits 14-11
        ORA  (001616)      data page table 7 (DPIT), level 1, ring 2
        STA  ,X 17         store it in the program's RT description (ACTPRI)
        TRR  PCR           load it as the level-1 PCR
```

   The handler address has already been put in the P register of level 1 (`IRW` level 1, P).

## 3. Addresses per version

| Symbol | What it is | K05 | L07 | M06 |
|---|---|---|---|---|
| `CALLP` | level-2 entry | `026175` | `032201` | `032310` |
| `TYPET` | class routines, two words per class | `005245` | `005310` | `005274` |
| `TMCTA` | class, one byte per call | `005345` | `005420` | `005404` |
| `MCTAB` | handler, one word per call | `005545` | `005620` | `005604` |
| `MPPTA` | page table, one byte per call | `006145` | `006220` | `006204` |
| `SWAPP` | starts the call on level 1 | `026141` | `032141` | `032250` |
| (no name) | the same, from level 4 in RPIT | `026000` | `032000` | `032000` |

The tables are in `044-S3IDPIT`. `CALLP` and `SWAPP` are in `026-S3IMPIT`. `MPPTA` starts exactly 400 words after
`MCTAB` in all three versions. Even call number = left byte (bits 15-8), odd = right byte.

**Differences between the versions** (all 400 slots compared):

| | Page table differs from L07 | Class differs from L07 |
|---|---|---|
| K05 | `347`, `350` (0 in K05: not in use) | `331`, `347`, `350` (0 in K05) |
| M06 | `351` is 4, `352` is 10 (0 in L07) | `351` is 12, `352` is 16 (0 in L07) |

So the table in section 6 is good for all three versions apart from these calls. The handler **addresses** differ: take them from document 34.

## 4. Which carved image to read

| Page table | Image |
|---|---|
| 4 FPIT | `006-S3FS` |
| 5 5PIT | `050-S3I5PIT` |
| 10 RPIT | `025-S3IRPIT` |
| 12 MPIT | `026-S3IMPIT` |
| any, with an address below the start of that image | the resident common code, `SINTRAN-DATA_commoncode` |

Page table 7 (DPIT) is given for `MON 45`, `46` and `47`. Their handlers are at low addresses, in the common code.

**Example of the mistake this prevents:** `MON 1` (`INBT`) has its handler at `032471`. In `025-S3IRPIT` that
is real code. `026-S3IMPIT` has unrelated words at the same address.

## 5. Proof on a running L07

Measured on 12 December 2026 with nd100x and the L07 disk, using breakpoints.

| Stop | Measured |
|---|---|
| `032025` (the `TRR PCR` in RPIT), level 4 | `MONNO` = `64`, value about to be loaded `021616` = page table 4. `MPPTA[64]` = 4 |
| `032025`, level 4 | `MONNO` = `261`, handler `047125`, value `041616` = page table 10. `MPPTA[261]` = 10 |
| `047125`, the handler of `MON 261` | **level 1**, `PCR` page table 10. The 8 words in memory are equal to `025-S3IRPIT` and different from `026-S3IMPIT` |

**A breakpoint therefore needs `PIL == 1` and the page table**, for example for a call in RPIT:
`PIL == 1 && (PCR & 074000) == 040000`. The mask value is the page table number times `4000` (octal): 4 gives `020000`,
10 gives `040000`, 12 gives `050000`.

**Not explained:** the first stop at the handler of `MON 64` (`016714`, `ERMSG`, in the common code) was on level 1
but in page table 11, not 4. The link register pointed into a common-code routine (`017145`-`017157`) that loads
PCR itself before it calls on, so a handler can change page table while it runs. Why there was no earlier stop in page
table 4 is not known. For a handler in the common code, use `PIL == 1` without the page-table part.

## 6. All calls, L07

"RT" and "background" are the two routines in `TYPET`. "Illegal" means that routine is `ILMER`. `BMCAL` and `BMFIX`
also refuse some background programs. Names are the manual names from
[Developer/MON/calls](../../Developer/MON/calls/). The `IOB14` rows do not use the class table.

| MON | Name | Handler | Class | RT routine | Background routine | Level and page table |
|---|---|---|---|---|---|---|
| 0 | ExitFromProgram | `032673` | 21 | `RTEXT` | `YBRTW` | RT: level 2, 12 MPIT, at `RTEXT`; background: level 2, 12 MPIT, at `YBRTW` |
| 1 | InByte | `032471` | 16 | `IOB14` | `IOB14` | level 4, 10 RPIT |
| 2 | OutByte | `032355` | 16 | `IOB14` | `IOB14` | level 4, 10 RPIT |
| 3 | SetEcho | `044540` | 10 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 4 | SetBreak | `044425` | 10 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 5 | ReadScratchFile | `102021` | 15 | `ILMER` | `MOFI2` | RT: illegal; background: level 1, 4 FPIT |
| 6 | WriteScratchFile | `102023` | 15 | `ILMER` | `MOFI2` | RT: illegal; background: level 1, 4 FPIT |
| 7 | ReadBlock | `026572` | 10 | `MCAL` | `BBCAL` | level 1, 4 FPIT |
| 10 | WriteBlock | `026574` | 10 | `MCAL` | `BBCAL` | level 1, 4 FPIT |
| 11 | GetBasicTime | `040747` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 12 | SetCommandBuffer | `050666` | 17 | `ILMER` | `MOCOM` | RT: illegal; background: level 1, 4 FPIT |
| 13 | ClearInBuffer | `044120` | 10 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 14 | ClearOutBuffer | `044125` | 10 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 15 | SETUP | `103417` | 15 | `ILMER` | `MOFI2` | RT: illegal; background: level 1, 4 FPIT |
| 16 | GetTerminalType | `044630` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 17 | SetTerminalType | `044626` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 20 | WCI | `103463` | 15 | `ILMER` | `MOFI2` | RT: illegal; background: level 1, 4 FPIT |
| 21 | InUpTo8Bytes | `033734` | 0 | `IOB14` | `IOB14` | level 4, 10 RPIT |
| 22 | OutUpTo8Bytes | `033557` | 0 | `IOB14` | `IOB14` | level 4, 10 RPIT |
| 23 | In8Bytes | `033736` | 0 | `IOB14` | `IOB14` | level 4, 10 RPIT |
| 24 | Out8Bytes | `033561` | 0 | `IOB14` | `IOB14` | level 4, 10 RPIT |
| 25 | SetPosition | `103602` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 26 | GetLastByte | `045112` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 27 | GetRTDescr | `037404` | 22 | `MFIX` | `MFIX` | level 1, 10 RPIT |
| 30 | GetOwnRTAddress | `072036` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 31 | IOInstruction | `045037` | 22 | `MFIX` | `MFIX` | level 1, 10 RPIT |
| 32 | OutMessage | `102453` | 20 | `ILMER` | `DF2BC` | RT: illegal; background: level 1, 10 RPIT |
| 33 | AltPageTable | `037246` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 34 | NormalPageTable | `037313` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 35 | OutNumber | `051377` | 30 | `ILMER` | `MOFIA` | RT: illegal; background: level 1, 4 FPIT |
| 36 | NoWaitSwitch | `044743` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 37 | ReadADChannel | `-` | 11 | `MFIX` | `BMFIX` | no handler (`MCTAB` slot is 0) |
| 40 | CloseSpoolingFile | `067572` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 41 | ReadObjectEntry | `104035` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 42 | OpenFromBuffer | `103037` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 43 | CloseFile | `103355` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 44 | GetUserEntry | `105010` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 45 | GetTypeRing | `002235` | 13 | `ILMER` | `BBCAL` | RT: illegal; background: level 1, 7 DPIT |
| 46 | GetBreakpointInfo | `002245` | 13 | `ILMER` | `BBCAL` | RT: illegal; background: level 1, 7 DPIT |
| 47 | SetBreakpoint | `002274` | 13 | `ILMER` | `BBCAL` | RT: illegal; background: level 1, 7 DPIT |
| 50 | OpenFile | `103034` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 51 | DMACBreakpoint | `014263` | 11 | `MFIX` | `BMFIX` | level 1, 10 RPIT |
| 52 | TerminalMode | `046535` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 53 | GetSegmentEntry | `040232` | 22 | `MFIX` | `MFIX` | level 1, 10 RPIT |
| 54 | DeleteFile | `106063` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 55 | GetSpoolingEntry | `106212` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 56 | SetUserParam | `102363` | 13 | `ILMER` | `BBCAL` | RT: illegal; background: level 1, 10 RPIT |
| 57 | GetUserParam | `102365` | 13 | `ILMER` | `BBCAL` | RT: illegal; background: level 1, 10 RPIT |
| 60 | N500M | `030416` | 2 | `M500` | `M500` | level 1, 5 5PIT |
| 61 | MemoryAllocation | `076540` | 11 | `MFIX` | `BMFIX` | level 1, 10 RPIT |
| 62 | GetBytesInFile | `103767` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 63 | In4x2Bytes | `033740` | 0 | `IOB14` | `IOB14` | level 4, 10 RPIT |
| 64 | WarningMessage | `016714` | 26 | `MOFIL` | `MOFIB` | level 1, 4 FPIT |
| 65 | ErrorMessage | `016716` | 26 | `MOFIL` | `MOFIB` | level 1, 4 FPIT |
| 66 | InBufferSpace | `044203` | 10 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 67 | OutBufferSpace | `044231` | 10 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 70 | CallCommand | `050673` | 17 | `ILMER` | `MOCOM` | RT: illegal; background: level 1, 4 FPIT |
| 71 | DisableEscape | `047020` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 72 | EnableEscape | `047022` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 73 | SetMaxBytes | `103706` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 74 | SetStartByte | `103720` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 75 | GetStartByte | `104005` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 76 | SetBlockSize | `103752` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 77 | SetStartBlock | `103735` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 100 | StartRTProgram | `036620` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 101 | DelayStart | `040470` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 102 | StartupTime | `040527` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 103 | StartupInterval | `040444` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 104 | SuspendProgram | `040645` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 105 | StopRTProgram | `036721` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 106 | StartOnInterrupt | `046373` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 107 | NoInterruptStart | `046470` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 110 | SetRTPriority | `036634` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 111 | SetClock | `041147` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 112 | AdjustClock | `041037` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 113 | GetCurrentTime | `040756` | 22 | `MFIX` | `MFIX` | level 1, 10 RPIT |
| 114 | GetTimeUsed | `041303` | 10 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 115 | FixScattered | `067130` | 11 | `MFIX` | `BMFIX` | level 1, 10 RPIT |
| 116 | UnfixSegment | `067341` | 11 | `MFIX` | `BMFIX` | level 1, 10 RPIT |
| 117 | ReadFromFile | `026405` | 10 | `MCAL` | `BBCAL` | level 1, 4 FPIT |
| 120 | WriteToFile | `026407` | 10 | `MCAL` | `BBCAL` | level 1, 4 FPIT |
| 121 | AwaitFileTransfer | `043717` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 122 | ReserveResource | `037103` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 123 | ReleaseResource | `037156` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 124 | ForceReserve | `037076` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 125 | ForceRelease | `037147` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 126 | ExactDelayStart | `040477` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 127 | ExactStartup | `040611` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 130 | ExactInterval | `040453` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 131 | DataTransfer | `034026` | 7 | `DIREX` | `DIREX` | level 2, 12 MPIT |
| 132 | JumpToSegment | `066355` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 133 | ExitFromSegment | `066410` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 134 | ExitRTProgram | `032673` | 5 | `RTEXT` | `BRTWT` | RT: level 2, 12 MPIT, at `RTEXT`; background: level 2, 12 MPIT, at `BRTWT` |
| 135 | WaitForRestart | `032650` | 6 | `RTWT` | `BBRTW` | RT: level 2, 12 MPIT, at `RTWT`; background: level 2, 12 MPIT, at `BBRTW` |
| 136 | EnableRTStart | `072045` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 137 | DisableRTStart | `072052` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 140 | ReservationInfo | `037213` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 141 | DeviceControl | `044021` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 142 | ToErrorDevice | `071776` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 143 | ExecutionInfo | `051430` | 25 | `RRSIO` | `MOFIA` | RT: refused (status 3); background: level 1, 4 FPIT |
| 144 | DeviceFunction | `026354` | 10 | `MCAL` | `BBCAL` | level 1, 4 FPIT |
| 145 | - | `-` | 14 | `MFIX` | `BBCAL` | no handler (`MCTAB` slot is 0) |
| 146 | PrivInstruction | `113027` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 147 | CAMACFunction | `113064` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 150 | CAMACGLRegister | `113134` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 151 | GetRTAddress | `041426` | 22 | `MFIX` | `MFIX` | level 1, 10 RPIT |
| 152 | GetRTName | `041745` | 22 | `MFIX` | `MFIX` | level 1, 10 RPIT |
| 153 | CAMACIOInstruction | `113154` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 154 | AssignCAMACLAM | `113166` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 155 | GraphicFunction | `-` | 14 | `MFIX` | `BBCAL` | no handler (`MCTAB` slot is 0) |
| 156 | - | `113241` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 157 | SegmentToPageTable | `067764` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 160 | FixContiguous | `076342` | 11 | `MFIX` | `BMFIX` | level 1, 10 RPIT |
| 161 | InString | `112430` | 14 | `MFIX` | `BBCAL` | level 1, 10 RPIT |
| 162 | OutString | `112671` | 14 | `MFIX` | `BBCAL` | level 1, 10 RPIT |
| 163 | AwaitRequest | `-` | 0 | `-` | `-` | illegal |
| 164 | SaveSegment | `071537` | 22 | `MFIX` | `MFIX` | level 1, 10 RPIT |
| 165 | GetInRegisters | `-` | 11 | `MFIX` | `BMFIX` | no handler (`MCTAB` slot is 0) |
| 166 | SetOutRegisters | `-` | 11 | `MFIX` | `BMFIX` | no handler (`MCTAB` slot is 0) |
| 167 | AttachSegment | `067623` | 22 | `MFIX` | `MFIX` | level 1, 10 RPIT |
| 170 | UserDef0 | `113321` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 171 | UserDef1 | `113452` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 172 | UserDef2 | `113610` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 173 | UserDef3 | `113704` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 174 | UserDef4 | `113770` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 175 | UserDef5 | `-` | 1 | `MCAL` | `BMCAL` | no handler (`MCTAB` slot is 0) |
| 176 | UserDef6 | `-` | 1 | `MCAL` | `BMCAL` | no handler (`MCTAB` slot is 0) |
| 177 | UserDef7 | `-` | 1 | `MCAL` | `BMCAL` | no handler (`MCTAB` slot is 0) |
| 200 | XMSGFunction | `007516` | 0 | `-` | `-` | level 14 (`XMSGY`), not through these tables |
| 201 | HDLCfunction | `102566` | 22 | `MFIX` | `MFIX` | level 1, 10 RPIT |
| 202 | - | `-` | 0 | `ILMER` | `ILMER` | illegal |
| 203 | - | `-` | 0 | `ILMER` | `ILMER` | illegal |
| 204 | - | `104554` | 3 | `XBPNT` | `XBPNT` | level 1, 10 RPIT |
| 205 | - | `105075` | 3 | `XBPNT` | `XBPNT` | level 1, 10 RPIT |
| 206 | TerminationHandling | `102265` | 22 | `MFIX` | `MFIX` | level 1, 10 RPIT |
| 207 | GetErrorInfo | `102413` | 22 | `MFIX` | `MFIX` | level 1, 10 RPIT |
| 210 | - | `-` | 0 | `ILMER` | `ILMER` | illegal |
| 211 | - | `-` | 0 | `ILMER` | `ILMER` | illegal |
| 212 | ReentrantSegment | `-` | 22 | `MFIX` | `MFIX` | no handler (`MCTAB` slot is 0) |
| 213 | GetDirUserIndexes | `105012` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 214 | GetUserName | `105301` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 215 | GetObjectEntry | `104037` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 216 | SetObjectEntry | `104410` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 217 | GetAllFileIndexes | `105432` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 220 | DirectOpen | `103026` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 221 | CreateFile | `105562` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 222 | GetAddressArea | `051453` | 30 | `ILMER` | `MOFIA` | RT: illegal; background: level 1, 4 FPIT |
| 223 | - | `-` | 4 | `-` | `-` | no handler (`MCTAB` slot is 0) |
| 224 | - | `-` | 4 | `-` | `-` | no handler (`MCTAB` slot is 0) |
| 225 | - | `-` | 4 | `-` | `-` | no handler (`MCTAB` slot is 0) |
| 226 | - | `-` | 4 | `-` | `-` | no handler (`MCTAB` slot is 0) |
| 227 | SetEscLocalChars | `047070` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 230 | GetEscLocalChars | `047072` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 231 | ExpandFile | `105555` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 232 | RenameFile | `106060` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 233 | SetTemporaryFile | `106052` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 234 | SetPeripheralName | `106055` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 235 | ScratchOpen | `103031` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 236 | SetPermanentOpen | `103353` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 237 | SetFileAccess | `105552` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 240 | AppendSpooling | `106307` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 241 | NewUser | `106377` | 15 | `ILMER` | `MOFI2` | RT: illegal; background: level 1, 4 FPIT |
| 242 | OldUser | `106562` | 15 | `ILMER` | `MOFI2` | RT: illegal; background: level 1, 4 FPIT |
| 243 | GetDirNameIndex | `106734` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 244 | GetDirEntry | `107111` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 245 | GetNameEntry | `107114` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 246 | ReserveDir | `107401` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 247 | ReleaseDir | `107403` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 250 | GetDefaultDir | `106732` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 251 | CopyPage | `110050` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 252 | BackupClose | `103350` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 253 | NewFileVersion | `105560` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 254 | GetErrorDevice | `102525` | 14 | `MFIX` | `BBCAL` | level 1, 10 RPIT |
| 255 | PIOCFunction | `114120` | 31 | `MPIOM` | `MPIOM` | level 1, 10 RPIT |
| 256 | FullFileName | `111015` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 257 | OpenFileInfo | `111212` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 260 | UserControl | `047120` | 10 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 261 | SystemControl | `047125` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 262 | GetSystemInfo | `063022` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 263 | GetDeviceType | `107104` | 14 | `MFIX` | `BBCAL` | level 1, 10 RPIT |
| 264 | ND500ReadFile | `026375` | 10 | `MCAL` | `BBCAL` | level 1, 4 FPIT |
| 265 | ND500WriteFile | `026401` | 10 | `MCAL` | `BBCAL` | level 1, 4 FPIT |
| 266 | ND500MagTape | `026351` | 10 | `MCAL` | `BBCAL` | level 1, 4 FPIT |
| 267 | TimeOut | `040713` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 270 | ReadDiskPage | `107447` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 271 | WriteDiskPage | `107451` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 272 | DeletePage | `110472` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 273 | GetFileName | `111013` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 274 | GetFileIndexes | `111210` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 275 | SetTerminalName | `106043` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 276 | EnableLocal | `110420` | 13 | `ILMER` | `BBCAL` | RT: illegal; background: level 1, 10 RPIT |
| 277 | DisableLocal | `110422` | 13 | `ILMER` | `BBCAL` | RT: illegal; background: level 1, 10 RPIT |
| 300 | SetEscapeHandling | `110471` | 13 | `ILMER` | `BBCAL` | RT: illegal; background: level 1, 10 RPIT |
| 301 | StopEscapeHandling | `110473` | 13 | `ILMER` | `BBCAL` | RT: illegal; background: level 1, 10 RPIT |
| 302 | OnEscLocalFunction | `110302` | 13 | `ILMER` | `BBCAL` | RT: illegal; background: level 1, 10 RPIT |
| 303 | OffEscLocalFunction | `110362` | 13 | `ILMER` | `BBCAL` | RT: illegal; background: level 1, 10 RPIT |
| 304 | SendSIBASMessage | `103675` | 24 | `MSIBA` | `MSIBA` | level 1, 10 RPIT |
| 305 | GetSIBASMessage | `104221` | 32 | `MSIB` | `MSIB` | level 1, 10 RPIT |
| 306 | GetTerminalMode | `046716` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 307 | TerminalNoWait | `044746` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 310 | In8AndFlag | `033742` | 16 | `IOB14` | `IOB14` | level 4, 10 RPIT |
| 311 | WriteDirEntry | `107106` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 312 | CheckMonCall | `032600` | 7 | `DIREX` | `DIREX` | level 2, 12 MPIT |
| 313 | InBufferState | `110543` | 10 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 314 | DefaultRemoteSystem | `111501` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 315 | LAMUFunction | `064224` | 35 | `MMLAM` | `MMLAM` | level 1, 10 RPIT |
| 316 | SetRemoteAccess | `027530` | 10 | `MCAL` | `BBCAL` | level 1, 4 FPIT |
| 317 | ExecuteCommand | `050701` | 17 | `ILMER` | `MOCOM` | RT: illegal; background: level 1, 4 FPIT |
| 320 | UELogin | `050726` | 17 | `ILMER` | `MOCOM` | RT: illegal; background: level 1, 4 FPIT |
| 321 | UEAdministrator | `065453` | 30 | `ILMER` | `MOFIA` | RT: illegal; background: level 1, 4 FPIT |
| 322 | GetSegmentNo | `041424` | 22 | `MFIX` | `MFIX` | level 1, 10 RPIT |
| 323 | SegmentOverlay | `071066` | 22 | `MFIX` | `MFIX` | level 1, 10 RPIT |
| 324 | OctobusFunction | `-` | 7 | `DIREX` | `DIREX` | level 2, 12 MPIT |
| 325 | BatchModeEcho | `051476` | 30 | `ILMER` | `MOFIA` | RT: illegal; background: level 1, 4 FPIT |
| 326 | LogInStart | `106465` | 34 | `XMLGI` | `XMLGI` | level 1, 10 RPIT |
| 327 | FileSystemFunction | `111563` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 330 | TerminalStatus | `122606` | 30 | `ILMER` | `MOFIA` | RT: illegal; background: level 1, 4 FPIT |
| 331 | DiskMirroring | `132567` | 37 | `MT4` | `MT4` | level 1, 10 RPIT |
| 332 | TerminalLineInfo | `106715` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 333 | DMAFunction | `110770` | 33 | `MUDMA` | `MUDMA` | entry on level 2, 12 MPIT, at `053276`; what it does after that was not followed |
| 334 | GetErrorMessage | `107273` | 22 | `MFIX` | `MFIX` | level 1, 10 RPIT |
| 335 | TransferData | `110066` | 22 | `MFIX` | `MFIX` | level 1, 10 RPIT |
| 336 | Terminal | `051745` | 16 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 337 | ChangeSegment | `067043` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 340 | ReadSystemRecord | `037745` | 22 | `MFIX` | `MFIX` | level 1, 10 RPIT |
| 341 | SegmentFunction | `066463` | 1 | `MCAL` | `BMCAL` | level 1, 10 RPIT |
| 342 | UELAMUFunction | `123534` | 13 | `ILMER` | `BBCAL` | RT: illegal; background: level 1, 10 RPIT |
| 343 | Configuration | `125205` | 10 | `MCAL` | `BBCAL` | level 1, 10 RPIT |
| 344 | Performance | `116417` | 36 | (no name) | (no name) | entry on level 2, 12 MPIT, at `126000`; what it does after that was not followed |
| 345 | MTAFunction | `064636` | 7 | `DIREX` | `DIREX` | level 2, 12 MPIT |
| 346 | - | `-` | 0 | `-` | `-` | illegal |
| 347 | NucleusFunction | `047072` | 16 | `MCAL` | `BBCAL` | level 1, 12 MPIT |
| 350 | ReadWriteSegment | `047205` | 20 | `ILMER` | `DF2BC` | RT: illegal; background: level 1, 10 RPIT |
| 351 | OpenFileByIndex | `-` | 0 | `-` | `-` | illegal |
| 352 | EventSystem | `-` | 0 | `-` | `-` | illegal |
| 353 | - | `-` | 0 | `-` | `-` | illegal |
| 354 | - | `-` | 0 | `-` | `-` | illegal |
| 355 | - | `-` | 0 | `-` | `-` | illegal |
| 356 | - | `-` | 0 | `-` | `-` | illegal |
| 357 | - | `-` | 0 | `-` | `-` | illegal |
| 360 | - | `-` | 0 | `-` | `-` | illegal |
| 361 | - | `-` | 0 | `-` | `-` | illegal |
| 362 | - | `-` | 0 | `-` | `-` | illegal |
| 363 | - | `-` | 0 | `-` | `-` | illegal |
| 364 | - | `-` | 0 | `-` | `-` | illegal |
| 365 | - | `-` | 0 | `-` | `-` | illegal |
| 366 | - | `-` | 0 | `-` | `-` | illegal |
| 367 | - | `-` | 0 | `-` | `-` | illegal |
| 370 | - | `-` | 0 | `-` | `-` | illegal |
| 371 | - | `-` | 0 | `-` | `-` | illegal |
| 372 | - | `-` | 0 | `-` | `-` | illegal |
| 373 | - | `047337` | 0 | `IOB14` | `IOB14` | level 4, 10 RPIT |
| 374 | - | `107434` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 375 | - | `107436` | 12 | `MOFIL` | `MOFI2` | level 1, 4 FPIT |
| 376 | - | `032340` | 0 | `IOB14` | `IOB14` | level 4, 10 RPIT |
| 377 | - | `032347` | 0 | `IOB14` | `IOB14` | level 4, 10 RPIT |

## 7. How it was read

Words are big-endian. The offset of a word in an image is its address minus the load address (L07 and M06:
`044-S3IDPIT` `004000`, `026-S3IMPIT` and `025-S3IRPIT` `032000`). The level-1 handover code is identical word for word in L07
and M06 except for the address of `MPPTA`. K05 has the same code without one extra test (call number saved when the page table is 4).
Each class routine in L07 was read to where it goes: `SWAPP`, level 4, `ILMER`, or the handler itself. The two exceptions are marked in the table (`MON 333`, `344`).

Levels and page table names: [LEVELS-AND-PAGE-TABLES.md](../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md).
