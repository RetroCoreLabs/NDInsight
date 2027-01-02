# The swapper over the octobus: start, messages and addresses on an ND-5000 (SINTRAN III L07)

How SINTRAN III L starts the swapper on an ND-5000, which messages go between them, how addresses are changed on the way, and what the microcode of some instructions does that the swapper needs. Useful for anyone who writes an emulator of an ND-5000 or reads a dump of the shared memory.

**Where it comes from.** NPL source with line numbers, the microcode `MICRO-5800-B30` with its labels, the listing `swapper/swapper-k01-pseg.asm` of `SWAPPER-K01`, the manuals named in the text, and runs of SINTRAN III L with an ND-5800 system disc on the RetroCore emulator. What was seen only in those runs is marked *emulator*.
In the listing, addresses and constants are octal (`r.10` = +8). The swapper is linked at `0x08000000`, so octal `1000103415` is `0x0800870D`. `0o` marks an octal number, `0x` a hexadecimal one.

Related: [ND500-D4-RUN-BLOCKER-FINDING-2026-07-19.md](ND500-D4-RUN-BLOCKER-FINDING-2026-07-19.md) (the same on the 3022 interface), [swapper/swapper-k01-deep-analysis.md](swapper/swapper-k01-deep-analysis.md), [../ND5000/ACCP-COMPLETE-REFERENCE.md](../ND5000/ACCP-COMPLETE-REFERENCE.md).

---

## 1. From the ACCP to the microcode

**Commands to the ACCP** in the order seen (*emulator*): `016B` LSYSPAR, `071B` CPURES, `034B` STOPMIC, `021B` LPARP (pointer `0x0800`), `022B` VPARP, `023B` load of the control store (version word `0x2E9A`), `025B` read back and check, `066B` STARTMIC (start at control-store address 0), `061B` ENKICK, then the report `202B` with model and version.

**In the microcode:** address 000000 (SAMSON) -> `INIT_SAMSON` 014517 -> `IDLE` 024670. `IDLE` reads the mailbox and goes on when `X5ACT` (block + `0x0A`) is 0. The microcode sets it to another value when it takes a message, so it must be cleared again for each message. Nothing starts by itself: the swapper runs only when a start message comes.

**The table of functions** starts at `MSG_00`, 015224; the entry for MICFU n is at 015224 + n. Read from `MICRO-5800-B30.DATA`:

| MICFU | Entry | Goes to | Label |
|---|---|---|---|
| 20B, 21B | 015244, 015245 | 015221 | `MSG_ILLEG` |
| 22B | 015246 | 015660 | `MSG_STARTP0`: work for process 0 and a kick to itself; does not start a program |
| **23B** | 015247 | 015671 | `MSG_START`: start |
| **24B** | 015250 | 015676 | `MSG_CONMC`: continue after a monitor call |
| **25B** | 015251 | 015671 | `MSG_CONTRP`, continue after a trap: the same address as 23B |
| 26B | 015252 | 015703 | `MSG_CONWR` |
| 27B | 015253 | 015221 | illegal (`MSG_CONBH`) |

`MSG_START` tests that the CPU is free (`srf 0o2016` = 0), loads the context block (`NEWCNTXT` 014660) and goes to `EXECUTE` 014636.

---

## 2. How SINTRAN comes to send the start message

`3START` (23B) is made in one place for the swapper, `SWMESS` (`MP-P2-N500.NPL:428`), entry 5 of the table `N5XXC` (`:393-409`):

```
SWMESS:                                        % dispatch entry 05 = 3SWMESS
   IF 5INITFLAG BIT BRESPLACE GO FAR EEIRESPL
   T:=5MBBANK; *SWFUN@3 LDATX                  % A := X.SWFUNC
   IF A=MSWSTART THEN                          % Start swapper
      ...
      3START; *MICFU@3 STATX                   % line 436
```

So a process sends `3SWMESS` with swap function `MSWSTART` (7), and the driver changes it to `3START`. The kernel only tests `MSWSTART`; the ND-500 monitor sends it.

**Before that the ND-500 system must be set up:**

- `INZ500` does it. It is called only from the MON 60B dispatcher (`5P-P2-MON60.NPL:030452`): a system that has been started but has had no MON 60B call knows nothing of its ND-500, and the cells below are all 0. `5MSINIT` (`111100`) bit 3, `5CHALIVE`, is set when it has run.
- It looks for the CPUs (`5CONOMD`, `5P-P2-MON60.NPL:027013`) and stops with `ENOCPU` if `N5CPU` is 0 (`027017`).
- `N5CPU` counts the CPUs with the bit `5ALIVE` (bit 15B) in `CPUAVAILABLE`, `NSAMSON` the CPUs of type 3 (`RP-P2-N500.NPL:132206-132274`).
- At system start `CH5CPUPRESENT` (`PH-P2-OPPSTART.NPL:3908`) looks for CPUs. An old ND-500 that answers `RSTA5` is marked `OLD500` and alive at once. For an ND-5000 the octobus is tested (`063146`-`063201`): `T:=100406; *IOXT; TRA IIC` must give 0, bit 3 must come, then master clear and continue are sent with
  `100405`, and `CPUAVAILABLE` gets the type `SAMSON`, **without** `5ALIVE`. All four CPU datafields get that type, also when there is only one CPU.
- **`5ALIVE` comes with the answer of the ACCP.** `CON5IDENT` (`MP-P2-N500.NPL:3617-3632`) sends LSYSPAR (`CMSYSPAR` 16B, word `0x0E01`, 7 bytes, OMD 3) to the station of the CPU. The answer is read by `5OMBREAD` (`:3455-3470`, OMD `5OMDNO` = 0):

  ```
  IF "LMFIELD".MOCTSTATION>=FN5DEST AND A<=LN5DEST THEN
     X.ETYPE=:D SHZ -10=:CSTS; A:=D/\377=:CMICP
     X.MOCTSTATION; CALL FAR GN5CPUDF; GO I5OMBR
     IF CSTS=MFACK OR A=MFNACK THEN
        CPUAVAILABLE BONE 5ALIVE=:CPUAVAILABLE
  ```

  It must come from a station 70B-77B (`FN5DEST`, `LN5DEST`) that is in a CPU datafield (`5STATION`; if not, `GN5CPUDF` leaves it without any error), with upper byte 0 (`MFACK`) **or** lower byte 377B (`MFNACK`).
- `N500C` (`:362`) goes to the time-out when `5ALIVE` is clear, so no message is sent to a CPU that is not alive.

Values after a complete start (*emulator*, one CPU):

| Symbol (5 characters in the lists) | Address | Value |
|---|---|---|
| `5MSINIT` (`5MSIN`) | `111100` | `0x000F` |
| `NSAMSON` (`NSAMS`) | `011250` | 4 |
| `N5CPU` | `011247` | 1 |
| `5FPMAILBOX` (`5FPMA`) | `111102` | 2129 = `0x851` |
| `5NPMAILBOX` (`5NPMA`) | `111103` | |
| `5MBBANK` (`5MBBA`) | `004654` | 33 = 41B |
| `ADRZERO` (`ADRZE` = `000060`, in `N500DF`) | `052047` | 2112 = 4100B |
| `CPUAVAILABLE` of CPU 0 (datafield `052222`) | | `0x2003`; CPU 1-3 (`052270`, `052336`, `052404`) `0x0003` |

These addresses are those of the resident part as the page tables of level 14 show it, not physical addresses. Other symbols: `MNCTA` `011773`, `NNC24` `145171`, `NNC06` `134051`, `XMSIN` `131265`, `N500D` `051767`.

---

## 3. Two forms of the message address

The ND-100 works with word addresses, the ND-5000 with byte addresses in the shared memory. `CNVWADR` and `CNVBYADR` stand between them, and whether they do anything depends on the CPU type.

`CNVWADR` takes the bank in A and the offset in D and gives a 32-bit address in AD (`5ACTSWAPPER`, `MP-P2-N500.NPL:2857-2861`; `RP-P2-N500.NPL:849-850`).

| | Address of the message given to the swapper |
|---|---|
| ND-500 with 3022 (*emulator*) | `0x00210718`: ND-100 **word** address (byte `0x420E30`) |
| ND-5000 (*emulator*) | `0x00008E30`: **byte** address counted from ADRZERO (ND-100 byte `0x428E30`, word `0x214718`) |

- The places with `CNVWADR` and `CNVBYADR` have labels `NNC01`-`NNC27` and `NNC50`-`NNC55`, listed in `MNCTAB` (`DP-P2-VARIABLES.NPL:211`, `011773`, "convert-address table").
- `BYPASS` (`RP-P2-N500.NPL:1009`, "Patch n500 code according to CPU type") changes the code at start, after `NNTAB` (`DP-P2-VARIABLES.NPL:174`): with `NSAMSON` = 0 it writes the instruction `124003` (`JMP *+3`) at every place in `MNCTAB`, which jumps over the conversion; otherwise it writes `124002` at the places in `MNTTAB`.
  The write is at `132405` (`CINSTR; *STATX`).
- The code of `CNVWADR` (`055160`) and `CNVBYADR` (`055034`) is not in the source files.

**The bank.** `5FPMAILBOX` is the first page of the mailbox, from `5GBUFF` (`5P-P2-MON60.NPL:640`; `X5GBUFF`, `RP-P2-N500.NPL:891`, line `131763`: page in the part + `ADRZERO`). `XMSINIT` (`:737`) shifts it 12B to the left in AD and keeps A: `5MBBANK` = `5FPMAILBOX` / 64 = 2129 / 64 = 33. The mailbox header is at `0x851 << 11` = `0x428800`.
`5GBUFF` takes only a memory part whose type byte is exactly `MSHARED`, `PSACC` and `DSACC` together (`131746`-`131754`); without one, no buffer is given. `ADRZERO` is a page number; it is set by `CHMEMDEF` (`5P-P2-MON60.NPL:026733`) or at system start (`PH-P2-OPPSTART.NPL:2494-2498`) and is -1 before that.

**For an emulator.** `RIOM` must use the same rule as the block copies (MICFU 30B and 31B): word address * 2 on the 3022, byte address in the shared memory on the octobus. On the octobus, ND-500 address 0 is the start of the shared memory, so the address needs no base added.

---

## 4. Tables that SINTRAN gives the swapper (*emulator*)

Three words in the loaded control store hold the places. They agree with the output of `MEMORY-CONFIGURATION`:

| Control-store word | Content | ND-500 page | Byte address |
|---|---|---|---|
| 20B (`OFFSET`) | context blocks, 256 bytes each | 124B | `0x0002A000` |
| 21B (`PSTBASE`) | physical segment table | 164B | `0x0003A000` |
| 22B | written/used page bits (WIP/PGU) | 123B | |

The context block of the swapper is at `0x0002A100`: base + (`X5CPU` + 1) * 256. P = `0x08000004`, ST1 = 2, word PS = `0x48480003`; the other registers are 0.

```
CED=0  PS=3  PSTP=0x0003A000
PROGRAM  seg  1: 0x0002 physical segment 2
         seg  2: 0xC000 indirect, other machine
         seg 31: 0xC000 indirect, other machine   (the ND-100: monitor calls)
DATA     seg  1: 0x8001 physical segment 1, write
         seg  2: 0x8004 physical segment 4, write
         seg  3: 0x8005 physical segment 5, write
         seg 13: 0xA003 physical segment 3, write, shared   (shared with the ND-100)
```

Physical segments 1 and 2 are single indexed (index pages `0xE6`, `0xE7`), 3 is direct (page `0xE8`); the rest of the table is 0. The index page of the program holds `0xE9 0xEA 0xEB 0xEC ...`.

What an emulator must do with them:

- A start message loads PS (microcode `NEW_PS_1`, 015043) and ST1, ST2, TOS, LL, HL and THA from the context block, besides P, CED and CAD.
- Translation is on from the first instruction. On the ND-5000 it is controlled by the MMS card, "not, as in the ND-500/2, by the microprogram" (ND-05.020.01 section 6.2). The swapper itself uses `DMOF` and `DMON` around accesses to physical addresses.
- The page number in a table entry is the low **30 bits**, not shifted; bits 31-30 of a physical-segment entry are the access method, and bit 31 of the last index entry is write protection (ND-05.009.4 section 4.3, figures 13 and 14).
- A capability of 0 is a protect violation (MMS code 8), not a page fault (code 13); it is found before the physical segment table is read.
- Bit 14 of a data capability permits access from **other domains** with the ALT prefix (ND-05.009.4 section 4.2.3.2). It says nothing about the domain itself.
- PIA (bit 1 of the status) does not come from word `0x40` of the context block, which the microcode loads at 015033, but from the domain information table, byte `0xC8` bit 0 (015102). Without it the privileged instruction `DCTSB` at `0x08000162` gives an illegal-instruction trap.

---

## 5. The first messages

The swapper asks for work with MON 377B (`N5SWAP`, `MP-P2-N500.NPL:1273`). `SWPDECODER` (`:913-919`) reads the swap function from `SWPFU` (word 101B of the message):

| `SWPFU` | Routine | |
|---|---|---|
| 0 | `ESWPFATAL` | fatal error |
| **1** | `LNEWSWAP` | give me a message |
| 2 | `LSWPAGE` | |
| 3 | `LPRSUSPEND` | |
| 4 | `LALLOPAGE` | |
| 5 | `LDATREADY` | |
| 6 | `LCLTSB` | |
| above `SWFMAX` = 6 | `ESWPFATAL` | **2047B** (`SWPFA`) is "fatal error in swapper" (ND-05.017.01 line 11995) |

`SWMESS` (`:438`) writes `SWACTIVE` = 0 in `SWPFU` when it starts the swapper, so an answer without a new function in that word is taken as a fatal error.

**Asking for a message** (P = `0x0800823F`, octal `1000101077`):

```
call $1777777777777000000377,$4,$1000225050,$1000440260,$1000440264,b.24 ; MON 377B
  args=[0x08012A28 -> 1, 0x080240B0, 0x080240B4, 0x0802428C]     return address 0x08008255
```

SINTRAN answers by writing `0x080240B0` := 5 (the function) and `0x080240B4` := the address of the message, and restarts the swapper with MICFU 24B. Then:

| P | What the swapper does |
|---|---|
| `0x08008279`-`0x08008285` | moves the function from `0x240B0` to `0x240B8` and clears `0x240B0` (octal `1000101171`-`1000101205`) |
| `0x08008293`-`0x080082E8` | tests that it is 0 to 34B |
| `0x080082EE` | `h riom $1000440264,$1000440274,$1000440074+`: fetches the message to `0x080240BC` |
| `0x08008305` | `h2 := r.10`: half word at byte 8 of the message, stored in `$1000224734` (`0x080129DC`) |
| from `1000101504` | compares the function with 5 and 3, otherwise `jumpg $1000460630+` (table at `0x08026198`) |
| `0x0800911A` | keeps a list of messages (below) |

The number of half words is in a table of 32-bit words at **`0x0802403C`**: 13, 10, 15, 138, 9, **70**, 8, 0, 8, 11, 20, 9, 54, 11, 13, 13, 13, 24, 24, 9, 8, 11, 8, 8, 34, 16, 34, 14, 9. Function 5 gives 70 half words = 140 bytes.

**Fields of the message** (byte offsets):

| Offset | Content |
|---|---|
| 6 | copied to the list of messages only; meaning not known |
| 8 | an index (process or domain [I]): it is multiplied by 256 and used in a table at `0x20000900` (octal `1000011244`, `1000020344`); also compared at `1000052070` |
| 136 (word 104B, `HSWPI`) | 32-bit pointer to the information of the swap (`SWPINFO`) |

`5ACTSWAPPER` (`:2851`) writes only that pointer and `SWPST`, not a message body; the swapper fetches all with `RIOM`. `LNEWSWAP` writes 0 in `HSWPI`/`SWPIN` when nothing is waiting (`:1058-1065`): a zero there can mean "no work".

**The list of messages.** The code at octal `1000110430` writes a list of entries of 32 bytes from `$1000507614`; the counter `$1000507604` starts again at 2000B. Entry: +0 word from `b.34`, +4 the half word at byte 6 of the message, +8 six bytes from byte 16 of the message (`w smove b.54,b.64`, P = `0x08009137`).

**Status of the process message** during this (`N5STA`): `SWPWAIT` = 5 "process is waiting for the swapper" (`:2862`), `SWPPING` = 6 "process is using the swapper" (`:2870`), `PSWWAIT` = 7 the swapper is free, `MPBRK` = 10B, `SUSPS` = 11B. A started message stays at 2 (`WAITING`) until the process stops.

After this the swapper asks again with function 1 and waits. The console then shows, for `start-swapper`, `> Allocating memory - 7110B pages` (*emulator*).

`3RMICV` comes again and again in the meantime: it is the watchdog (`LCLTSB`, `:1209`), which sends it with a timer. When it is not answered in time the monitor prints `ND-5000 timeout: ACCP was terminated; Microprogram has stopped`.

---

## 6. Fatal error 201B from the swapper

```
FATAL   * 21B:77B * ... * ND-500(0) Monitor Internal
ND-500(0) error:      Fatal error from Swapper
ERROR CODE:         201B
```

The call is at octal `1000003167` (P = `0x08000677`) with two arguments: `$1000225040` (2047B) and `$1000437234` (`0x23E9C`, the error code). The list of sub-codes in ND-05.017.01 appendix A ends at 107B and does not have 201B; ND-896058-2-EN (line 1670) has 207B, "Pagefault in Swapper". The code shows what it means:

```
1000107141  w2 := b.30              ; current list element
1000107143  dmof                    ; data translation off
1000107145  h2 := r2.(10)           ; half word at +8
1000107150  dmon
1000107152  h2 comp $1
1000107172  w incr b.40             ; 1 -> count it
1000107174  r := b.30
1000107176  dmof
1000107200  w1 := r.4               ; next element, address at +4
1000107214  go (loop)
1000107216  w move $201,b.54
1000107225  w test b.40
1000107227  if <<= go $4            ; none found ->
1000107263  w1 := b.54
1000107265  call SWPFATAL           ;   error 201B
```

**201B: in a list in physical memory no element has 1 in the half word at +8.** What the elements are is not known. The address of the list is in `$1000461024` (`0x08026214`). It is not in the file but is made once, from the pointer `SWPINFO` of the first message, by the routine at octal `1000103415`:

```
1000103423  w move b.24,$1000461014   ; 0x2620C := the pointer
1000103432  r := $1000461014
1000103440  dmof
1000103476  w1 laddr r.44             ; pointer + 44B -> 0x26214
1000103511  w1 =: $1000461024
1000103527  w1 laddr r.50             ; pointer + 50B -> 0x26218
```

It is called at octal `1000077777` with the pointer taken from byte 136 of the message (`1000077767`-`1000077775`: `r := b.24 ; w1 := r.210 ; r := b.10 ; w1 =: r.24`). When the message has not been fetched completely, the pointer is 0, the list starts at address `0x24`, and the swapper stops with 201B. A correct start gave pointer `0x8800` and list `0x8824` (*emulator*).

So 201B at the first start points at the `RIOM`: the address rule of section 3, the route to the shared memory, or the number of half words (section 7).

---

## 7. What the instructions and the microcode must do

Points in the microcode of the ND-5000 (B30) and in the instruction set that the swapper uses at its start.

**`RIOM`.** Format `H RIOM <ND-100 addr/r/W>,<buffer/w/H>,<no of halfwords>` (ND-05.009.4 section 16.23). The third operand is a 32-bit **word**: the index in `$1000440074+` is scaled by 4. With the scale of a half word, index 5 reads across two entries.

**Post-indexed operands.** The scale comes from the type of the **operand**, which is not always the type of the instruction.

| Specifier | Mode | Address |
|---|---|---|
| `0xE0`-`0xE3` (340B+y) | absolute post-indexed, 4-byte address | a + p * (Rn) |
| `0xE4`-`0xE7` (344B+y) | local indirect post-indexed, 1-byte displacement | ((B) + d) + p * (Rn) |
| `0xE8`-`0xEB` (350B+y) | same, 2 bytes | |
| `0xEC`-`0xEF` (354B+y) | same, 4 bytes | |

p is the size of the element, 8 for a double. The index is added after the indirect step. Example: `376 046 345 050` = `by3 laddr @b.50+` (octal `1000003504`).

**String instructions.** The operand gives the address of the descriptor itself (ND-05.009.4 section 8.15: "`<operand>` is the address of a descriptor, and it can be any operand specifier except ALT, constant or register"). In `D SMOVE IND(B.DATABLOCK), B.COPY` the second descriptor is at B + COPY. Taking the value of the operand as the address is one step too many.

**Opcodes:** SMOVE `0xFD66`-`0xFD6B` (W = `0xFD69`; microcode `SMOVEBI` 001235, `SMOVEBY` 001237, `SMOVEHW` 001241, `SMOVEW` 001243, `SMOVED` 001245), ADD3 `0xFC67`-`0xFC6B` and SUB3 `0xFC6C`-`0xFC70` for BY, H, W, F, D (microcode `ADD3` 000277, `ADD3F` 002177, `ADD3D` 002221, `SUB3` 000302, `SUB3F` 002241, `SUB3D` 002265).

**`MULAD`** (microcode `MULADBY` 002617, `MULADH` 002623, `MULADW` 002627):

```
002627 MULADW  AAP2,IMUL ...          ; start the integer multiply
002630          ... ST,SAVM ...       ; save status of the multiply
002631          ALU,A+B ... ST,ACCA   ; add, accumulate the status
```

`ST,ACCA` is always the second status of an instruction with two steps (also in `PSUM`, 002640-002653). Overflow from either step stays set; Z, S and C come from the add. So C is the carry of the addition.

**`D,IDU,CSIT`** is the "conditional single instruction trap" bit (ND-05.020.01 section 7.3.3, table 15). It can only be written, and it arms the trap SIT (status bit 17). It changes no data.

**`ORD,OP1`** writes to the **first** operand of the instruction, not to the one before. In `PUTBF` (`PUTBFW` 000525, 000526) the operands advance twice, and the result still goes to operand 1.

**`G,DIR1`, `G,DIR2`, `G,DIR4`** fetch a direct operand of 1, 2 or 4 bytes. In LOOP (`LOOPIB` 000570-000573, `LOOPIH` 000574-000577) the code gives the length of the displacement, which does not follow from the data type: `W LOOPI:B` has word operands and a byte displacement. The half-word forms are `0xFD1E`, `0xFD1F`, `0x00E1`, `0xFD21` and `0xFD22`.

**`AB,EA1DIR`** is "Use EA1" by the direct way to the address converter (ND-05.022.1 lines 1406 and 1440). The address is not scaled.

**`ABR` = 0** means "no alternative branch". Together with `G,OOPS,T/F` the normal way is then the jump and the other way is to go on: in `LOOPIB` 000573 (`COND,SAVC1`, `G,OOPS,F`) the loop jumps while index <= limit. The jump goes to the **start of the instruction** plus the displacement.
The same is in `LOOPIH`, `FLOOPIB`, `LOOPDH` 000615, `FLOOPDB` 000621, `IFSTH` 003654, `IFNSTB` 003661, `IFNSTH` 003666, `LOOP_IOV_B/H` 003673 and 003700, `LOOPB_1` 003705 and 027416-027424.

**Test condition 38 (46B)** has no name in the list of the microcode manual (ND-05.022.1 appendix A goes from 37 `COND,MFS` to 40 `COND,MFO`). It is used in the block moves (`BMOVEBY_F`, `BMOVEHW_F`, `BMOVEWF_F`, `BMOVEDF_F`), `SFILL_H0`, `SCOTRBY_F02`, `SEND_1`, `MHOLE_2` and `MSG_CONMC_0` (015720). It must be **true** when nothing stops
the machine. ND-05.012.01 has three more names, `COND,MFUFO`, `COND,IDRY` and `COND,TRAP`; which of them it is, if any, is not known.

**Traps.** The context block has both a "Trapping P register" and a "Restart P register" (ND-05.017.01 appendix A.1, registers 0 and 1). An emulator that moves P on before the instruction is done must report the address of the instruction that trapped.

**Listing.** After a `loopi` the listing `swapper-k01-pseg.asm` is out of step: [swapper/DISASSEMBLY-DEFECT-LOOPI-LENGTH-2026-07-28.md](swapper/DISASSEMBLY-DEFECT-LOOPI-LENGTH-2026-07-28.md).

---

## 8. Two notes on SINTRAN commands

- `@enter-dir,,f-d-1,0` enters a floppy without its directory name; the name comes from the floppy. Leaving the question `DIRECTORY NAME:` empty is not the same: it enters nothing and gives no message. The error comes later, as `NO SUCH FILE NAME`.
- `LIST-DIRECTORIES-ENTERED` has two parameters, directory name and output file (ND-60.050.06 section 6.2.3). Without them it takes the next command line as an answer: use `list-directories-entered,,terminal`.

---

## 9. Not known

- What the list behind error 201B holds.
- The name of test condition 38.
- The meaning of byte 6 of the swapper message, and proof for byte 8.
- The code of `CNVWADR` and `CNVBYADR`.
