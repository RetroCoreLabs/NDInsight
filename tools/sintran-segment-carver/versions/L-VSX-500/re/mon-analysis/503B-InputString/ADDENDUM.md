# MON 503B (InputString / DVINST / NINST): the message fields, the 14 arguments, and how the ND LINKER gets its line length

Three things the disassembly of 503B alone does not tell: the names of the message-buffer fields, the order of the arguments, and why a
program that reads a line with 503B may take the length from another call. It goes with this folder's `README.md`,
`503B-InputString.ASM`, `503B-InputString.pseudo.c` and `503B-InputString.bin`.

## 1. Why the handler code does not name its fields

The 503B handler reads its parameters from the ND-500 message buffer by number only (setup block `141342B..141417B`, see
`503B-InputString.ASM`):

```
141360  054066  LDX 66            ; X = a base pointer (message-buffer / datafield base)
141361  046111  LDA ,X 111        ; read the field at displacement 111 from that base
...
141414  047030  LDA I ,X 30       ; read the (indirect) field at displacement 30
141415  004770  STA ,B -10        ; stash into a local slot
...             STA ,B -11        ; (part-2 block) returned byte count staged here
```

The disassembly is complete (218 words, closed control flow). What the displacements mean is
defined by declarations in the SINTRAN **NPL source**.

## 2. The field names, from the NPL source

From the resident char-move/break loop shared by DVINST(503) and DVIO(511)
(`SINTRAN/ND500/mon-oracle-for-NC/tier2-123B-RELES_54B-MDLFI_503B-DVINST.md`, section "Q3 - 503B DVINST (InputString): break
strategy + returned byte count"):

| NPL field | Meaning | Evidence (NPL, RP-P2-N500.NPL / MP-P2-N500.NPL) |
|-----------|---------|-------------------------------------------------|
| `X.MAXBYT`   | max bytes to read (DVINST). `X.11MXBRK` for DVIO(511) | `130326  IF X.SMCNO=511 THEN X.11MXBRK ELSE X.MAXBYT` |
| `X.NOCHRET`  | RETURNED byte count (DVINST). `X.11NOCRET` for DVIO | `130416  ELSE A:=0; AD=:X.NOCHRET` (count written = 5FYLLE) |
| `X.SMCNO`    | the monitor-call number (503 vs 511) - selects the DVINST vs DVIO variant | `130326` (branch on SMCNO) |

- The terminating **break character IS read, stored, and COUNTED**. `MaxNo` is an **inclusive**
  ceiling (the char that reaches MaxNo is kept and counted). So `NOCHRET` INCLUDES the break byte.
- DVINST(503) and DVIO(511) share the resident char-move+break loop; they differ only in which
  message field holds max/return (`MAXBYT`/`NOCHRET` vs `11MXBRK`/`11NOCRET`), keyed by `X.SMCNO`.

Which of the displacements `111` / `30` / `-11` in the handler is `MAXBYT` and which is `NOCHRET` is not worked out.

## 3. The ND-500 argument order (manual)

From `Developer/MON/calls/503B_InputString.yaml` ("Monitor Calls.md", ND-860228.2 EN). 14 arguments, in order:

| # | Name | Dir | Meaning |
|---|------|-----|---------|
| 0 | DevNo        | I | logical device number (1 = own terminal) |
| 1 | MaxNo        | I | max bytes to read before break (== NPL `MAXBYT`) |
| 2 | NoOfBytesRet | O | number of bytes read (== NPL `NOCHRET`) |
| 3 | Buff         | O | buffer that receives the input line |
| 4 | BreakStrat   | I | break setting (8 = user table) |
| 5 | EchoStrat    | I | echo setting (8 = user table) |
| 6..9  | BreakT1..T4 | I | 128-bit break table (bits set = break) |
| 10..13| EchoT1..T4  | I | 128-bit echo table (bits 0 = echo) |

The caller lays these 14 out; SINTRAN's level-12 driver moves them into the message buffer that the
handler in this folder reads. MON 503B is an ND-500 **level-12** call, not GOTAB-dispatched;
the code that moves the arguments into the message has not been read.

## 4. Example: the ND LINKER B01

The linker (`linker-b01.dom`) calls 503B like this:

```
B004AC90: call $0xF8000143, $14, b.20,b.24,b.28,IND(b.32),b.36,b.40,
                                  b.44,b.48,b.52,b.56,b.60,b.64,b.68,b.72
          ; $0xF8000143 = segment 31 | 0x143 = MON 0o503 (503B), 14 args
```

Seen on the nd500x emulator for the command "LIST-DOMAINS": BreakStrat 7, EchoStrat `0xFFFFFFFF`, and values in arguments 1 and 6-13 that are
not a byte count or a break table: MaxNo `0xF80000CB`, BreakT1 and T2 `0x20202020`, T3 `0xB0001D48`, T4 `0xB004D8DE`. They
are leftovers in the linker's locals. An emulator has to put up with them: read as a table, they would make the letter `T` (0x54) a break character.

**The linker does not take the line length from 503B.** It takes it from **MON 313B (InBufferState, IBRISZ)**:

- `0xB004DA8F`: `callg b.64, $2, IND(b.24), IND(b.32)`, where `b.64 = 0xF80000CB` = the segment-31 gate address of MON 313B.
- Straight after, `0xB004DA96  w1 =: b.68`: the linker reads the result from **W1**. Via `0xB004DBEB w4 =: r.0` it goes on to the
  worker at `0xB00476B8`, which fills `[struct+48]`, and the parser at `0xB0039160` (`r := b.8; w move r.48,b.36`) uses it as the scan length.

So 313B has to return its count in W1 as well as in the output argument. An emulator that leaves W1 alone leaves the address of the
call there (`0xF80000CB`). The linker then takes about 4.29 billion as the length, reads past mapped memory and stops with a protection violation
at `0xB00391B6`, for every command.

The rule for an emulator writer: after a monitor call made with CALLG, never leave the call's target address in W1. A
call whose caller reads a value from W1 must set it.
