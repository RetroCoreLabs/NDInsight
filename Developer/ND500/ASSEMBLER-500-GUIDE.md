# The ND-500 Assembler (ND-10311): assembling, linking and running a program

The ND-500 Assembler turns ND-500 assembly source (`:SYMB`) into a relocatable `:NRF` object. The ND Linker
then makes a runnable domain from it, as for PLANC and C (see [ND-LINKER-PRACTICAL-GUIDE.md](ND-LINKER-PRACTICAL-GUIDE.md)).
The assembler itself is an **ND-100 program**: it runs on the ND-100 side of the machine and writes
ND-500 code.

This chapter is the practical path, with examples that were run. The language is covered by:

- [ND-60.113.02 NORD-500 Assembler Reference Manual](../../Reference-Manuals/ND-60.113.02%20EN%20Assembler%20Reference%20Manual.md)
  (second edition 05/80, written for assembler 2.5)
- [../Languages/System/NORD-500-ASSEMBLER-DEVELOPER-GUIDE.md](../Languages/System/NORD-500-ASSEMBLER-DEVELOPER-GUIDE.md)
  and [../Languages/System/NORD-500-ASSEMBLER-EXPERT-GUIDE.md](../Languages/System/NORD-500-ASSEMBLER-EXPERT-GUIDE.md)
  (written from the manual in 2025, not from runs; where they differ from this chapter, this chapter was measured)
- the product information sheet [ND-10311-A1-EN](../../Installation/Product-Info/ND-10311-A1-EN.md) and the
  install page [ND-10311](../../Installation/Software/ND-10311/README.md)

## How this chapter knows what it says

The tags of [README.md](README.md) apply, plus one:

- **[measured, shell]** - run on 4 December 2026 with the vendor program `ASSEMBLER-500:PROG`
  (`ND-500 ASSEMBLER 2.15, 13 JANUARY 1982.`) on the nd100x emulator in shell mode: the ND-100 program
  runs as on the machine, but there is **no SINTRAN**. Its monitor calls are answered by ndmonlib, the
  emulators' own implementation of the SINTRAN III monitor calls. The objects were linked with
  `ndlink`, the host linker of the nd-lang repository (not the vendor ND Linker), and the domains were run
  on the nd500x emulator in the same shell mode. Everything the assembler printed and wrote is its own.

What follows from that:

- The dates in the listings say 1996. ndmonlib shifts the host date back by 30 years, so that the old
  programs see a date they can handle. A real machine prints its own date.
- **Not measured:** the assembler under real SINTRAN III, and linking its object with the vendor ND Linker
  (`LINKER-B01`). Both are [unknown] here.

## 1. The two known versions

| Version text in the file | File | Where |
|---|---|---|
| `NORD-500 ASSEMBLER 2.13', 10 JUNE 1981` | `ASSEMBLER-500:BPUN` | floppy `ND-10311A` in the [Norsk Data software archive](https://retrocorelabs.github.io/norskdata-software-archive/#/products/ND-10311) |
| `ND-500 ASSEMBLER 2.15, 13 JANUARY 1982.` | `ASSEMBLER-500:PROG` | a private copy (file date 1990-09-24), not in the archive. **Every run in this chapter used this one.** |

## 2. Starting it, and its commands [measured, shell]

The program prints its version and then a `$` prompt:

```
ND-500 ASSEMBLER 2.15, 13 JANUARY 1982.
$
```

Under SINTRAN III a `:PROG` file is started by giving its name at the `@` prompt (`@ASSEMBLER-500`); that
is the normal SINTRAN rule, not measured here [unknown]. In the nd100x shell the command was
`RUN-PROGRAM ASSEMBLER-500`.

`HELP` asks `COMMAND NAME:`; an empty answer lists every command. Version 2.15 answered:

```
$HELP
COMMAND NAME:
HELP         <COMMAND NAME>
EXIT
PAGE-SIZE    <LINES PER PAGE>
ASSEMBLE     <SOURCE FILE> <LIST FILE> <OBJECT FILE>
LIST         <LIST DIRECIVE>
NO-LIST      <LIST DIRECIVE>
PRINT-MACRO  <MACRO NAME> <OUTPUT FILE>
TABLE-SIZES  <SIZE PARAMETER>
```

(`DIRECIVE` is spelled so by the program.) Two differences from the manual: the manual's `LINES` command
is `PAGE-SIZE` in 2.15, and `HELP` gives no editor commands, although the words of a line editor
(`APPEND`, `INSERT`, `EDIT`, ...) can be read inside the file. Whether those can be reached is [unknown].

`EXIT` leaves the program (monitor call 0B).

### ASSEMBLE

```
$ASSEMBLE HELLO,"HELLO","HELLO"
NO ERRORS DETECTED
TIME USED IS LESS THAN 1 SEC.
```

- The three parameters are the source, the listing and the object. The default types are `:SYMB`,
  `:LIST` and `:NRF` [manual 3.4]: `HELLO` above means `HELLO:SYMB`, `HELLO:LIST` and `HELLO:NRF`.
- A name in double quotes asks SINTRAN to create the file if it does not exist, as with the other
  compilers ([README.md](README.md)); a plain name must exist already.
- **A parameter left out is asked for; an empty answer means "none".** `ASSEMBLE BAD,"BAD"` printed
  `OBJECT FILE:`, and an empty line gave a listing with no object [measured, shell]. `ASSEMBLE BAD,,`
  (two commas at the end) also printed `OBJECT FILE:`. The manual says that with no listing the error
  messages go to the terminal, and with no object none is written [manual 3.4].
- `LIST GENERATED-CODE` before `ASSEMBLE` adds the bytes of every instruction to the listing, in octal
  (section 4). The other list directives are in the manual, section 3.5.

## 3. Example 1: hello world [measured, shell]

Source [examples/assembler-500/HELLO.SYMB](examples/assembler-500/HELLO.SYMB):

```
MODULE HELLO
  MAIN START
OUTSTR: EQU 37B9 + 162B   % MONITOR CALL 162B, OUTSTRING
LEAVE: EQU 37B9 + 0B      % MONITOR CALL 0B, EXIT
STK: STACK FIXED
TERM: W DATA 1            % FILE NUMBER 1 = THE TERMINAL
MSG: STRINGDATA 'HELLO FROM THE ND-500 ASSEMBLER'''
ENDSTACK
START: INIT STK,#SCLC,100
  CALLG OUTSTR,2,B.TERM,B.MSG
  CALLG LEAVE,0
ENDMODULE
```

What each part is:

- `MAIN START` names the label where the program starts [manual 1.3].
- **A monitor call is a `CALLG` to segment 37B**: the address is `37B9 + <call number>` (37B shifted up
  by 9 octal digits, the segment field), then the number of parameters, then their addresses. This form
  is from the example in the SINTRAN III Monitor Calls manual
  ([../MON/Monitor Calls.md](../MON/Monitor%20Calls.md), the ND-500 assembler example).
- `STACK FIXED` ... `ENDSTACK` declares the data of the main program's stack frame; `INIT STK,#SCLC,100`
  sets up the stack with that frame (`#SCLC` is the frame's size) and a total of 100 [manual 1.3].
- `B.TERM` is the address of `TERM` in the frame (B is the frame register).
- The text for OutString (162B) ends with an apostrophe; inside a string `''` is one apostrophe, so
  `'...'''` is the text followed by its end mark.
- **End the main program with monitor call 0.** A plain `RET` at the end of the main program returned to
  an address with no code: nd500x stopped with "invalid instruction 0x00" right after it [measured,
  shell]. What the vendor linker puts there is [unknown].

The run:

```
$ASSEMBLE HELLO,"HELLO","HELLO"
NO ERRORS DETECTED
TIME USED IS LESS THAN 1 SEC.
```

```
ndlink -o HELLO.DOM HELLO.NRF          (host linker)
Program: 35B P01   Data: 104B D01

@HELLO                                 (nd500x)
HELLO FROM THE ND-500 ASSEMBLER
```

## 4. Example 2: a loop, a compare and a jump [measured, shell]

Source [examples/assembler-500/COUNT.SYMB](examples/assembler-500/COUNT.SYMB) prints the digits 1 to 5, one
per line, with OutByte (monitor call 2B):

```
MODULE COUNT
  MAIN START
OUTBYT: EQU 37B9 + 2B     % MONITOR CALL 2B, OUTBYTE
LEAVE: EQU 37B9 + 0B      % MONITOR CALL 0B, EXIT
STK: STACK FIXED
TERM: W DATA 1            % FILE NUMBER 1 = THE TERMINAL
N: W DATA 0               % THE COUNTER
CH: W DATA 0              % THE DIGIT TO PRINT
CR: W DATA 15B
LF: W DATA 12B
ENDSTACK
START: INIT STK,#SCLC,100
AGAIN: W1 := B.N
  W1 + 1
  W1 =: B.N
  W1 + 60B                % THE CHARACTER CODE OF 0
  W1 =: B.CH
  CALLG OUTBYT,2,B.TERM,B.CH
  CALLG OUTBYT,2,B.TERM,B.CR
  CALLG OUTBYT,2,B.TERM,B.LF
  W1 := B.N
  W1 COMP 5
  IF < GO AGAIN
  CALLG LEAVE,0
ENDMODULE
```

- `W1 := x` loads register W1 (a 32-bit word register), `W1 + 1` adds, `W1 =: x` stores: the operator
  after the register is the operation, as in PLANC's inline assembly.
- `W1 COMP 5` compares and sets the status; `IF < GO AGAIN` jumps while W1 was below 5.

Assembled after `LIST GENERATED-CODE`, the listing (`COUNT:LIST`, blank lines left out) shows the place of
each instruction and its bytes in octal; `D` is the data frame, `S` a place in it, `P` the program:

```
ND-500 ASSEMBLER 2.15       WEDNESDAY   4 DECEMBER 1996   1551:34   PAGE 1
MODULE COUNT.
   1                                              MODULE COUNT
   2                                                MAIN START
   3                                              OUTBYT: EQU 37B9 + 2B     % MONITOR CALL 2B, OUTBYTE
   4                                              LEAVE: EQU 37B9 + 0B      % MONITOR CALL 0B, EXIT
   5 D 00000000000                                STK: STACK FIXED
   6 S 00000000024                    00000000001 TERM: W DATA 1            % FILE NUMBER 1 = THE TERMINAL
   7 S 00000000030                    00000000000 N: W DATA 0               % THE COUNTER
   8 S 00000000034                    00000000000 CH: W DATA 0              % THE DIGIT TO PRINT
   9 S 00000000040                    00000000015 CR: W DATA 15B
  10 S 00000000044                    00000000012 LF: W DATA 12B
  11                                              ENDSTACK
  12 P 00000000000    334             00000000000 START: INIT STK,#SCLC,100
                                  315 050
                                  315 144
  13 P 00000000011    014         106             AGAIN: W1 := B.N
  14 P 00000000013    124         001               W1 + 1
  15 P 00000000015    040         106               W1 =: B.N
  16 P 00000000017    124         315 060           W1 + 60B                % THE CHARACTER CODE OF 0
  17 P 00000000022    040         107               W1 =: B.CH
  18 P 00000000024    265         317 37000000002   CALLG OUTBYT,2,B.TERM,B.CH
                                  002
                                  105
                                  107
  ...
  21 P 00000000057    014         106               W1 := B.N
  22 P 00000000061    064         005               W1 COMP 5
  23 P 00000000063    312             326           IF < GO AGAIN
  24 P 00000000065    265         317 37000000000   CALLG LEAVE,0
                                  000
  25 P 00000000074                                ENDMODULE
GLOBAL SYMBOLS
AGAIN             W   P       00000000011
CH                W  A        00000000034
...
START             W   P M     00000000000
STK               W    D      00000000000
```

What the listing shows:

- The first data-element of the frame is placed at 24B, not at 0; why is not worked out here [unknown].
  `B.N` is written as one byte of operand, 106B; how that byte encodes the frame place 30B is in the
  ND-500 Reference Manual's operand section, not checked here.
- `CALLG OUTBYT,2,...`: the opcode 265B, the address `37000000002B` (segment 37B, call 2B), the count 2,
  then one byte for each parameter.
- `M` in the symbol table marks the main start.

The run, linked with ndlink and started on nd500x:

```
Program: 100B P01   Data: 54B D01
@COUNT
1
2
3
4
5
```

## 5. Error messages [measured, shell]

The loop example with two mistakes, `W1 PLUS 1` (no such operation) and `W1 := B.NN` (no such name),
assembled with a listing and no object:

```
$ASSEMBLE BAD,"BAD"
OBJECT FILE:
2 ERRORS DETECTED
TIME USED IS 1 SEC.
```

The listing has each message under its line. The place is given as the nearest label before it plus a
count of lines:

```
  14                 W1 PLUS 1
**** BAD, AGAIN+1: OPERATION NOT RECOGNIZED
...
  21 P 00000000055   W1 := B.NN
**** BAD, AGAIN+8: SYMBOL NOT DEFINED
```

`OPERATION NOT RECOGNIZED` is also the text PLANC-500 G gives for an unknown word in its inline assembly.

## 6. Linking with the vendor ND Linker [manual, unknown]

The ND Linker runs the auto job `LINKER-AUTO-5ASM:JOB` at `CLOSE` when the module with the main start was
made by the assembler (the comments of that job file, preserved under user SYSTEM). The job as shipped
only prints `ND-500x Assembler Auto Job  -  Link/load part.`: an assembler program needs no runtime
library. The commands are those of [ND-LINKER-PRACTICAL-GUIDE.md](ND-LINKER-PRACTICAL-GUIDE.md)
(`OPEN-DOMAIN "HELLO"`, `LOAD HELLO`, `CLOSE`). This has not been run with an assembler object.

## 7. When it does not work

| Symptom | Cause | How it is known |
|---|---|---|
| `NO SUCH FILE NAME`, then `LIST FILE:` right after the start, without the version line | the program got no terminal to read: the nd100x shell was given its input from a pipe. Run it from a terminal (or a pseudo-terminal such as `script`) | measured, shell |
| `ILLEGAL COMMAND` | the word is not one of the commands in section 2 - for example a file name typed at `$` | measured, shell |
| `OBJECT FILE:` (or `LIST FILE:`) asked | that parameter is missing; answer with a name, or an empty line for none | measured, shell |
| the program stops with "invalid instruction" after its last line | the main program ended with `RET`; end it with `CALLG 37B9 + 0B,0` | measured, shell |
