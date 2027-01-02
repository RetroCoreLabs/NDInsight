# The operand of RPHS and WPHS, and the trap that a wrong decode gives

`RPHS` (read from physical segment, `0xFFF5`) and `WPHS` (write to physical segment, `0xFFF4`) of the ND-500 have one **ordinary operand**, the domain number: an address code followed by what that code needs. They do not take four bytes in the instruction. The swapper
uses `RPHS` in two places, and a CPU that decodes it wrong stops there with a protect violation at program address `1 10533B`.

**Where it comes from.** The bytes of the swapper, `swapper/SWAPPER-K01.PSEG` (start address 1000000000B) and `swapper/SWAPPER-K01.DSEG`; the manual ND-05.009.4 section 16.31; the files of LINKAGE-LOAD-H02. What was seen only in runs of an emulator is marked *emulator*.

---

## 1. The bytes

```
1000010521:  015 107                            w2 :=  b.34
1000010523:  017 105                            w4 :=  b.24
1000010525:  377 365 | 304 | 010 001 115 054    rphs   <abs 0o1000246454>
1000010534:  300 057                            go     $57
```

- `377 365` = the instruction code `0xFFF5` = `RPHS` (octal `177765B`), 2 bytes.
- `304` = the **address code**, 1 byte: a 32-bit absolute address follows.
- `010 001 115 054` = the address `0x08014D2C`, 4 bytes.

Together **7 bytes**, `10525B` to `10533B`. The next instruction starts at `10534B`. The word at 1000246454B holds 1 in the file `SWAPPER-K01.DSEG`.

The other `RPHS` is at 1000010316B, with the same operand. There is no `WPHS` in the swapper.

Both have the same lines before them; only the number of bytes is different:

```
1000010300: w3 := b.30        1000010507: w3 := b.30
1000010302: w3 * $400         1000010511: w3 * $400
1000010306: w1 := $400        1000010515: w1 := $200
1000010312: w2 := b.34        1000010521: w2 := b.34
1000010314: w4 := b.24        1000010523: w4 := b.24
1000010316: rphs              1000010525: rphs
```

So `I1` = number of bytes, `I2` = address in the domain (`b.34`), `I3` = address in the physical segment (`b.30` * 400B), `I4` = physical segment number (`b.24`).

## 2. Why 304 means "32-bit absolute address follows"

An instruction a little before, in the same routine, has the same address code:

```
1000010477:  104 304 010 002 075 154            w test $1000436554
```

The four bytes after the code are `0x08023D6C` = 1000436554B, a word in the data segment of the swapper.

Other address codes in the same routine: the top 2 bits give the kind, the low 6 bits a displacement in words. `105` = `b.24` (5 words = 20 bytes = 24B), `107` = `b.34`, `205` = `r.24`, `316` = a 16-bit constant follows, `317` = a 32-bit constant follows.

The manual writes the operand of `RPHS` as `<domain number/r/W>` (ND-05.009.4 section 16.31): a word that is fetched. The bytes read as a constant would give `0xC408014D`, which is no domain number.

## 3. How a wrong decode shows

| Decode | Bytes used | Goes on at | Result |
|---|---|---|---|
| address code not followed up | 3 (`377 365 304`) | `10530B` | the listing `swapper/swapper-k01-pseg.asm` has this: it prints `rphs $1777777777777777777704` and then two instructions, `h1 := $1` and `w set1 $54`, that do not exist |
| operand taken as four bytes in the instruction | 6 | `10533B` | inside the operand; the next byte is taken as an instruction |
| right | 7 | `10534B` | `go $57` |

With the second decode SINTRAN reports `PROTECT VIOLATION` with `At program address: 1 10533B`, whatever domain is started *(emulator)*. With the right decode the swapper goes on and starts the domain *(emulator; the same run with only this changed)*.

A trap address that is not the start of an instruction can also mean that the instruction before it was decoded with a wrong length.

---

## 4. The function codes the swapper uses in MON 377B

The swapper calls SINTRAN with `MON 377B` (`N5SWAP`); the call address is `0xF80000FF`: segment 31 and call number 377B. For example the call that starts a domain:

```
1000101077: 303 370 000 000 377 004 304 010 001 052 050 304 010 002 100 260 ...
  call $F80000FF,$4,$1000225050,$1000440260,$1000440264,b.24
```

The first argument points into a table of six words in the data segment. The values are the codes that `SWPDECODER` in SINTRAN knows:

| Address | Offset in `SWAPPER-K01.DSEG` | Value | Function | Calls in the program segment |
|---|---|---|---|---|
| 1000225040B | `0x12A20` | `0x427` | not one of these codes; not known | 1 |
| 1000225044B | `0x12A24` | 2 | `LSWPAGE` | 8 |
| 1000225050B | `0x12A28` | 1 | `LNEWSWAP` | 1 |
| 1000225054B | `0x12A2C` | 4 | `LALLOPAGE` | 1 |
| 1000225060B | `0x12A30` | 5 | `LDATREADY` | 1 |
| 1000225064B | `0x12A34` | 6 | `LCLTSB` | 3 |

Code 3, `LPRSUSPEND`, is not in the table.

## 5. The start of a loaded domain

After its `LNEWSWAP` call the swapper goes to the start address of the domain. For `LINKAGE-LOAD-H02` that is `0xB0000DD1`, segment 22. The file `LINKAGE-LOAD-H02:PSEG` (on `210319H02-XX-01D.img`) has there, at offset `0xDD1`:

```
DC B0 00 26 E4 CF 00 00 00 1C CE 20 00 ...
```

`DC` = 334B = `init`, the instruction at the entry of an ND-500 domain. The swapper itself also starts with it (1000000004B), and so does `LINKER-B01` (`B0013B41: DC B0 00 1A BC ...`).

`LINKAGE-LOAD-H02:PSEG` is a plain program segment: the offset in the file is the address in the segment. In `LINKER-B01.DOM` it is the address minus `0xB0000000` plus `0x1000`.

See also [PSPHS-PHYSICAL-SEGMENT-TABLES-CARVED-2026-08-03.md](PSPHS-PHYSICAL-SEGMENT-TABLES-CARVED-2026-08-03.md) and [TRAP-PRINTER-HUNT-2026-08-03.md](TRAP-PRINTER-HUNT-2026-08-03.md) (the trap report, P and P1).
