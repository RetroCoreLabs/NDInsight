# Getting an ND-500 running: which program does what, and in which order

Who talks to the ND-500 when `@ND-500` is used, what runs on the ND-500 itself, which functions of MON 60B put code and data into it, and the order from "a CPU is there" to a running program.

**Where it comes from.** The ND-500 monitor `nd-500-mon-j04.prog`, the swapper `SWAPPER-K01`, and the NPL source of the MON 60B code, `SINTRAN/NPL-SOURCE/NPL/5P-P2-MON60.NPL`. Paths are from the root of the repository. Related pages:

- `SINTRAN/ND500/nd-500-mon/nd-500-mon-j04.prog.md` - the monitor
- `SINTRAN/ND500/nd-500-mon/mon60-callers/INDEX.md` and `SUBFUNCTION-TABLE.md` beside it - all functions of MON 60B
- `SINTRAN/ND500/swapper/swapper-k01.pseg.md`, `swapper-k01.dseg.md` - the swapper
- `SINTRAN/ND500/ND500-BUS-INTERFACE-REFERENCE.md` - the interface
- `SINTRAN/ND500/ND500-MAILBOX-MESSAGE-CATALOG.md` - the messages

---

## 1. Who talks to whom

```
operator (N500: prompt)
  -> ND-500 monitor  nd-500-mon-j04.prog  (ND-100 user program)
       - makes a parameter block and chooses a function of MON 60B
       - ONE instruction goes down: MON 60 at 146256B (it has no IOX of its own)
  -> MON 60B in SINTRAN  (5P-P2-MON60.NPL)
       - table 5IFUNC, by function code
       - puts the parameters in the buffer and drives the interface
  -> the 3022/5015 registers  (CONTROL/STATUS/MAR/DATA/TAG)
  -> ND-500 microcode (control store)
       - reads the message from memory (address in MAR), carries it out, writes the answer
  -> interrupt on level 12 in the ND-100
```

The monitor program never touches the interface registers. All IOX to the 3022/5015 comes from SINTRAN.

## 2. What runs on the ND-500 side

1. **The control store (microcode).** It carries out the ND-500 instructions. The ND-100 loads it over the interface; before that the ND-500 does nothing. Every MON 60B call can return `ECSLOAD`, "control store must be loaded", and the monitor then loads `(SYSTEM)CONTROL-STORE:DATA`. A microword has 144 bits in the
   ND-500 and 128 bits in the ND-5800, sent as parts of 16 bits.
2. **The swapper (`swapper-k01`)**, process 0: an ordinary ND-500 program of two segments that moves pages. It asks SINTRAN for work with `MON 377B` and ends with `MON 0B`. It is neither the CPU nor the microcode.
3. **User programs and standard domains**, placed and started through the monitor.

## 3. The MON 60B functions that load and set things

From `SUBFUNCTION-TABLE.md` (`5P-P2-MON60.NPL`):

| Function | What |
|-------|---------|
| `037` | LOAD CONTROL STORE (load a file) |
| `024`/`157` | WRITE CONTROL STORE (from a user buffer) |
| `023` | READ CONTROL STORE |
| `040` | DEFINE MEMORY CONFIGURATION: which ND-100 page is ND-500 physical address 0 |
| `060` | LIST MEMORY CONFIGURATION |
| `006`/`160` | LOAD (PLACE) ONE SEGMENT (`160` = new domain format) |
| `055`/`056` | START-PLACE / END-PLACE |
| `007` | PLACE SWAPPER |
| `054` | start the swapper |
| `004`/`005` | WRITE LOGICAL PROGRAM / DATA MEMORY |
| `033` | WRITE PHYSICAL DATA MEMORY |
| `110` | WRITE INTO A PHYSICAL SEGMENT |
| `001`/`011` | WRITE REGISTER(S) |
| `025` | MICRO-START at an address |
| `034`/`035` | MICRO-STOP / MASTER-CLEAR |
| `012` | START ND-500 PROGRAM |
| `136`/`143` | ACTIVATE a stopped process / a program in ND-500 or ND-100 |

Reading back: `041` interface status, `051` communication register (IODATUT), `057` microprogram version, `170` CPU type and microprogram version, `172` scratch register file, `173` set CPU status.

The functions go to `177B`; `143B`-`173B` are in `SUBFUNCTION-TABLE.md`.

## 4. The order of a start

Put together from the above; not followed step by step on a real machine.

1. **Is there a CPU?** `CH5CPUPRESENT` reads the status register and decides between the old ND-500 and the ND-5000 (`SAMSON`); see `ND500-BUS-INTERFACE-REFERENCE.md` section 8.1. Without an answer the ND-500 is taken as not there.
2. **Memory configuration** (`040`). On the system where this was read `MEM-CONF` gave ND-500 address 0 at ND-100 page `004100B` = word address `0x210000`, and the pages `004100B`-`004252B` in use. The ND-100 must have memory there: the microcode reads and writes it.
3. **Control store** (`037`, or `024`/`157`). The micro clock starts. To check: `023`, `057`, `170`, or the command `COMPARE-CONTROL-STORE`.
4. **Micro-start** (`025`) if needed. After that bit 9 of the status register (`5CLOST`) is clear.
5. **The swapper**: `007`, then `054`.
6. **The program**: `055`, `006` or `160` for each segment, `056`, then `012`.

The monitor does step 3 by itself. When the file `(SYSTEM)CONTROL-STORE:DATA` is missing, every ND-500 command ends with `NO SUCH FILE NAME`.
