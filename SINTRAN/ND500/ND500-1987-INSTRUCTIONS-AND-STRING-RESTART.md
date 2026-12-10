# ND-500: the 1987 instruction words and how a string instruction goes on after a trap

Two open questions about the ND-500 CPU, with everything we have found, so they can be put to
the person who designed the CPU. Written 2026-12-10.

Every fact names its source. Where something is not known, it says so. Text marked
**MICROCODE READING** is our own reading of a real control store (the microprogram inside the
CPU). Microcode was read for this document only; it is not used as a source for emulator code.

## Sources and what each one is

| Name used here | What it is | Where |
|---|---|---|
| **The manual** | ND-05.009.4 EN, *ND-500 Reference Manual* (OCR text) | `Reference-Manuals/ND-05.009.4 EN ND-500 Reference Manual.md` in this repository; "line N" means a line of that file |
| **The micro program guide** | ND-05.012.01, *ND-500 Micro Program Guide* | `Reference-Manuals/500/ND-05.012.01 ND-500 Micro Program Guide.md` |
| **The ND-5000 microprogram guide** | ND-05.022.1, *ND-5000 Microprogram Guide* | `Reference-Manuals/500/ND-05.022.1 EN ND-5000 Microprogram Guide.md` |
| **The ND-5000 hardware description** | ND-05.020.01 | `Reference-Manuals/500/ND-05.020.01 EN ND-5000 Hardware Description.md` |
| **NEC-01** | *ND-500 course* notes, register reference | `manuals/NEC-01 - ND-500 course.md` in the ND500UC repository |
| **ND-500 control store** | `CONT-STORE-10611.DATA`, 8192 words of 144 bits. The only ND-500 (not ND-5000) microcode known to survive. Checked: every word passes its parity bit, and it disassembles and reassembles to the same bytes | ND500UC repository, `docs/MC/`; listings in ND500UC `docs/MC/CONT-STORE-10611.md` and NDMicroAsm `src/NDMicroAsm/microcode/ND-500/CONT-STORE-10611.LISTING.TXT` |
| **ND-5000 control store B30** | `MICRO-5800-B30.DATA`, 16384 words of 128 bits, from an ND-5800, **with ND's own label table** `MICRO-5800-B30.LABE` (names like `MOVE_BYTES`, `MB_RESTART`) | RetroCore `Nuget/HackerCorpLabs.Emulation.CPU.ND5000/tests/MC/`; listing in the ND5000UC repository, `microcode/MICRO-5800-B30.md` |
| **The compiler** | PLANC-500 G (June 9, 1986), the real compiler, run in the nd500x emulator | nd-lang `tests/oracle/pre/ASP51.PLNC`; nd-lang `docs/real-compiler-faults.md`, section "The 1987 instruction words" |
| **P33, P18** | nd-lang defect notes | nd-lang `docs/BUGS.md` |

All addresses in control stores are octal. "Context block" means the save area for one process's
registers, which the manual calls the register block (manual chapter 2, Table 5, lines 945-975).

Two cautions about the microcode readings:

1. **ND-5000 is not ND-500.** B30 is a different machine (128-bit microword, different hardware).
   What B30 does is evidence of what ND intended, not proof of what an ND-500 does.
2. **The ND-500 opcode map is not in the control store.** On the ND-500 the step from an
   instruction code to its first microword is made by a PROM on the sequencer board; the PROM was
   never dumped (ND500UC `docs/OPCODE-MAP-BITLOGIC-ANALYSIS-2026-09-08.md`). So for the ND-500 we
   cannot read "code FFFD starts at microword X" from the store. For B30 the map in RetroCore
   (`src/Generated/DispatchMapB30.g.cs`) is also rebuilt by us, row by row, not read from hardware.

---

## Question 1: the six 1987 words the compiler writes

### What the compiler does (measured)

PLANC-500 G accepts these six words in `$*` assembly lines, each with **three** operands, and
writes these codes (nd-lang `tests/oracle/pre/ASP51.PLNC`, its real object; P33 note of 2026-12-10;
`real-compiler-faults.md`):

| Compiler word | Code (hex) | Code (octal) | Operands written |
|---|---|---|---|
| `W PLCCN` | FFFD | 177775 | three, each a specifier byte and a four-byte displacement (5 bytes) |
| `W NCPLC` | FFFE | 177776 | three |
| `BY WHOLE` | FE9D | 177235 | three |
| `BY RHOLE` | FE9E | 177236 | three |
| `BY MHOLE` | FE9F | 177237 | three |
| `BY SSMOV` | FE77 | 177167 | three |

With two operands, `W PLCCN aa,bb` and `BY WHOLE aa,bb` give MISSING OPERAND(S); `W MHOLE`,
`W SSMOV`, `MHOLE aa` give OPERATION NOT RECOGNIZED (probe ASP50, `real-compiler-faults.md`).

The compiler's own instruction table (decoded from `PLANC-500-G00.DOM`, offset 334B5H,
`real-compiler-faults.md`): `WHOLE 06C0 FE9D`, `RHOLE 06C0 FE9E`, `MHOLE 06C0 FE9F` (one flags word,
so one operand shape for all three); `PLCCN 00C0 FFFD`, `NCPLC 00C0 FFFE`; `SSMOV 0180 FE77` sits
next to `BMOVE 0180 FD20 FE78 FE79 FE7A FE7B`, the same flags word as BMOVE. The name TOSSP is not
in the compiler.

The real ND-500 Assembler 2.15 (January 1982) knows none of the six (nd-lang
`docs/measurements/asm500-unknown-words-2026-12-05.md`).

### What the manual says

All are in Appendix D, "New instructions - 1987 extension" (line 12597).

| Word | Manual | Operands | Operation (manual text) |
|---|---|---|---|
| W PLCCN FFFDH | 15.15, page 268, lines 9848-9884 | 2: `<source/r/W>,<destination/w/W>` | `(u-l+1) -> N`, `a + 1 -> A`; PLANC descriptor (address a, lower l, upper u) to ND-500 descriptor (number of elements N, address A); Z if N = 0, S from sign |
| W NCPLC FFFEH | 15.16, page 269, lines 9886-9920 | 2 | `A -> a`, `O -> l`, `N - 1 -> u`, `If u-l+1 < 0, 0 -> N` |
| BY RHOLE FE9EH | 16.26.1, page 301, lines 10956-11003 | 2: `<hole/r/by/I1>,<string/w/by/I2>` | bytes from a NUCLEUS hole to a string until source empty or destination full; hole descriptor = hole number + one reserved word; PV trap if no access, IOV trap if "the hole is not a message", nothing moved and registers unchanged in both |
| BY WHOLE FE9DH | 16.26.2, page 302, lines 11007-11050 | 2: `<string/r/by/I1>,<hole/w/by/I2>` | the same, string to hole |
| TOSSP FE9F | 16.30, page 313, lines 11363-11385 | 1: `TOSSP := <operand/r/W>` | `<operand> -> TOS`; "a check on magnitude greater than B.SP is performed. If true, a stack overflow trap condition exists" |
| t SSMOV 177167 | code table only, line 14397 | - | "SSMOV reserved for future use"; no section, no operation |

Section 16.26 (line 10945) says the hole instructions are "for running low level operating
systems tasks ... known as NUCLEUS", for communication between processors and between machines.

Two small things in the manual text that may be OCR damage (**not checked against a scan**):
PLCCN's `a + 1 -> A` may be `a + l -> A` (l = lower bound); NCPLC's `O -> l` is probably `0 -> l`.

### What the emulators do today

- nd500x and RetroCore's ND-500 CPU decode PLCCN with **two** operands (nd500x
  `src/cpu/instructions/SYSTEM/Plccn.c`; RetroCore `Emulated.HW/ND/CPU/ND500/Instructions/SYSTEM/Plccn.cs`).
  Compiled code with the third operand therefore decodes wrongly after it (P33).
- The other five stop the emulator **by name** ("instruction not built") instead of running
  anything: nd500x commit a26699c (`STOP_INSTRUCTION_NOT_BUILT`), RetroCore commit 612e037b4
  (`CpuND500.Execute.cs`, `NotBuiltReason`). Both commits checked in their logs on 2026-12-10.

### MICROCODE READING: the ND-500 control store (CONT-STORE-10611)

- Earlier work places this store **before** the 1987 extension: the '87 instructions CAD, JUMPS,
  PHYLADR, WPHS, RPHS, LREGBL, SREGBL, LCNTXT, SCNTXT, SCPUNO and SVERS have no entry in it, and the
  absence of SVERS and TSET was carved word by word (ND500UC `docs/PLAN.md`, the 2026-09-21
  classification; RetroCore `AbsentInstructionEvidenceTests`).
- For the six words of this question: **no routine for them was found in this store.** This is not
  proof of absence, because the opcode map PROM is missing (caution 2 above). No word of the store
  could be tied to FFFD, FFFE, FE9D, FE9E, FE9F or FE77.
- **So the only surviving ND-500 microcode cannot answer question 1.**

### MICROCODE READING: the ND-5000 control store B30

B30 has every one of these instructions, under ND's own names in the label table. (We tried to
compare with the older store A30 too, but its label file in our copy is unreadable bytes, so no
claim is made about A30.)

**Entry words found by label** (B30 listing, entry area around 001000-002050):

| Label | Address | What the entry words do |
|---|---|---|
| `WHOLE` | 001063 | reads operand 1 into SC3; 001064 sets `SC10 := BM02 - 1` = 3 and jumps to `WHOLE_1` (004635) |
| `GETINF`, `SEND`, `RECVE` | 001065, 001067, 001071 | the other NUCLEUS words (manual 16.26.3 on) sit right after WHOLE |
| `PLCCNBI` | 001073 | PLCCN for **bit** elements |
| `NCPLC` | 001075 | reads operand 1 (`TYP,DD`, a 3-word read) and goes to `NCPLC_1` (010507) |
| `PLCCN` (also labelled `RESW18`) | 001767 | PLCCN for W elements; `RESBY18` 001727 = PLCCNBY, plus labels `PLCCNH` 001747, `PLCCNF` 002007, `PLCCND` 002027, `PLCCNDD` 003010 |
| `LOATSP` | 002041 | "load TOS special": reads operand 1 into SC3, then `LOADTOS_SP` (012173) reads a second value into SC4 and compares `SC3 - SC4` |
| `SSMOV` | 001200 | three operand fetches: 001200 address of operand 1 (`LADDR EA1SAVE`), 001201 address of operand 2 (`LADDR EA2SAVE`), 001202 the value of operand 3 into SC3; then `SSMOV_1` (005622) |

Labels `RHOLE` and `MHOLE` (as entries) and `TOSSP` do **not** exist in the B30 label table.

What this shows, read with care:

1. **SSMOV is a real instruction in B30, with three operands**: two addresses and one value. That
   matches the compiler's three operands and its table, where SSMOV sits beside BMOVE (BMOVE also
   takes two places and a count, manual 14.x / P33). It does **not** match the manual, where SSMOV
   is "reserved". B30 labels inside the routine: `SSMOV_R` (005636), `SSMOV_BYM` (005660),
   `SSMOV_END` (005661). What SSMOV computes was not worked out for this document.
2. **The hole instructions share one routine whose own name is MHOLE.** The body `WHOLE_1` at 004635
   carries a second label, `MHOLE_1`, in ND's table. After reading its operands (004635 into SC4,
   004637 into SC5, 004640 a further operand into SC6, 004643 into SC7) it reaches `MHOLE_TAB`
   (004654), a jump table with **three** targets: `MHOLE_READ` (004657), `MHOLE_WRIT` (004747),
   `MHOLE_INSE` (004752). There is also a resume path `MHOLEREST` (005047) with its own three-way
   table `MHOLERTAB` (005053: read-continue, write-continue, write-continue). So in ND's microcode
   "MHOLE" is the name of the common hole mover, with three functions: read, write, insert.
   How the function is chosen was not followed to the end (the WHOLE entry sets SC10 = 3, and
   004645-004650 test SC10 against SC7, a value read from the operands).
3. **The WHOLE entry reads more than two operands' worth of data.** Reads go to SC3, SC4, SC5, SC6
   and SC7 before the table. Some of these are words of a descriptor (a descriptor operand is two
   words), so the count of *operand specifiers* is not certain from this reading.
4. **PLCCN exists for seven element types** (bit, byte, halfword, word, float, double, and "DD").
   The manual gives only `W PLCCN`. Each body (010442 for W, 010450, 010456, 010464, 010472, 010500)
   reads the 3-word PLANC descriptor (address into SC4, lower bound into Q and SC6, upper bound),
   computes `upper - lower + 1` into SC7, scales Q by the element size (shifts `Q*LOG` twice for W,
   once for halfword, none for byte, an arithmetic right shift by 3 for bits), fetches the **second**
   operand specifier (`G,OPS`, `LADDR EA2SAVE`), writes SC7 (the number of elements) and then
   `SC4 + Q` (address + lower bound times element size) into it, and ends with `G,OOPS` (fetch of
   the next instruction). That is **two operand specifiers**, not three. It also suggests the
   manual's `a + 1 -> A` should read "a + l x element size".
5. **NCPLC** (010507-010514) fetches the second operand's address (`LADDR EA2SAVE`, 010507) and
   writes three words to it: `SC5 - 1` (N - 1, from the first descriptor word), a **zero** (010513
   `ALU,FZRO ... WRITE`) and SC6 (the address A). The zero fits the manual's `0 -> l` reading. In
   which order the three land in memory depends on displacements that this listing prints
   unreliably, so it is not stated here. It ends with `G,OOPS` at 010514: again two operand
   specifiers.
6. **FE9F in B30**: RetroCore's rebuilt map sends FE9F to `LOADTOS_SP` (012173), but the row
   says it was matched by name with the manual, not measured. In B30 the routine is reached through
   the entry `LOATSP` (002041), and the entry reads **two** values (SC3, then SC4 at 012173) and
   compares them, where the manual's TOSSP has one operand. Which code reaches `LOATSP` is not
   known.

**Where the microcode is unclear:**
- We do not know which instruction codes reach `PLCCN`, `PLCCNBI` ... `PLCCNDD`, `LOATSP` or
  `MHOLE`, because the opcode map is ours, not ND's. In particular: does FE9F reach the hole mover
  (as the compiler's name MHOLE suggests) or `LOATSP` (as the manual's TOSSP suggests)?
- The B30 PLCCN and NCPLC bodies take two operand specifiers. If a real 1986 compiler writes three,
  either the CPU of that time took three, or the compiler's third operand is never read, or the
  codes changed between the compiler's design and the 1987 manual. We cannot tell which.

### What is not known (question 1)

- What the third operand of PLCCN, NCPLC, WHOLE, RHOLE, MHOLE and SSMOV is, as the compiler writes it.
- Whether any ND-500 (as opposed to ND-5000) microcode ever ran these words.
- What the NUCLEUS hole table is: where it lives, how a hole number selects an entry, what "the
  hole is not a message" means, and what access check gives PV. No manual we hold describes it.
- What FE9F does: MHOLE (third hole operation: insert?) or TOSSP (special TOS load).
- What SSMOV does, and why the 1987 manual calls it reserved when B30 has a routine for it.

---

## Question 2: how a string instruction goes on after a trap

### What the manual says

- **The 'mic' registers** (chapter 2, line 945): the context block "contains scratch registers named
  'mic'. These are registers accessible from microprogram only, for use in macroinstructions that
  may be interrupted while operating on more data than are handled by the general registers."
  Table 5 (lines 951-975) numbers them **27, 28, 29, 30, 39 and 40**. Note: the table starts with
  "1: Trapping P, 2: P", while 16.27 (line 11135) says "Program counter is register number=0" and
  "Register number*4 gives displacement"; the two numberings differ by one or two. Which is meant
  is not certain from the text.
- **Mask bit for the mic registers** (16.27, table at lines 11166-11177): "MIC" has bit number 30
  in the mask of SREGBL, LREGBL, SCNTXT and LCNTXT. The numbers in that table look octal (A1 is 10
  right after I4 at 7; 8 and 9 never appear), so bit 30 is decimal bit 24. This is our reading of
  the table, not stated in the manual. One mask bit covers all the mic registers.
- **PD, Part Done** (6.5.4, page 62, line 2252): "This bit is used by the microprogram in long
  interruptable instructions to indicate if the instruction is to be restarted, e.g. after page
  fault in string instructions." ST1 bit 2, a status bit with no trap (Table 10, line 2369).
- **Trap timing** (6.5.7, page 65, lines 2339-2345): "During" traps are "the same as 'Before' except
  for some instructions partially executed before the trap occurs and which may continue after
  being restarted. (String, block move and fill, call, enter, and return instructions) ...
  destinations in multiple destination operand instructions have unpredictable values. If the
  instruction is to be restarted, the trap handler should not modify the saved register block."
  Page fault, protect violation, descriptor range, illegal index, stack overflow/underflow are
  "During" (D) traps in Table 10.
- **String introduction** (14.1, page 227 on, lines 8241-8300): I1 and I2 are the element numbers in
  the source and destination; after the instruction they point to the next element or the element
  that stopped it; on a range error "the I1 and I2 registers are then unmodified". On overlap: "In
  cases where the length of the string operands can be determined prior to start of execution, the
  microcode will take care of overlap; if necessary, by operating on the string elements in the
  reverse order." For while/until instructions overlap gives unpredictable results.
- **The micro program guide example** (16.3, pages 71-72, lines 2607-2800): a user-written
  instruction MADD sets PD in S1 at first entry and clears **AM#11**, its count of additions done; a
  restart tests `COND,PDONE`, steps AM#11 and the index registers back one element and goes on; the
  end clears PD. It is an example for user microcode, not a description of the built-in string
  instructions.
- **The ND-5000 microprogram guide** (6.2, lines 897-899): "Two of the scratch registers (SC1 and
  SC2) will be included in the context block, where key values to survive a process change may be
  held. This is useful in the string instruction and instructions of type array processing
  functions."
- **The ND-5000 hardware description** (4.2, lines 2738-2744): trap handling step 4, "After traps.
  Only when inside long (string) instructions ... P is trapping P, and P is restarting P."
  The status table (lines 2752-2786) shows ST1 bits 0 to 4 (including PD, bit 2) come from the MIC
  (microinstruction controller) chip.
- **NEC-01** (3.17.2, line 2753): S1 bit 0 "Not used", bit 2 "Part done".

### What the emulators do today (P18)

Neither nd500x nor RetroCore keeps any part-done state. After a page fault they leave I1/I2 as they
were and run the whole instruction again. That gives the same result unless the source is changed
by the instruction's own earlier stores (a reverse move over an overlapping string, and the
while/until moves). No program is known to hit this (P18; nd500x `Smovn.c`).

### MICROCODE READING: the ND-500 control store (CONT-STORE-10611)

**Which registers are the 'mic' registers.** The context save table is the microword list
010363-010417, picked by register number with a jump (`JMPREL`, 010360-010361); the load table is
010423-010457. Read in order, register number n is:

| n | 0 | 1 | 2 | 3 | 4-7 | 8-11 | 12-15 | 16 | 17 | 18 | 19 | 20 | 21 | 22 | 23 | 24 | 25, 26 | 27 | 28 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| saved from | P | L | B | R | X#0-3 (I1-I4) | AM#0-3 (A1-A4) | AL#0-3 (E1-E4) | S1 | AL#16 (S2) | AL#17 | AM#7 | LL | (HL, separate, 010462) | AL#7 | AM#15 | AM#14 | not saved (010414, 010415 only step the pointer) | **AM#11** | **AL#11** |

If n = manual Table 5 number minus 2 (P = 2 in Table 5; S1 at 16 = ST1 at 18; LL at 20 = 22; HL
skipped at 21 = 23; AL#7 at 22 = THA at 24, and AL#7 is used as the trap handler table base at
011622-011624), then: **manual mic registers 29 and 30 are AM#11 and AL#11; manual 27 and 28 are
not saved by this store; 39 and 40 are past the end of the table (n = 28 is the last).** The "minus
2" alignment is our inference from the matching rows, not stated anywhere.

AM#11 is the same register the micro program guide's MADD example uses as its count.

**What the string instructions put in AM#11 / AL#11** (all writes to these two registers in the
string area, from the ND500UC listing):

| Microword | Write | Where (by the string dispatch carve, `SINTRAN/ND500/STRING-DISPATCH-BLOCK-CARVE-RELAY-2026-08-17.md`) |
|---|---|---|
| 003367, 003370 | `AL#11 := AM#24` (a count), `AM#11 := X#0` (I1) | after the BMOVE D body, before SMOVE |
| 003562, 003563 | `AL#11 := AM#24`, `AM#11 := X#0` | SMVWH area (entry 672, body 3566) |
| 003711, 003712 | `AM#11 := X#0`, `AL#11 := X#1` (I1 and I2) | before SMOVN (entries 676-702) |
| 004114, 004115 | `AM#11 := AM#21` (the fill value), `AL#11 := X#1` | end of SMOVN D |
| 004157, 004164, 004171 | `AM#11 := X#1`, `AM#11 := AM#21`, `AL#11 := X#1` | SFILL D |
| 004305, 004306 | `AL#11 := AM#24`, `AM#11 := X#0` | first two-descriptor family (entries 715 on) |
| 004575, 004576 | `AM#11 := X#0` or kept, `AL#11 := X#1` | same family |
| 003030 ... 003360 | `AM#11 := AM#24`, then `AM#11 - 1` per element | BMOVE (a count of elements left) |

**PD in the ND-500 store.** PD is set with `ALU,OR A,XD,S1 B,BM#2 D,S1` and cleared with
`ALU,ANDCB A,XD,S1 B,BM#2 D,S1`. The string bodies set it before their element loop and clear it on
every way out (for example SFILL BY: 004132 sets PD and calls the loop 005150, 004133 clears PD and
leaves through 000266). There are 92 words that test `COND,PDONE`; nearly every string entry body
starts with one (SMOVE 003404, SMOVN 003736/003772/004017/004046/004072, SFILL 004121-004155, the
two-descriptor family 004316-004674). S1 is saved and loaded with the context (row 16 above), so PD
survives a process switch with it.

**A direction bit in S1 bit 0.** SMOVE 003415 and 003422 set or clear S1 bit 0 (`T,OR F,ANDCB ...
B,BM#0 D,S1`) after an overlap test (`COND,MCRY` on the two addresses), and the exits 003425 and
003433 clear it again. On the other path, 003426 tests S1 bit 0 and then computes `X#0 - AM#11`
(how far I1 has moved from the I1 saved in AM#11) and `AL#11 - AM#24`. The reverse set-up at
003423 / 003376-003400 moves I1 and I2 to the last element (`X#0 + AL#11 - 1`, `X#1 + AL#11 - 1`),
and 005117-005120 adds `AL#11 + 1` back at the end. NEC-01 calls S1 bit 0 "not used"; this store
uses it as a work bit. **Our reading: bit 0 = "this move is running in reverse".**

**Restoring I1 and I2.** 005115-005116 set `X#0 := AM#11 + AM#20` and `X#1 := AL#11 + AM#20`; ten
exits of SMOVN jump there (003757 ... 004112). So at least for SMOVN, I1/I2 at the end are
computed from the values saved in the mic registers plus a count in AM#20.

**Where the ND-500 reading is unclear:**
- The branch sense of the conditional words (which arm is "first start" and which is "restart")
  was not decoded with certainty; the sequencer code `SEQ?303` that follows many PD tests is not
  in our field table. So we can say *which* registers are written and tested, not yet *in which
  order a restart runs*.
- Whether I1/I2 are stepped per element during the loop (e.g. SFILL's loop 005140 `X#1 + 1`,
  005154) or only at the end differs between instructions; a trap in the middle of the loop leaves
  whatever value the loop had reached, and how the restart path treats that is not settled.
- What AM#20 holds when 005115 runs.

### MICROCODE READING: the ND-5000 control store B30

Here ND's own label names make the mechanism much easier to see. The shared byte mover is
`MOVE_BYTES` (005666), called from SMOVE (006357, 006372, 006402, 006420 ...) and other string
instructions (11 callers in the label table).

1. **Context:** the context save writes SC1 (014735) and SC2 (014736); the context load reads two
   words into SC1 (015014) and SC2 (015015). So SC1 and SC2 survive a process switch, as the
   ND-5000 microprogram guide says. (An earlier working note of ours said SC1/SC2 are "saved but
   never reloaded"; 015014-015015 show that note is wrong.) The status read for the save
   (`READST1`, 015017-015025) takes bits 0-4 from the MIC status (mask `37404200037` octal at
   015021, low five bits), so PD (bit 2) and bit 0 are saved with ST1.
2. **First start** (`MB_FIRST`, 005701): `SC1 := SC2` - SC2 is the number of bytes to move, SC1 the
   number still to move. If source and destination are the same address, nothing is moved
   (005702-005703, then `MB_RESET_PD`).
3. **PD and direction set before the loop:** forward, `MBF_FORWARD` 005757 `MIC,STS := SC7 OR BM02`
   (sets bit 2, PD); reverse, `MBF_REVERSE` 005707 `MIC,STS := SC7 + BM02 + 1` (sets bit 2 and bit 0,
   if both were clear). **Bit 0 marks a reverse move** - the same use of bit 0 as in the ND-500 store.
4. **Inside the loops SC1 counts down with every element moved:** 005722 and 005772 (`SC1 - 1`, byte
   loops), 005736 and 005742 (`SC1 - 4`, word loops), 005755. These loop words carry `ISAMP`, the
   point where the loop can be interrupted.
5. **Restart** (`MB_RESTART`, 005667): tests bit 0 of the saved status. Forward
   (`MB_R_FORWARD`, 005675): `SC10 := SC2 - SC1`, the bytes already done, as offset from the start.
   Reverse (`MB_R_REVERSE`, 005671): `SC10 := SC1 - 1`, the last byte not yet done. Both then
   recompute the addresses (`MB_CALC_ADDR`) and go on from there.
6. **End:** `MB_RESET_PD` clears PD.
7. **I1 and I2 do not move during the copy.** SMOVE BY adds the count to them only after
   `MOVE_BYTES` returns: 006373 `X1 := X1 + SC2`, 006374 `X2 := X2 + SC2` (halfword form 006403-006406
   with the count scaled). So after a trap in the middle of SMOVE, I1 and I2 still hold their
   starting values, and the progress is in SC1 (left), SC2 (total) and status bits 0 and 2.
8. This answers the overlapping reverse move for B30: the restart goes on from `SC1 - 1` downward
   and does not read any element twice, because it never starts again from the top.

**Where the B30 reading is unclear:**
- The test at the top of `MOVE_BYTES` (005666) and in SMOVE (006354) is `TESTOBJ=46` (octal), a
  condition code that **no ND document names** (RetroCore `src/Conditions.cs` notes the hole in both
  the mnemonic table and ND-05.022.1 Appendix A). `COND,PDONE` is code 36 octal, and it does not
  occur in B30 at all. The labels `MB_FIRST` / `MB_RESTART` make it very likely that 46 is the
  restart test in this generation, but that is inference from names. RetroCore's ND-5000 engine
  treats code 46 as always true, a choice made by its test sweep.
- `MB_CALC_ADDR` was not read.
- How the other string instructions (compare, scan, translate, fill) use SC1/SC2 was not read.

### What is not known (question 2)

- For each ND-500 string instruction: exactly which value each mic register holds at the moment
  of a trap (count left, count done, starting I1/I2, fill value), and in which order the restart
  path rebuilds I1/I2.
- What mic registers 27, 28, 39 and 40 are for, since the ND-500 store saves only two (AM#11,
  AL#11) and B30 saves only two (SC1, SC2).
- Whether on the ND-500 I1/I2 move element by element (as some loops seem to do) or only at the end
  (as B30's SMOVE does), and so what a trap handler sees in I1/I2 in the saved block.
- Whether S1 bit 0 as a "reverse" marker is a documented part of the saved state. A trap handler
  that clears "not used" bits in ST1 would break a restart.
- Whether the register numbering in Table 5 starts at 0 or 1 (or 2) for P.

---

## Questions for the designer

1. PLANC-500 G (June 1986) writes PLCCN, NCPLC, WHOLE, RHOLE, MHOLE and SSMOV with **three** operands;
   the 1987 manual gives PLCCN, NCPLC, RHOLE and WHOLE two. What is the third operand, and did any
   ND-500 CPU read it?
2. Code FE9F: the compiler calls it MHOLE (with WHOLE FE9D and RHOLE FE9E); the 1987 manual calls it
   TOSSP, "special load of TOS", one operand. Which is right for the ND-500, and was the code given
   out twice? In the ND-5000 B30 microcode the hole routine is named MHOLE and has three functions,
   read, write and insert - is MHOLE the "insert" hole operation?
3. FE77 SSMOV: the manual says "reserved for future use", but the ND-5000 B30 microcode has an SSMOV
   routine taking two addresses and a value. What does SSMOV do?
4. The NUCLEUS hole: what is the hole table, where is it, what does a hole number select, what
   makes "the hole is not a message" (IOV), and what access check gives the protect violation?
   Is there a NUCLEUS programmer's manual?
5. PLCCN: is the operation `A := a + l x element size` (the manual's OCR reads "a + 1")? The B30
   microcode has PLCCN for bit, byte, halfword, word, float, double and one more type - which codes
   select them?
6. Did any ND-500 (not ND-5000) control store include the 1987 extension? Our only ND-500 store,
   CONT-STORE-10611, has none of it.
7. For each string instruction, what do the mic registers hold when a trap stops it, and in which
   order are I1 and I2 rebuilt on restart? In our ND-500 store the two saved mic registers are AM#11
   and AL#11; is that all of it, and what are mic registers 27, 28, 39 and 40 used for?
8. Do I1 and I2 in the saved register block show the starting values or the progress so far while
   PD is set? (B30's SMOVE keeps the starting values and counts in SC1.)
9. Both our ND-500 store and B30 use ST1 bit 0 to mark a move running in reverse. Is that right,
   and should a trap handler leave bit 0 alone?
10. Table 5 numbers "Trapping P" 1 and P 2; section 16.27 says the program counter is register 0.
    Which numbering is right for SREGBL/LREGBL, and is the mask table in 16.27 octal (MIC = bit 30
    octal = 24)?
