# What is known and not known: ND-500, ND-5000, swapper and octobus (SINTRAN III L07)

A list of questions about how SINTRAN III drives the ND-500 and the ND-5000. Part 1 gives the questions that have an answer, with the page that holds it. Part 2 gives the ones
that are still open. Parts 3 to 6 hold facts that are not written in full elsewhere: the timeout, the address of the mailbox on an ND-5000, the check after the control-store load, and what the NDIX kernel source confirms.

The codes (`Q-MMU-01`) are kept because other pages use them. Evidence: `[V]` read in code or seen on an emulator, as said; `[I]` inferred. All NPL line numbers are of another revision than the L07 code. "B30" is the microcode of the ND-5800. The last column of part 2 says
where the answer can be found, if it is known: in the SINTRAN code, in microcode, in a manual, or only on a machine.

---

## 1. Questions with an answer

| Code | Question | Answer |
|---|---|---|
| Q-SWP-01 | What brings the swapper into memory? | A normal disc transfer: `LDSWA` (`143551`) -> `PLSWA` (`144212`) -> `144002` (MON 50B, `GFMAD`, `GFDEV`, `GFSEC`) -> loop `143647` -> `144117` -> MON 131B (ABSTR), into pages from MON 61B (FIXC5). Between `143600` and `144400` there are only `BFILL`, MON 50B, MON 131B, two `MOVEW` of 2 words and MON 43B |
| | Is the swapper microcode? | No, ordinary ND-500 code, `SWAPPER-K01.PSEG` (38161 bytes) |
| | Does `LDSWA` choose by CPU type? | No. [ND500-D4-RUN-BLOCKER-FINDING-2026-07-19.md](ND500-D4-RUN-BLOCKER-FINDING-2026-07-19.md) section 2 |
| | What is the `-1` read at `033620`? | `IL12Q` = `007265B`, the queue of the disc driver, in `017-S3SMPIT`; `-1` is normal. The instruction is `LDX I 114` (indirect, relative to P), not `LDX ,B 114` |
| Q-MMU-01 | Who builds the capability tables (PCB) and the physical segment table (PST)? | Not the microcode, and not the start of the swapper: the swapper assumes they are there ([CARVE-SWAPPER-ENTRY-STARTUP-2026-07-20.md](CARVE-SWAPPER-ENTRY-STARTUP-2026-07-20.md)). Later the swapper keeps the entries of the PST ([CARVE-ANSWER-PST-WRITER-VS-PSPHS-2026-08-11.md](CARVE-ANSWER-PST-WRITER-VS-PSPHS-2026-08-11.md)). Who makes the first ones is open |
| Q-MMU-02 | Where does `PSTP` come from? | From a constant in the control store, loaded once when the CPU starts. [MICROCODE-ANSWER-PSTP-AND-SEGMENT-2026-07-20.md](MICROCODE-ANSWER-PSTP-AND-SEGMENT-2026-07-20.md) |
| Q-MMU-03 | Is address translation on when the swapper starts? | Yes, always; the swapper only turns data translation off and on around single accesses. [MICROCODE-ANSWER-MMU-WALK-AND-ENABLE-2026-07-20.md](MICROCODE-ANSWER-MMU-WALK-AND-ENABLE-2026-07-20.md) |
| Q-MMU-04, 05 | Does the microcode walk the tables? | No, the two memory-management units do it in hardware (ND-5800). So the microcode does not show the layout of the entries |
| Q-MMU-08 | The bits of a segment capability? | Program: 15 = other domain, 14 = other machine. Data: 15 = write, 14 = open to other domains (ALT), 13 = shared. The physical segment number is the lower 13 bits (ND-05.009.4, lines 1394-1409) |
| Q-SWP-08 | When can a message of the swapper be empty? | When nothing is waiting: `LNEWSWAP` then writes 0 in `HSWPI`/`SWPIN` (`MP-P2-N500.NPL:1058-1065`) |
| Q-SWP-14, 16 | What do the values 1 to 6 in the first argument of MON 377B choose? | `LNEWSWAP`, `LSWPAGE`, `LPRSUSPEND`, `LALLOPAGE`, `LDATREADY`, `LCLTSB`. [OCTOBUS-SWAPPER-HANDOFF-2026-07-25.md](OCTOBUS-SWAPPER-HANDOFF-2026-07-25.md) section 5 |
| Q-MMU-12 | May operand 2 of `RIOM` be a register? | No, neither a register nor a constant: section 1.1 |
| Q-SWP-03, 06, 07 | How is the segment number set at a start? | On the ND-5000 function 23B loads a context block from memory (`NEWCNTXT`) with P, PS, DOM and the other registers, not a register image. For a classic ND-500 see part 2 |
| Q-MBX-09 | Does B30 accept function 21B? | No. 15B, 16B, 17B, 20B and 21B go to `MSG_ILLEG`. SINTRAN sends 21B, then 23B, to a classic ND-500 |
| Q-MBX-01 | What do `3MONO` (34B) and `33MON` (46B) do? | On B30: 34B reads a block of instruction memory (`MSG_IMEMRD`), 46B writes back and clears the data cache (`MSG_DUDC`). On a classic ND-500 not known |
| Q-MBX-02 | Are there result fields at message offsets 40B-47B? | No, they belong to the info block of MON 60B. [CARVE-ANSWER-RESULT-BLOCKS-2026-08-10.md](CARVE-ANSWER-RESULT-BLOCKS-2026-08-10.md) |
| Q-MBX-06 | Values of `3RMED`, `3WMEP`? | `3RMED`=10B, `3WMED`=11B, `3RMEP`=34B, `3WMEP`=35B (L07 symbols) |
| Q-MBX-10 | Where is the answer of `3RMICV`? | Version in message word 7, CPU parameter in word 10B |
| Q-MBX-13, Q-OTH-04 | Where does the classic control store have its version? | Function 1 answers with a constant, `LARG 24563B` = 10611, in `CONT-STORE-10611` |
| Q-TRP-01, 03 | Layout of the trap record? | [CARVE-ANSWER-TRAP-RECORD-OFFSETS-AND-MMS-BITS-2026-08-11.md](CARVE-ANSWER-TRAP-RECORD-OFFSETS-AND-MMS-BITS-2026-08-11.md) for B30 (the address starts at word 17B, `013536` and `013602`), [CARVE-ANSWER-CLASSIC-TRAPWRITER-S2-CONTROL-2026-08-11.md](CARVE-ANSWER-CLASSIC-TRAPWRITER-S2-CONTROL-2026-08-11.md) for the classic ND-500. The segment is the top 5 bits of the address |
| Q-DOM-01, 09 | Commands and subfunctions of the placing? | [ND500-STATUS-AND-INDEX.md](ND500-STATUS-AND-INDEX.md) section 5.1 and [nd-500-mon/COMMAND-DISPATCH-TABLE-CARVED-2026-08-02.md](nd-500-mon/COMMAND-DISPATCH-TABLE-CARVED-2026-08-02.md) |
| Q-DOM-08 | Where is the code of `N500M`? | `030416B` in `050-S3I5PIT` |
| Q-DOM-14 | Where is the table of the ND-500 monitor calls? | `030-S3SM5`, word `040041B + N` |
| Q-SWP-13 | Which tables do `RUN` and `LIST-ACTIVE-SEGMENTS` read? | Tables on the ND-100 (`S500S` and a segment table in `030-S3SM5`) |
| Q-CSL-08 | What prints "Wrong microprogram"? | SINTRAN status `EWRON` (`002203B`). [CARVE-ANSWER-OCTOBUS-WRONG-MICROPROGRAM-2026-07-19.md](../ND5000/CARVE-ANSWER-OCTOBUS-WRONG-MICROPROGRAM-2026-07-19.md) |
| Q-CSL-12 | The firmware of the ACCP? | Read from the PROM and described in [ACCP-COMPLETE-REFERENCE.md](../ND5000/ACCP-COMPLETE-REFERENCE.md) |
| Q-OCT-18 | The ACCP questions 1, 2 and 3 of the microcode? | 1 = three words of system parameters (`SYS_READ` 017111), 2 = ASTS and BADAP (`ASTS_BADAP` 017121), 3 = the CPU model (`CPU_READ` 017130); same page |
| Q-OCT-19 | How do STARTMIC, CONTMIC and RESTMIC start? | STARTMIC takes the control-store address as a parameter; same page |
| Q-OTH-10 | What does the ACCP do with words 2 and 3 of LSYSPAR? | It stores them (`0x001143A2`, `0x001143A4`) and gives them back on command `0x0D` and to the microcode. SINTRAN always sends 0, 0 |
| Q-OCT-16, 17, 22, 23 | What is `START_MESS`, and how does an ND-5000 find the mailbox? | Part 4 |
| Q-OCT-24 | How does SINTRAN clear `X5ACT`? | With one `STZTX`, a 16-bit write `0xFFFF` -> 0: `ACT51: T:=5MBBANK; X:=MAILINK; *AAX X5ACT; STZTX` (`MP-P2-N500.NPL:3027`, `145500`); the start value -1 is set by `XMSINIT` (`RP-P2-N500.NPL:755`) |
| Q-DEV-01, 02 | Who fills `DOMDF`, `DRPRT` and `DLPRT`? | `QUINI` and the pool routines in the file system: [DOMDF-INITIALIZER-CARVE.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/domino-nucleus-io/DOMDF-INITIALIZER-CARVE.md) |

### 1.1 Operand 2 of `RIOM`

The microcode fetches it with a "load address" request (`RIOM_1`, control store `012261` = `LADDR EA2SAVE ADACT`). ND-05.009.4 section 15.4 says of that request: "The address of the operand is loaded into the specified register. Registers and constants have no address in memory and
are illegal as operands." The trap is **Illegal Operand Specifier** (trap 34B), which is for instructions that "do not allow register or constant operands" (line 2215), not the value-range trap 16B (line 2132). The manual's own trap list for 15.4 leaves it out.

The microcode puts no mask on the ND-100 address, and no manual gives its width (Q-MMU-11). Emulators use 24 bits.

On a **classic ND-500** `RIOM` goes through the 5015 and the 3022 (Q-OTH-05): the microcode gives TAG-OUT codes 6 and 7 ("read/write DATA register and ND-100 memory") with the 24-bit MAR of the 3022, inside its DMA limit registers. The 5015 registers are unit codes on the internal bus of the CPU (ND-30.013.02 section 3.13). There is no instruction for the other direction.
See [NDIX-KERNEL-INTERFACE-EVIDENCE-2026-07-20.md](NDIX-KERNEL-INTERFACE-EVIDENCE-2026-07-20.md) section 6. The microwords for it have not been read.

---

## 2. Open questions

### Mailbox and messages

| Code | Not known | Where |
|---|---|---|
| Q-MBX-03 | whether the stop reason `TPSTRA=65` is ever used | microcode |
| Q-MBX-05 | names and meaning of about 24 swapper functions `MSW*`, of sub-code `66B`, and of handler 23 | SINTRAN code, swapper |
| Q-MBX-07 | how the swapper writes back to a physical segment: it has `RPHS` but no `WPHS` | swapper |
| Q-MBX-08 | whether `MCHANDEL`, `MCHANDLE` and `5MONICO` are one routine | SINTRAN code |
| Q-MBX-11 | what functions `05B` (`3SWMESS`) and `27B` (`3FITRNSF`) do on a classic ND-500. On B30 they are illegal `[V]` | `CONT-STORE-10611` |
| Q-MBX-12 | how a classic ND-500 tells that the CPU is not available | microcode, manual |
| Q-MBX-14 | where the other answer offsets in section 7.6 of [MP-P2-N500.md](MP-P2-N500.md) come from; they do not fit the symbols | SINTRAN code |
| Q-MBX-15 | where the "last messages" of `ND-500-MON` are kept (size, head, tail); not in the shared memory | `LIST-TABLE` in the monitor |
| Q-MBX-16 | what SINTRAN waits for before the first `13B`, when it reads `$0` again and again. It goes on in any case | machine |

### Activation and interrupt

| Code | Not known | Where |
|---|---|---|
| Q-ACT-01 | whether the second level-12 pulse of `TERM5` latches one more interrupt | SINTRAN code, microcode |
| Q-ACT-02 | what the offsets `0x108`, `0x1010` and `0x8800` in the shared memory are: header, per-CPU block, `X5FIF` or `MESSBUFF`. `0x8800` is the value of `START_MESS` in one run (part 4) | machine |
| Q-ACT-03 | whether the watchdog `3RMICV` is sent to an ND-5000 before the control store is loaded | SINTRAN code |
| Q-ACT-04 | whether the CPU number counts from 0 or 1 in every place. The patched value for one CPU is 1 | microcode |
| Q-ACT-05 | the absolute address of `ADRZERO` (`ADRZE=000060`, with `N500D=051767B`) | SINTRAN code |
| Q-ACT-06 | which kick words the microcode sends (`SENKICK` makes `100102 \| cpu`) | microcode |
| Q-ACT-07 | how B is set for the octobus datafield at an interrupt | SINTRAN code |
| Q-ACT-08 | whether ident N is at `ITB13+N-1`, and why slot 37B then holds ident 40B | machine |

### Control store and ACCP

| Code | Not known | Where |
|---|---|---|
| Q-CSL-01 | which of LOCSD (024B) and LOCSM (023B) SINTRAN L uses in each case | machine |
| Q-CSL-02, 03 | what SINTRAN compares in the answer to VPARP when the pointer is `0x800` (not accepted in one run) and when it is `0x18000` (accepted) | machine |
| Q-CSL-05, 06, 07 | how J04 tells a positive from a negative acknowledge on OMD 4, if `5OMBREAD` uses the self-test answer, and where in J04 the self-test poll and its texts are | SINTRAN code |
| Q-CSL-09, 10 | when the microcode reports `202B` and when `203B`; which model numbers above 8 exist (`CPUPAR=001741B` for model 8) | microcode |
| Q-CSL-13 | whether the ACCP ignores every multibyte message except OMD 3 in test mode, as ND-05.020.01 section 5.3.48 says; OMD 0 was seen to answer | firmware, machine |
| Q-CSL-14, 15 | the byte offsets of regions 23-26 in the ACCP parameter block, how `X5OCT=0x018000` fits, where the table `control_block[21]` is, and who writes slots 23-26 | SINTRAN code |
| Q-CSL-16, Q-OTH-06 | the code of `CNVBYADR` (`055034B`) and `CNVWADR` (`055160`); what they give is known ([OCTOBUS-SWAPPER-HANDOFF-2026-07-25.md](OCTOBUS-SWAPPER-HANDOFF-2026-07-25.md) section 3) | microcode, SINTRAN code |
| Q-OCT-20 | the last bytes `0x0B 0xD3` of the CPU-model report | firmware |
| Q-OCT-21 | whether regions 23 and 25 have separate addresses | machine |

### Swapper

| Code | Not known | Where |
|---|---|---|
| Q-SWP-02 | the descriptor at `0x6F000` (`02 C0` at +3) | SINTRAN code |
| Q-SWP-03 | how the segment number reaches a **classic** ND-500: the `21B` block has P = `0x04` without segment bits | `CONT-STORE-10611` |
| Q-SWP-04, 05, 12 | the order of the half words in the `21B` block on a classic ND-500, whether register N is `LREGBL` N+1, and the exact length `55MESSIZE` | `CONT-STORE-10611` |
| Q-SWP-09 | whether the message buffer of the swapper is private ND-100 memory or shared | `SWMSG` in `MSINIT` |
| Q-SWP-10, 17 | the error codes of the swapper. SINTRAN printed `ERROR CODE: 200B`; 200B is "hardware fault" for the ACCP, which may be another list. Known: `2047B` = fatal error, and sub-code 201B ([OCTOBUS-SWAPPER-HANDOFF-2026-07-25.md](OCTOBUS-SWAPPER-HANDOFF-2026-07-25.md) section 6) | swapper |
| Q-SWP-15 | what the local MON 377B wrappers check | swapper |
| Q-MMU-06 | which segments the swapper must have; what its segment 13 (`0x68000044`) is | swapper |
| Q-MMU-07 | who reads the two page tables at `0x6E000` and `0x6E800` | SINTRAN code |

### Memory management and traps

| Code | Not known | Where |
|---|---|---|
| Q-MMU-01 | who makes the first entries of the PCB and the PST, and who patches control-store word 21B | SINTRAN code |
| Q-MMU-09 | whether the indirect bit of segment 31 is in the PCB in memory or fixed at 37B | hardware |
| Q-MMU-10 | the sense of bit 6 of the port control register; the manual says both | manual |
| Q-MMU-13 | the device number of the interface: sources give 1560B, 100B-120B, 500B and 600B; 660B was seen | SINTRAN code |
| Q-TRP-02 | all trap codes and stop reasons (`TRAPDECODER`, `SPCTRAP`) | SINTRAN code |

### Placing and running a domain

| Code | Not known | Where |
|---|---|---|
| Q-DOM-02 | how the loader copies between users (`IN-NLL-XX-H02:PROG` to DOMAIN-USER) | SINTRAN code |
| Q-DOM-03 | the whole sequence for RUN, EXIT, escape and CONTINUE on both interfaces | SINTRAN code |
| Q-DOM-04 | whether stop and continue on the octobus are STOPMIC 034B, CONTMIC 035B and RESTMIC 036B | machine |
| Q-DOM-05 | address and format of the table of standard domains | SINTRAN code |
| Q-DOM-06, 07 | the branch that prints message 14 (near `030624`), and the fields of the segment table | monitor program |
| Q-DOM-10 | the constant `004017B` at `146305` | monitor program |
| Q-DOM-11 | subfunctions `036B`, `042B`, `046B`, `107B`, `144B`, `150B-156B`, `160B-177B`, used in J04 but not in the manual's table. `046B` is IDEFSWAP (define swap file) | SINTRAN code |
| Q-DOM-12, 13 | why 22 MON 60B thunks have no caller; whether `ERRFL` (022B) gives codes or addresses | monitor program |
| Q-OTH-11, 12 | whether `132170` in J04 is patched when it runs, what `B-175` is, and which page table each ND-100 addressing mode uses there | monitor program, ND-06.014 |

### Octobus

| Code | Not known | Where |
|---|---|---|
| Q-OCT-01 | the six broadcast types | manual (not found) |
| Q-OCT-02 | the emergency code of the ACCP: `0xF1` (361B, ND-05.017.01 appendix A) or `0xA1` (241B, ND-14001 figure 35 and NPL) | firmware |
| Q-OCT-03, 04 | the station registers of the test protocol: functions 0, 2, 6 (read) and 3, 5, 7 (write); real values in "Get Domino Information" | machine |
| Q-OCT-05 | what uses octobus interrupt levels 10 and 11, which `OCSTART` sets up | SINTRAN code |
| Q-OCT-06 | whether a multibyte message may be broadcast (ND-05.020.01 figure 64) | manual |
| Q-OCT-07 | receive status bits above bit 3 | manual |
| Q-OCT-08 | the power-up message: all zero or `376B` (ND-14001 figures 34 and 35 differ) | manual |
| Q-OCT-09 | the priority counter: 4 bits (ND-05.020.01) or 5 (ND-14001) | manual |
| Q-OCT-10 | the card numbers of the octobus card: `3109/3096` and `324118` are in none of the ND-500 manuals here | manual |
| Q-OCT-11 | the depth of the receive buffer in a DIOC (the 16 x 16 figure is for the CPU side) | machine |
| Q-OCT-12 | whether `SOCTO` clears the last byte of a message of odd length (it copies `(len+1)/2` words) | SINTRAN code |
| Q-OCT-13 | which OMD numbers SINTRAN gives out (`CONOMD`, `040062`), apart from 0, 3, 4 and `5OMDNO` | SINTRAN code |
| Q-OCT-14 | why the acknowledge code at `147207`-`147220` reads word 3 of `LMFIELD`, the byte count, and uses it as the station number when it is 2 to 6 | SINTRAN code |
| Q-OCT-15 | what happens when a station sends a second error record before `5OMBREAD` has read the first | SINTRAN code |

### Controllers on the octobus (DIOC, DOMINO, SCSI)

| Code | Not known | Where |
|---|---|---|
| Q-DEV-02 | the words `DSVER` and `DOMDF+21`, and how `DDS-DEVICES:CNFG` joins a station, SCSI unit and LUN | SINTRAN code |
| Q-DEV-03 | where `DMSID` and `HOMEPORT` come from, and whether an answer with reference 0 goes to `HOMEPORT` = `DLPRT` | SINTRAN code |
| Q-DEV-04 | the DOMINO status codes | ND-814009 |
| Q-DEV-05, 06 | how a DIOC uses bit 31 of an address from `DCNVA`, and how the NUCLEUS library in a controller behaves | controller firmware |
| Q-DEV-07 | the owner number of a process in a controller (`CLUST` is for the ND-500) | SINTRAN code |
| Q-DEV-08, 09 | messages of other DOMINO device classes; the start protocol of PROMAN and OPCOM and the controller programs | SINTRAN code, firmware |
| Q-DEV-10 | the exact place of `DRPRT` and `DLPRT` in the port descriptor | SINTRAN code |
| Q-DEV-11 | where `ENKIC=047526` is | SINTRAN code |
| Q-DEV-12 | whether a SCSI DIOC (stations 10B-13B) is silent during the start of SINTRAN | machine |
| Q-DEV-13 | `DSQCN` of a mirror pool with several requests at once | SINTRAN code |

### Other

| Code | Not known | Where |
|---|---|---|
| Q-OTH-01, 02 | the table format of `jumpg`, and the descriptor `r.0x18` at `B003D0E2` in the linker | linker |
| Q-OTH-03 | the contents of the floppy `211305` | the floppy |
| Q-OTH-07 | why the 3022 registers have two names each; further control bits of `RCON5` and `RSTA5` | manual |
| Q-OTH-08 | the exact step from MAR to ND-100 address | microcode |
| Q-OTH-09 | whether `X500D=177745` is right, and the displacement `SARG-2460B` at `EXQUE` (register `2020B`) | microcode |
| Q-NDX-02, 03, 04 | the seven interrupt context blocks `x_cxbtab` of NDIX, an observed value of `private`, and which microword sets "finished" in the status of a classic ND-500 | NDIX source, `CONT-STORE-10611` |

---

## 3. `ND-500(0) timeout`

`N500TMR` is the watchdog of the ND-500 (`RP-P2-N500.NPL:300-341`, at 127642-127660):

```
127646   CALL RN5STATUS                     % read the ND-500 status word
127647   IF A >< ANSWER THEN                % status is NOT "ANSWER"
127652      T:=5MBBANK; X:=MAILINK; *AAX X5BRK; LDATX
127656      IF A >< 0 GO 5TMRA              % microprogram-break set -> just re-arm
127660  N5ABORT:  N5TIMOUT                  % "ND-500(0) timeout"  (N5TIMOUT = 2000B)
```

- If `5ALIVE` in `CPUAVAILABLE` is clear, `N500TMR` returns at once (line 308). So when this timeout is printed, SINTRAN has already found the CPU.
- `RN5STATUS` (`CC-P2-N500.NPL:680-683`) reads the field `N5STA` of the message at `5MBBANK`. An ND-500 that writes its answer in another cell gives this timeout.
- `MP-P2-N500.NPL:362` and `:545` go to `EN5TIMOUT` when `5ALIVE` is clear.
- The timer itself does not test the level-12 interrupt (`ITB12`, `PH-P2-OPPSTART.NPL:81,2015-2020,3177,3208-3231`). The octobus card interrupts on level 13.

On an ND-5000, when the watchdog message `3RMICV` is never answered, the monitor shows `Micro program.: 0`, then `FATAL ... ND-500(0) Monitor Internal` and `ND-500(0) timeout / CPU locked`, and starts the CPU again at every `@nd-500` (RetroCore emulator).

---

## 4. Where the mailbox is on an ND-5000

**Seen from the ND-5000.** The microcode has the address as a constant, `START_MESS`, in control-store word `000026`. It is a **byte address counted from ADRZERO**, the start of the shared memory, like the pointer of LPARP ("The address of the parameter area in the MFbus memory is given", ND-05.020.01 line 4346). SINTRAN
writes the real value into the first page of `CONTROL-STORE:DATA` before the load: "Some system parameters are patched into this first page" (ND-05.017.01 line 3961). The file on disc has `0x2000` and 0. In the loaded control store (RetroCore emulator):

```
word 025 (SAMSON_CPU)  LARG hw7 = 0x0001    the CPU number
word 026 (START_MESS)  LARG hw7 = 0x8800
word 027 (ZERO_P)      LARG hw7 = 0x0000
```

With the shared memory at `0x420000`, the header is then at `0x428800`; writes to the mailbox were seen at `0x428A10`. The block of a CPU is at `START_MESS + SAMSON_CPU*256` (`INIT_ADRP`):

| | Byte address |
|---|---|
| header | start of shared memory + `START_MESS` |
| per-CPU block | header + CPU number * 256 |
| `X5BEX`, head of the queue (start value -1) | block + 0 |
| `X5ACT`, work flag (start value -1, 0 = work) | block + `0x0A` |
| `X5PRO` | block + `0x0C` |

An emulator can therefore take both numbers from the loaded control store, half word 7 of words 25B and 26B. No ACCP command carries the address: LPARP (021B) gives the buffer for transfers (`X5ACCPBUF`), LSYSPAR (16B) says "where to send octobus error messages" (ND-05.020.01 lines 4276-4290), with
word 1 = `5OMDNO << 8` and two zero words (`CON5IDENT`, `MP-P2-N500.NPL:3617-3632`, `147155`-`147166`).

**Seen from the ND-100.** The mailbox is in pages that `INZ500` allocates at start with `5GBUFF`, after the ACCP buffer (`5FPACCPBUF`) and the hardware buffer (`5FPHWBUF`) (`5P-P2-MON60.NPL:600-640`, number of pages in `5NPMAILBOX`). `5GBUFF` gives `A+ADRZERO` (`RP-P2-N500.NPL:891-932`, line 901). `XMSINIT`
(`RP-P2-N500.NPL:732-772`):

```
5MBBANK (words)   = 5FPMAILBOX << 10
header (words)    = 5MBBANK + X500DF
block of CPU n    = header + n * 5EXTDFSIZE     (200B words = 256 bytes; CPU 1 is station 70B)
```

It also writes the ND-500 address of each block in the header (`X5NACTIVEQ`, lines 747-752, `131171`-`131200`). The messages of a process are reached with `T:=5MBBANK; X:=5PRDESCR.MESSBUFF; *AAX <field>; LDATX` (`5P-P2-MON60.NPL` lines 702, 728, 942, 978, 1100, 1181, 1223, 1251, 1403). `ADRZERO` is set by the operator with `DEFINE-MEMORY-CONFIGURATION`
(line 587, `026733`).

L07 symbols: `N500D=051767`, `5FPAC=011252`, `5FPHW=011253`, `5FPMA=111102`, `5MBBA=004654`, `ADRZE=000060`, `X500D=177745` (-33), `MAILL=000021`, `MAILI=000022`, `5EXTD=000200`, `5OMDN=000000`, `5STAT=000017`; words of the per-CPU block: `X5BEX=0`, `X5NAC=2`, `X5ACT=5`, `X5ACC=20`, `X5OCT=22`, `X5HWB=24`.

The ACCP commands themselves are built by `GMESS 44717`, `ACCPE 45001`, `TRANS 45053`, `RECEI 45145`, `MCLSA 45220`, `CONTA 45225`, `STOPA 45232`, `TERMA 45237` and `WACCP 45267`. Which instruction patches the first page of the control store has not been found.

---

## 5. The check after a control-store load

`JRWCS` (`030-S3SM5`, `045771`) adds the words that were read back (`046036`-`046045`). The expected sum is fetched at `046046` by `ABSLD` (`044656`-`044707`): the word after the last microword in **the same** parameter block, `block[N*8]`. They are compared at `046052`-`046053`; an error goes to `046064` (`EILOCS`). So both
come from the ACCP, and the test finds only faults in the transfer, not a wrong control store.

---

## 6. What the NDIX kernel source confirms

NDIX release 3 is for the **classic ND-500** with the 3022 and 5015. Its "ND-5000 - ND-100 Interface Specification" is also about the ND-500, and so is ND-05.012.01.

- **Address arithmetic.** `fecall` makes an ND-100 word address as (physical address + `private`) / 2 (`locore.s:618`); `private` is ADRZERO.
- **Queues.** Work from the ND-100 is a linked list (`int_descr.id_next`, `iplrec.ip_next`), and the links are ND-100 word addresses (`locore.c:791-796`, `trap.c:696`).
- **Message and status.** ND-05.012.01 section 13 (lines 1090-1400): a header of six words (link, status, sender, receiver, size), a function and its parameters; status 0 free, 1 message to the ND-500, 2 in process, 3 answer, 4 error. Functions 16, 17, 20 and 21 handle registers; 42 is "programmed trap".
- **MON 600B** is a call to the other machine: `callg $0xf8000180,$4,...`, segment 31, offset `0x180`, through a capability marked `PC_IND|PC_OMC`.
- "Nothing but an activate or a terminate from the ND-100 can cause the micro program to leave the IDLE loop" (ND-05.012.01 line 1094).

More: [NDIX-KERNEL-INTERFACE-EVIDENCE-2026-07-20.md](NDIX-KERNEL-INTERFACE-EVIDENCE-2026-07-20.md).
