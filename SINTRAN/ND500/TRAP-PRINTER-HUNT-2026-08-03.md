# The ND-500 trap report: what its fields mean, and which code prints it

The report that starts with `At program address:` after a trap in an ND-500 program or in the swapper: how to read the address, why some fields can be zero, how to find the instruction that failed, and the routines in the ND-500 monitor that print it.

**Where it comes from.** The manual ND-05.017.01 EN, ND-5000 Hardware Maintenance, chapter 6 (pages 109, 114, 115), and the ND-500 monitor `MON-DEBUG:PROG` (version J04, `nd-500-mon/nd-500-mon-j04.prog`). `[V]` = read at the place given. Addresses in the monitor are octal.

---

## 1. The address is segment and byte offset `[V]`

The manual shows one fault in two ways. Page 114, the report to the user:

```
*** ND-5000 HARDWARE FAULT ***
At program address:        1                   31B
From CPU in slot position:                      6D
Logical address:           1             466414B
MEMORY MANAGEMENT STATUS:                      5B
DATA POFF read request
Physical address:         13       137776414B
Physical segment:                             8D
WR:                         13771B
ACCP status:                62750B
BADAP:                        140B
```

Page 115, the same fault on the error device:

```
ND-500/5000 trap number: 51B at: 1000000031B ND-500/5000 Hardware fault
```

So the two numbers `1` and `31B` are the two parts of `1000000031B`:

> full address = first number * `1000000000B` + second number

`1000000000B` = `0x08000000` = one segment. The first number is the **segment**, the second the **byte offset** in it. `1 10533B` is address `1000010533B`. The example on page 109, a page fault in the swapper, has the same form: `At program address:  1  2242B`.

## 2. Fields that are zero `[V]`

Page 115:

> "if a memory error occurs during the final read/write access, the MMS status will not have
> been locked, or the Logical address or WR register."

So after a fault in the last access, and not in a table look-up of the memory management, zeros in logical address, memory management status and WR are normal.

"DATA POFF read request" is a data read with paging off. `DMOF` is not the only way to get one: `RPHS` (read from physical segment) is another.

## 3. P and P1 `[V]`

The address in the report is the register `P`. It need not be the address of the instruction that failed. The manual gives this procedure after a fatal trap in the swapper (chapter 6, step 2):

```
N500: ATTACH-PROCESS 0
N500: LOOK-AT-REGISTER P
P  : XXXXXXXXXX
P1 : XXXXXXXXXX:<Failing instruction>
N500: EXIT
```

`P1` holds the address of the failing instruction; the report does not print it.

**For an emulator:** keep `P1` as a register of its own, set at every trap to the address of the instruction that trapped, and apart from the `P` from which the program is started again after a page fault.

---

## 4. The code that prints the report `[V]`

The report is printed by the ND-500 monitor, not by SINTRAN: the text `At program address` is in bank 2 of `nd-500-mon-j04` and in no segment of SINTRAN III L. SINTRAN prints its own line, such as `PROTECT VIOLATION`, just before.

| Address | What |
|---|---|
| `132304` | `STA ,B -146`: sets the address of the field array to (B - 104B) + 200; the only place that writes `B-146` |
| `132637` | the only call of the report routine: array address and count 8, and three more parameters of 3 words |
| `151521`-`154404` | the report routine, about 1700 words |
| `154251`-`154365` | prints the numbers |
| `147211` | prints a part of a text; called 25 times, all from `151156`-`154363` |

**Text output, `147211`:** the caller gives word address, first byte and last byte in three words (`STF ,X 6`).

```
147211  entry (JPL -> 177300 ENTER)
147214  LDA ,B -171 / STA ,B -167     first byte
147216  LDA ,B -170 / STA ,B -165     last byte
147224  LDX ,B -167                   loop:
147225  LDT ,B -172                     T := word address of the text
147226  LBYT                            A := byte
147230  SAT 1                           T := 1  (output device)
147232  MON 2                           OutByte
147233  MON 65                          error -> QERMS
147235  X+1 -> B-167
147240  SKP IF DX EQL ST / JMP 147224   until the end
```

**Numbers, `154251`:** eight fields, each printed as six octal digits.

```
154261  LDX ,B -155                  field number
154262  LDA I ,B ,X -150             field from the array
154263  SAD SHR 20                   take the high half
154265  SAA 5 / STA ,B -153          digit counter = 5 (six digits)
154267  loop:  LDD ,B -130
154272    LDD 100 / RAND             mask
154303    SBYT                       put one digit in the buffer at B-126
154305    SAD SHR 3                  next octal digit
154324    counter-1, repeat until 0
154330  SAA 5 / SWAP / LDT ,B -126   the text (buffer, 0, 5)
154335  JPL -> 154371 = 147211       print the six digits
154346  LDX ,B -155 / X+1
154351  SAT 7 / SKP IF DX EQL ST     until eight fields are done
```

## 5. Not known

- Which of the eight fields is the program address, and where the array is filled. `132461` reads word 8 of the array, one after the printed ones. `132457` calls `123515`, which counts from `B-167` and `B-170` and goes to a MON 60B thunk at `123556`; but the branch `JAZ` at `132440` stands
  before it, and whether `132451`-`132466` is run for a trap was not settled.

A case where the printed address was not the start of an instruction, and why: [5SWAP-TRAP-ROOT-CAUSE-RPHS-OPERAND-ENCODING-2026-08-03.md](5SWAP-TRAP-ROOT-CAUSE-RPHS-OPERAND-ENCODING-2026-08-03.md).
