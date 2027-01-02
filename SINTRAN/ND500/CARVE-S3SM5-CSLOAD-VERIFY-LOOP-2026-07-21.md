# How 030-S3SM5 loads and checks the ND-500 control store

The routine in the system monitor `030-S3SM5` (SINTRAN III L) that reads the microcode file, writes it word by word through the 3022 interface, and then reads a part back to check it. It is the work behind `> Loading Control Store`.

**Where it comes from.** `tools/sintran-segment-carver/versions/L-VSX-500/segments/030-S3SM5.bin` and the listing `re/030-S3SM5.dis`; interface register names from `SINTRAN/NPL-SOURCE/SYMBOLS/L07/N500-SYMBOLS.SYMB.TXT`; status bits from
[ND500-BUS-INTERFACE-REFERENCE.md](ND500-BUS-INTERFACE-REFERENCE.md) section 4.2. Addresses are octal word addresses, and an address in the listing is the address at run time. `[V]` = read in the code, `[I]` = inferred. The source of this segment is not in the repository.

---

## 1. Steps `[V]`

| Address | What it does |
|---|---|
| 154734 | entry for the whole file: first microword and first block := 0 |
| 154647 | entry for a part: first microword (`[B-200]`) and number of microwords. Each is multiplied by 9 (`SAD 3`, then add) to get a word number |
| 154760-154763 | reads the status register; bit 8 set -> error 2057B |
| 155012 | `MON 50` opens the file |
| 155020 | `MON 62` (RMAX) gets its length; 155024-155043 make the number of blocks of 1024 words in `[B-172]` and the words in the last one in `[B-171]` |
| 155046 | `MON 76` (SETBS): block size 2000B = 1024 words (the constant at 155064) |
| 155120 | `MON 117` (RFILE) reads the first block |
| 155177-155305 | writes the microwords, see section 2 |
| 155216 | `MON 117` reads the next block when all words of the block are used; error 22B is accepted |
| 155211 | no more blocks: go to 155324 |
| 155324-155333 | reads the status register again; bit 8 set -> error |
| 155334-155370 | `MON 74` (SETBT) moves back to byte `[B-200]` * 22B in the file |
| 155375 | `MON 117` reads at most 8 microwords (8 * 9 words) |
| 155361 | calls 152176 with the microword address; this fetches the microwords back from the ND-500 `[I]` |
| 155401-155415 | compares them word by word with the file buffer at 166056; a difference -> error 2103B (155732) |
| 155420 -> 155666 | every error ends here and prints `$Error when loading Control Store.$` |
| 155647 | `MON 43` closes the file |

So a microword is 9 words of 16 bits = 144 bits = 22B (18) bytes, as in the control store of the classic ND-500.

Not the whole control store is compared, only up to 8 microwords in this step.

## 2. Writing one microword `[V]`

The IOX base of the interface is in `[[B-56]-3]`. The registers are those of the 3022:

| Base + | Symbol | Use here |
|---|---|---|
| 2 | `RSTA5` | status |
| 5 | `LCON5` | 44B and 40B round each tag |
| 11B | `LTAG5` | the tag code |
| 13B | `LDAT5` | the data |
| 16B | `UNLC5` | unlock |

1. The routine at 051023 is called with the microword address (`[B-165]`), and the word counter `[B-166]` is set to -9.
2. For each of the nine words: the word goes to `LDAT5` (155247-155255), then the tag codes 1, 10B and 5 are written (155256-155263).
3. Then a number (`[B-167]`, 441B for the first word and 4 less for each next one) goes to `LDAT5` (155264-155267), followed by the tag codes 1, 10B and 7 (155270-155275).
4. After nine words the microword address goes up by one (155304).

The routine at 155310 writes one tag code:

```
155310  T := X              ; IOX base
155311  base+11B := A       ; LTAG5, the tag code
155313  base+5   := 44B     ; LCON5
155316  base+16B := 44B     ; UNLC5
155320  base+5   := 40B     ; LCON5
155323  EXIT
```

The same sequence is at 051116-051137.

## 3. Two things that are easy to misread

- **155233-155246 are not instructions.** They are the addresses and constants that the code round them uses: 057767, 002000, 153154, 153255, 155666 and so on. The words 153154 and 153255 print as `MON 154` (ASSIG) and `MON 255` (PIOCM) in the listing, but they are the start addresses of two
  routines, called at 155115 and 155113. This routine uses no CAMAC or PIOC.
- **`BSKP ONE 100 DA` at 155330 tests bit 8, not the mask 100B.** The operand is the bit number times 10B. Bit 8 of the status is `5POWOF`, "ND-500 power off"; it must be **clear** for the load to go on.

## 4. Status for an emulator

- Bit 8 (`5POWOF`) must be 0 at 154763 and 155330.
- A microword that is written must come back the same when it is read, or the load ends with the error text.
- The step uses ordinary reads of the file, so the file `CONTROL-STORE:DATA` must give its true length to RMAX.
