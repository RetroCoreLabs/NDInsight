# Error in the listing `swapper-k01-pseg.asm`: the length of `loopi`

The listing gives `loopi` a wrong length, so the instructions shown after any `loopi` may be wrong until the listing gets back in step with the code. This page shows the error at one place and the right reading.

## The error

At `1000077760` the listing shows:

```
1000077760: 374 337 106 316 000 376 354 030 105 014     w loopi  b.30,$376,$1777777777775406042414
1000077772: 242 030                                     w3 or    $30
```

That is 10 bytes, with the next instruction at `1000077772`. The instruction has **7 bytes**, and the next one is at `1000077767`.

## Evidence

1. **The manual.** `374 337` = 0xFCDF is `H LOOPI:B`, the form with a byte displacement (`Reference-Manuals/ND-05.009.4 EN ND-500 Reference Manual.md`, LOOPI table from line 7437):

   ```
   | H LOOPI:B  | halfword loop increment | OFCDFH | 176337B |
   | H LOOPI:H  | halfword loop increment | OFD1FH | 176437B |
   ```

   LOOPI has only the forms `:B` and `:H`; GO also has `:W`. A displacement of four bytes is not possible.
2. **The displacement.** It "is signed, and is the distance from the first byte of the current instruction to the first byte of the addressed instruction" (section 8.13, line 3846). Byte `354` = 0xEC = -20, and `0o77760` - 20 = `0o77734`.
3. **The running swapper** on the RetroCore emulator jumps to `0x08007FDC` = `0o77734`.

## The right reading

```
374 337      opcode 0xFCDF  H LOOPI:B
106          operand 1, index: b.30            (1 byte)
316 000 376  operand 2, limit: constant 376B   (3 bytes)
354          displacement -20 -> 0o77734       (1 byte)
                                               = 7 bytes
```

The code goes on at `0o77767`:

```
0o77767  030 105   r:= b.24
0o77771  014 242   w1 := r.210
0o77773  030 102   r:= b.10
0o77775  040 205   w1 =: r.24
0o77777  303 ...   call
```

`w3 or $30`, `by test $40` and `bi2 clr` in the listing before the call are not in the program. At `0o77777` the listing is right again, and everything before the `loopi` is right.

## Rule for a disassembler

LOOP, LOOPI and LOOPD: the `:B` forms have a 1-byte displacement, the `:H` forms 2 bytes.
