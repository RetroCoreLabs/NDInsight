# ACCP registers, control commands and trap signals, and how to run one microinstruction

What the access processor (ACCP, card ND-324716, an MC68000) of the ND-5000 can do to the CPU: its registers, all commands of the control port `0x220000`, the mode
register with every value the firmware writes, the trap signals ATRAP and FATAL, and the commands that load, start, stop and read the microprogram, with a recipe for
running one microinstruction. Also the system parameters, the octobus station numbers and the CPU model.

Sources: the firmware `octo.bin` (`Installation/Communication/OctobusAccp/eprom/`, addresses are ROM addresses unless marked), and
[ND-05.020.01 ND-5000 Hardware Description](../../Reference-Manuals/500/ND-05.020.01%20EN%20ND-5000%20Hardware%20Description.md) chapter 5 "The Access
Module". "Line" is a line in that file.

`[V]` read in the firmware or the manual - `[I]` inferred - `[OPEN]` not known.

---

## 1. The registers

Only the address bits MA(23-20) select the device (page 103) `[V]`. The manual has no list of the ACCP's addresses. They follow from how the firmware uses them, and
every use fits the manual's tables. Chapter 4 of ND-14001 is about the octobus adapter of the DOMINO controllers, at other addresses (`FF81xx`), and does not fit the ACCP.

| Address | Device | What shows it |
|---|---|---|
| `0x220000` | **ACON**, control decoder, write only | every value written is a command of table 9 or a combination with bits 15-12, except `0x0008` (section 2) |
| `0x330000` / `0x330001` | **MREG**, mode register, upper / lower byte, write only | "odd byte address for the lower part and even byte address for the upper part" (page 112); every bit used fits table 8 |
| `0x440000` | **AOB** (write) / **AIB** (read), DB bits 15-0 | with `0x550000` it forms one 32-bit word at `0x71F8` and `0x7374` |
| `0x550000` | **ASR** (write) / **APR** (read), DB bits 31-16 | as above, and the port for the microword |
| `0x660000` / `0x660001` | **ASTS**, status register, upper / lower byte, read only | `0x72EC` waits for bit 0 AIBF, reads `0x440000` and gives `0x0005` RAIBF, which is the handshake in the manual |

The firmware keeps copies of MREG in RAM, because it cannot be read: `0x1144EE` (upper) and `0x1144EF` (lower).

**AIB and AOB** `[V]`:

- `0x72EC`: wait for AIBF (`0x660001` bit 0), read AIB, give RAIBF.
- `0x72AC`: wait while AOBF is set (`0x660001` bit 1), write AOB, then set MREG bit 14 (AOBF).
- `0x7374`: the same as `0x72EC` with 32 bits: APR is the upper half, AIB the lower.

---

## 2. The control port `0x220000` (ACON)

ACON makes strobe pulses. Bits 4-0 are a command, and bits 15-12 are four separate control lines (page 113) `[V]`:

| Bit | Name | Meaning |
|---|---|---|
| 15 | AEDRL | Enable MPC(31-0) to DB(31-0) |
| 14 | EAOB | Enable AOB(15-0) to DB(15-0) |
| 13 | MODE | Force MODE of the SSRs to 1 (MIR/MISR, APR/ASR) |
| 12 | ASDI | Force serial data input of the SSR to 1 |
| 4-0 | COMMAND | command code |

So `0x300F` and `0x000F` are the same command (ADCLK) with different control lines.

The values that the firmware wrote in one start of the card (counted in the RetroCore emulator of the card) `[V]`:

| Value | Count | Command | Meaning |
|---|---|---|---|
| `0x0010` | 1,720,195 | MDCLK | DCLK to MISR (microinstruction shadow register) |
| `0x000F` | 1,678,257 | ADCLK | DCLK to ASR (address/data shadow register) |
| `0x3010` | 41,939 | MODE+ASDI + MDCLK | clock MISR with MODE and serial-data-in forced |
| `0x0015` | 20,979 | ARMA | ACCP reclock MAR |
| `0x0006` | 20,964 | **WCS** | **Write Control Store** |
| `0x2011` | 80 | MODE + CAPR | PCLK to APR, with MODE forced |
| `0x0005` | 20 | RAIBF | Reset AIBF flag and clear MASKAIBF flip-flop |
| `0x2010` | 10 | MODE + MDCLK | |
| `0x0018` | 8 | AMIRCK | ACCP reclock MIR **without** ECMIR |
| `0x0001` | 5 | TRIG | Trigger for tracer |
| `0x0007` | 4 | MASKAIBF | Mask AIB-flag interrupt |
| `0x0017` | 4 | ARMI | ACCP reclock MIR **with** ECMIR |
| `0x2018` | 4 | MODE + AMIRCK | |
| `0x001A` | 3 | ARAL | ACCP reclock ALU |
| `0x300F` | 1 | MODE+ASDI + ADCLK | |
| `0x4016` | 1 | EAOB + ARIA | ACCP reclock IAR and MIBT, with AOB gated onto DB |
| `0x8013` | 1 | AEDRL + CAPRAIB | CAIB and CAPR, with MPC(31-0) gated onto DB(31-0) |

The counts depend on the run: a start with another configuration gave 284 of `0x2018`.

The other commands in table 9: `0h` DUMMY, `2h` CLRALIVE, `9h` CAIB, `Ah` ALWAD, `Ch` ADWRQ, `Dh` ADRRQ, `14h` SHIFT ("not used"). The firmware has CLRALIVE at
`0x7AA4`, in the ALIVE check, and ALWAD, ADRRQ, ADWRQ and CAIB in the memory access at `0x70CC`-`0x71C4` as `0x400A`, `0x400D`, `0x400C` and `0x4009`. The firmware also
uses `0x0008` (at `0x6512`, `0x6888` and `0x100EC`), which the manual does not have; the use in ENKICK looks like the opposite of MASKAIBF `[I]`.

### The bus test `0x71F8` `[V]`

`0x300F`, `0x4016` and `0x8013` together are not part of the initialisation. They are the loopback test of the internal buses:

```
7204  D0.low  -> 0x440000        ; argument low  16 -> AOB   (DB 15-0)
720a  swap D0
720c  D0.high -> 0x550000        ; argument high 16 -> ASR   (DB 31-16)
7212  MREG bit 6  MR     on  (Master Reset, active at 0)
7224  MREG bit 8  BUSTEST on
7240  0x300F   MODE+ASDI + ADCLK
7248  0x4016   EAOB   + ARIA        ; gate AOB onto DB, reclock IAR and MIBT
7250  0x000F   ADCLK
7258  0x8013   AEDRL  + CAPRAIB     ; gate MPC(31-0) onto DB, clock AIB and APR together
7260  read 0x550000 -> result high 16
7268  read 0x440000 -> result low  16
726e  MREG back
```

BUSTEST "allows data to be routed from DB via XB and IB, and back to DB via MPC bus" (table 8). The callers are at `0x5C16` (octobus command `0x23`, TBUS), `0x8758`
(a console test command), `0xB470`, `0xB5DE` and `0xB750`.

### The shift of 128 bits

`0x0010` and `0x000F` are two commands to two shift registers, MISR and ASR, not two halves of one clock. Two 8-bit chains are clocked at once, one for the even
and one for the odd bytes of MISR (figure 25, page 109), so 64 steps carry 128 bits. The write at `0x7776` gives MDCLK before ADCLK, and the read at `0x77B6` ADCLK before MDCLK.
The sequences are in [HANDOFF-ACCP-LINK-SEAM-CONTRACT-2026-08-04.md](HANDOFF-ACCP-LINK-SEAM-CONTRACT-2026-08-04.md).

About 20,970 microwords of 128 bits were written in this start, so a model of the ACCP gives a second copy of the control store that can be compared with the microcode file.

### A read of `0x220000` `[V]`

ACON cannot be read, but the firmware reads the address. `0x7D26` reads sixteen 16-bit words from `0x220000`, turns rows into columns (a 16 x 16 bit transpose), and
stores them at `0x114550`. They give the class of the CPU, see [ACCP-COMPLETE-REFERENCE.md](ACCP-COMPLETE-REFERENCE.md) part 5. Which device answers the read is
`[OPEN]`. It is not APR, which is read at `0x550000`.

---

## 3. The mode register MREG

| Bit | Name | Active at | Function |
|---|---|---|---|
| 0 | FAST | 1 | CPU clock fast (63 ns) |
| 1 | SLOW | 0 | CPU clock slow (156 ns) |
| 2 | AMODE | 0 | ACCP mode: stop the CPU, only the ACCP uses the buses |
| 3 | MRUN | 1 | Start microprogram |
| 4 | ORESEN | 1 | Octobus Reset Enable |
| 5 | MLOCK | 0 | Memory Lock, for ACCP semaphore cycles in MFbus |
| 6 | MR | 0 | Master Reset |
| 7 | MASKOBT | 0 | Mask Octobus Transmit interrupt |
| 8 | BUSTEST | 1 | route DB via XB and IB back to DB via MPC (only in AMODE) |
| 9 | AECC | 1 | ACCP Enable Control Cache |
| 10 | AECS | 1 | ACCP Enable Control Store |
| 11 | OMESS | 1 | Octobus Message in AOB |
| 12 | ATRAP | 1 | ACCP Trap signal to the ND-5000 |
| 13 | FATAL | 1 | ACCP Fatal trap signal to the ND-5000 |
| 14 | AOBF | 1 | AOB contains valid data |
| 15 | OBACT | 1 | Octobus Activity LED |

`[V]`, table 8. "Three of these bits can be read as an A-operand by the microprogram" (page 112); the manual does not say which.

**AECC and AECS are two enables.** An emulator that treats them as one mixes the control cache with the control store.

### Every value the firmware writes to the upper byte `[V]`

Written as a whole byte, to the register only. The copy in RAM is not changed, so the next write from the copy takes the trap bits away again:

| Address | Value | Bits set | ATRAP | FATAL | When |
|---|---|---|---|---|---|
| `0x056C` | `0xF0` | OBACT, AOBF, **FATAL**, ATRAP | 1 | **1** | kick 377B from the station in the first system-parameter word (`0x1143A0`): remote master clear |
| `0x084A` | `0xF0` | OBACT, AOBF, **FATAL**, ATRAP | 1 | **1** | interrupt level 7 with ASTS bit 13 POWFAIL active: power failure |
| `0x061C` | `0xD8` | OBACT, AOBF, ATRAP, OMESS | 1 | 0 | a kick or ident passed on to the CPU |
| `0x5958` | `0xD0` | OBACT, AOBF, ATRAP | 1 | 0 | octobus command AMICTRAP (`0x18`) |
| `0x7C10` | `0x00` | none | 0 | 0 | |

Single bits changed through the copy `0x1144EE`:

| MREG bit | Name | set at | cleared at |
|---|---|---|---|
| 8 | BUSTEST | `0x7224` | `0x7276` |
| 9 | AECC | `0x765A` | `0x76C4` |
| 10 | AECS | `0x7434`, `0x78F2` (not through the copy) | `0x7484` |
| 14 | AOBF | `0x72CA`, `0x7352` | `0x72DC`, `0x7364` |
| 15 | OBACT | `0x4D32` | `0x6890` |

OMESS, ATRAP and FATAL are never set or cleared one by one.

`0x77FE` writes a given byte to both the copy and the register. It is called from the console command that loads the mode register (`0x951E`) and from the octobus
command LMODE (`0x29`, at `0x606E`).

---

## 4. The trap signals ATRAP and FATAL

**A kick and an ACCP trap look different** `[V]`. A kick or ident gives ATRAP with OMESS (`0xD8`). AMICTRAP gives "ATRAP without OMESS to distinguish this from octobus
kicks/idents" (section 5.3.14), `0xD0`.

**FATAL comes in two cases** `[V]`, the same sequence in both:

```
move.b #0xF0,(0x00330000)     ; OBACT + AOBF + FATAL + ATRAP, all at once
SLOW off                      ; it was put on just before
10000 turns of a wait loop    ; the microprogram still runs
jsr 0x795A                    ; STOPMIC
```

1. At `0x0510` (interrupt level 3), when the received frame has both C and B set, information byte 377B, and the source station in the first system-parameter word. The firmware then
   starts itself again (`jmp 0xC72`).
2. At `0x0826` (interrupt level 7), when `0x660000` bit 5 is 0. That is ASTS bit 13, POWFAIL, active at 0. It ends with `rte`. When the bit is 1, which is the case for the octobus
   emergency TERMINATE (244B), the handler goes to `0x0876` instead: it empties the octobus receiver at `0x880000` and starts the firmware again. **TERMINATE does not give FATAL.**

The wait loop gives the microprogram time to see the signal before it is stopped.

To set FATAL alone: the console command that loads the mode register (`0x945E`) has no check of the flag "microprogram running", and accepts any upper byte.
`0x20` is FATAL. The number is read in the console's current number base, which is 16 after a start. The command then asks for the lower byte, where MRUN, AMODE and MR are, and a
wrong value there stops or resets the CPU. The octobus command LMODE is refused while the microprogram runs (section 5.3.39).

**On the CPU side** ATRAP is AFLAG bit 5. The bit numbers of AFLAG and MREG are not the same, and what AFLAG bit 6 stands for is not known. See
[ANSWERS-ACCP-CPU-SEAM-CONTRACT-2026-08-04.md](ANSWERS-ACCP-CPU-SEAM-CONTRACT-2026-08-04.md).

AFLAG bits 7 and 8 come from the data and instruction memory management (DMM and IMM), not from the ACCP. The manual says that async traps are put "together with IMM and DMM traps in a special microstatus
register" (line 3296) `[V]`; that AFLAG is this register is `[I]`.

**What a read of AOB clears** is given in two ways in ND-05.020.01 `[OPEN]`: the note in table 8 says all of bits 8-15, while the text on pages 102 and 108 names only AOBF and ATRAP. With the second,
FATAL stays set after the CPU has read AOB.

---

## 5. Run one microinstruction

The manual gives the method (section 5.3.25) `[V]`:

> "Single-stepping of microprograms can be achieved by setting the STOP-bit in every
> microinstruction and using this command to step one instruction at a time."

There is no command for a single step. The order is **STOP, LOAD MAR, (LOAD MIR,) CONTINUE, STOP, READ MIR**.

### Three things that stop it

1. **The flag `0x1143AC`, "microprogram running".** START and CONTINUE set it, and STOP clears it. So does the console's ALIVE check, when the microprogram turns out to be stopped. LOAD MAR, LOAD MIR, READ MIR,
   the dump commands and LMODE are refused while it is set, with Messnak -1 (377B). It is only what the ACCP believes: a STOP bit in a microword halts the CPU and does not clear the flag. Therefore the second STOP is needed.
2. **CONTINUE waits until a stop comes.** "If no stop condition is present, the command waits until the stop bit is set" (section 5.3.25). With no STOP bit in reach it never ends, and the ND-120 must send TERMINATE.
3. **After ENABLE KICK, STOP is refused** with Messnak -2 (section 5.3.24). On a system where SINTRAN has started the ND-5000, kicks are enabled `[I]`. Use an ACCP that has the control store
   loaded and has not been given ENABLE KICK.

### The commands

Octobus messages to OMD 3: the command byte first, then the parameters in 16-bit words, most significant byte first. The answer is Messack (`00`) with any data in the same
message, or Messnak (`FF`), an error code and the two bytes of ASTS.

| Command | Code | Parameters | Answer | Errors | Console routine |
|---|---|---|---|---|---|
| STOPMIC | `0x1C` | none | none | 0 not started, -2 kicks enabled | `0x91B8` -> `0x795A` |
| STARTMIC | `0x36` | address, 2 bytes | none | -1, 9 control store not initialised | `0x9110` -> `0x78CA` |
| CONTMIC | `0x1D` | none | none, after the stop | 0 not started | `0x9218` -> `0x79BC` |
| ALIVE | `0x1F` | none | none | 7 not alive | `0x9D9C` -> `0x7A9C` |
| LMAR | `0x20` | address, 2 bytes | none | -1 | `0x8D98` -> `0x76E6` |
| LMIR | `0x21` | microinstruction, 16 bytes | none | -1 | `0x8E04` -> `0x773E` |
| RMIR | `0x22` | none | MIR, 16 bytes | -1 | `0x8F64` -> `0x775A` |
| DCSD (dump one word) | `0x16` | address, 2 bytes | microinstruction 16 bytes, checksum addend 2 bytes | -1, 5 control store error | |

The codes are from [ACCP-OCTOBUS-COMMAND-TABLE-2026-08-02.md](ACCP-OCTOBUS-COMMAND-TABLE-2026-08-02.md). The octobus command and the console command with the same function are
two different command sets, with different codes.

Notes:

- **Word order** `[V]`: bits 127-112 first, bits 15-0 last, both in the message (sections 5.3.17-5.3.20) and in the buffer `0x1144F0`-`0x1144FF`.
- **LMAR** has no check of the address. The control store has 16384 words (highest address 37777 octal). The console command does nothing, and gives no error, if the operand is -1.
- **LMIR** on the console reads MIR back, compares, and reports a difference. Use it first, to check the byte order.
- **RMIR** moves MIR to MISR and shifts it out. Afterwards MISR does not hold the microword any more `[I]`. Give it last.
- **DCSD** overwrites MAR, MIR and MISR `[V]`: it loads MAR (`0x76E6`), reads the word into MIR (`0x0018` with AECS), and shifts MISR out. Use it before LMAR, never between LMAR and RMIR. The manual calls
  the data "Messnak parameters" in 5.3.19, which looks like an error for Messack `[I]`.
- **DCCD and DUCC** dump the control cache, at the address in LA. The routine is `0x764E`.
- **CONTMIC** first clears and then sets MRUN (section 5.3.25).
- **START** on an ND-5400 or ND-5500 clears FAST and SLOW both (`0x7926`). The manual does not mention it, and the reason is `[OPEN]`.

### Is the CPU halted?

ASTS bit 12, STOP, is the microprogrammed stop. Bit 10, ALIVE, is a flip-flop "clocked by the MIR clock and reset by the ACCP. The microprogram has stopped if ALIVE is not set
approximately 10us after it has been reset" (section 5.3.26) `[V]`. STOP set and the ALIVE command answering Messnak 7 together mean halted.

### The steps

| Step | Command | Must give |
|---|---|---|
| 1 | STOPMIC | Messack, or Messnak 0 if it was stopped already |
| 2 | ALIVE | **Messnak 7**, the CPU is halted |
| 3 | DCSD, if wanted | the word at the address |
| 4 | LMAR with the address | Messack |
| 5 | LMIR, if the word is to be replaced | Messack |
| 6 | CONTMIC | Messack after the stop. Needs a STOP bit in a word that is reached |
| 7 | STOPMIC | Messack. Without it step 8 gives Messnak -1 |
| 8 | RMIR | Messack and 16 bytes |

With the STOP bit set in the word that is studied, one studies a changed word. Setting it in the next word avoids that. Whether the STOP bit has an influence on a sneak cycle (EXUC) is `[OPEN]`.

### The tracer

ND-05.020.01 chapter 13 `[V]`: a trace memory 160 bits wide and 4K deep stores every micro or nanocycle. In the partition CTRACE the 16 lowest bits are the microprogram address (MAR), and the upper 16 have the
DCC nano-sequence states, COBR, MRMI, MICW, WAIT, a spare and TRIGD. The others are ITRACE (MIB), DTRACE (DB) and ATRACE (AOP). Only the
microprogram can read it, in five 32-bit partitions, after clearing the Trace Address Counter.

The microprogram controls it with the destination `D,SPEC,CTRACE`: bit 1 arms, bit 2 triggers. Codes: 1 clear address counter and disarm, 2 arm, 3 clear and arm, 4 trigger and disarm, 5 trigger, disarm and clear, 6
trigger and arm again, 7 trigger, arm and clear. A mode register can "stop microprogram on trigger". The ACCP can trigger it (ACON TRIG) and see that it has triggered (ASTS bit 14, ARMED). An ACCP address of the trace
memory has not been found.

---

## 6. The system parameters: LSYSPAR (CMSYSPAR)

Six bytes, three 16-bit words `[V]` (section 5.3.13):

| Word | 15..8 | 7..0 |
|---|---|---|
| 1 | Error station no. | Error OMD |
| 2 | Host station no. | Host OMD |
| 3 | Optional parameter | Optional parameter |

The firmware keeps them at `0x1143A0`, `0x1143A2` and `0x1143A4`. The answer is Messack with no data.

After a start at address 0 the microprogram asks for them: it sets ACCPTRAP (ASTS bit 11) and writes code 1 to AIB. The ACCP then sends the three words through AOB (`0x0AFA`). If the command has not been
given before, it sends -1 three times, and "the microprogram is then not able to send octobus error messages". The manual says this in section 5.3.13; line 4150 (section 5.3.8) has it the other
way round, that the ACCP asks the microprogram. The firmware does what section 5.3.13 says `[V]`.

The commands come over the octobus (protocol version 5). The serial line (version 3) is off until the console command SET SERIAL LINE, because a single character from a
SINTRAN broadcast would leave the ACCP waiting for the second byte of a pair (page 124) `[V]`.

---

## 7. Station numbers

ND-05.020.01 appendix 2 `[V]`:

| Station no. (octal) | Device |
|---|---|
| 1 | ND-120 CPU |
| 2-7 | MFbus controllers |
| 10-13 | SCSI controllers (disk) |
| 14-15 | Matra VME |
| 16-17 | Multifunction communication |
| 20 | Hyperchannel |
| 21-23 | FDDI (fibernet) |
| 24-27 | FPS-5000 |
| 30-33 | Graphic controller |
| 34-67 | Free for expansion |
| **70-76** | **ND-5000 CPU** |

An ND-5000 has no thumbwheel for the number. It is a local node, and ND-14001 section 4.8.1 says that local nodes are inhibited until the MFbus controller has given them a number
and written 1 to bit 7 of MASTA. Before that the node answers nothing. If the signal XRFO is not pulsing, there is no bus master, and the stations choose one themselves: the one with the lowest number (line 10781). A frame to a station that is not there gives acknowledge `00` and 15 retries.

---

## 8. CPU types and models

ND-05.020.01 section 1.7.1 `[V]`:

| CPU type | Covers models | Systems |
|---|---|---|
| 1 | model 2 | ND-5200 |
| 2 | models 4, 5, 7 | ND-5400, ND-5500, ND-5700 |
| 3 | model 8 | ND-5800, ND-5900 |

Type 1 has no cache and AAP modules, and does floating point in microcode. Type 2 has them. Type 3 has its own mother board, cache and IDA module, and the IDAC "booster". The clock
speed differs per model (table 4). How the model is coded: [ANSWER-CPU-MODEL-ENCODINGS-2026-07-30.md](ANSWER-CPU-MODEL-ENCODINGS-2026-07-30.md).

---

## 9. Protect violation and page fault in the ND-5000

These do not come from the ACCP. From ND-05.020.01 `[V]`:

- **PV** (status bit 36) "is set by the microprogram when a segment without a capability is accessed, or when an ALT or WRITE protection is violated. The microprogram decides to set this
  bit when IMM or DMM traps are handled" (line 3212). **PGF** (trap 38) is found in the same way (line 3226).
- **HWF** (trap 41), hardware fault, is "reported to the supervising computer directly" (line 3234).
- The address translation is done by the MMS baby card, not by the microprogram as in the ND-500/2. The microprogram comes in only at page fault, protect violation, memory error and the like (lines 5164-5182).
- "When there is a TSB-fault the Write-Permitted flag in TSB is set to a logical AND of the (Write-Permitted flag in the capability) and the (inverted most significant bit of the last index page
  entry)" (line 5728). This rule differs from the ND-500.
- Zero entries: "The PST entry contains zero. Page fault." and "The index-entry contains zero. Page fault." (lines 9882-10010).

---

## 10. Interrupt vectors of the ACCP

```
0x60  00 00 04 ae   vector 24  spurious
0x64  00 00 04 ba   vector 25  IRQ1 autovector
0x68  00 00 04 c6   vector 26  IRQ2 autovector
0x6c  00 00 05 10   vector 27  IRQ3 autovector: octobus receive
0x70  00 00 06 94   vector 28  IRQ4 autovector
0x74  00 00 07 96   vector 29  IRQ5 autovector
0x78  00 00 07 a8   vector 30  IRQ6 autovector
0x7c  00 00 08 26   vector 31  IRQ7 autovector: TERMINATE and power failure
```

The level-3 handler reads the octobus receiver at `0x880000` as its first step, so level 3 is the receive interrupt `[I]`.
