# ALPAG 050627B / XRLPA 050632B / RLPAG 050635B - one page used or free in the bit file

S3FS (segment 006, L07), one body 050637B-051024B. Pseudo code: `RLPAG.pseudo.c`.

## What it does

Sets or clears the bit-file bit of ONE disc page. It does not search; the caller names the page.

- Doors: `ALPAG` marks the page used. `XRLPA` marks it free. `RLPAG` marks it free and, if bit 3
  of the resident cell `EXSEC` (004266B, SYMBOL-1-LIST) is set, first writes a page of zeros over
  it (`GDEVB`, `SETBL` 1024 words, `WBLOC`).
- The page must be below the disc size from `GSIZE` and have the top two bits of its high word
  clear, else error 100B.
- Bit file addressing: page p is bit (p AND 17B) of bit-file word p/16. The bit is set with a
  `BSTA <bit> DT` instruction built in A (176206B + bit*8) and run with `EXR`, so bit 0 is the
  least significant bit of the word. This is ND's bit numbering.
- The bit file is reached through a per-directory buffer from `FBFBU` that holds 16 bit-file words
  (256 pages): word 1 = which 16-word group it holds (-1 = none), word 2 = the lock, words 4-23B =
  the 16 words. `RBFBL` reads a group, `WBFBL` writes the old group back (and reads the new one,
  NOT VALIDATED until WBFBL is read).
- It does not test the old value of the bit: marking a used page used, or a free page free, is
  not caught here.
- It does not change any free-page counter.
- After the change it calls `CL1DB` with the page (drops a cached copy of it, by its name; NOT
  VALIDATED).

## Callers (from the index)
`ALPAG`: `ALNVE`, `CRDIR`, `CRNVE`, `DEPO`, `EXFIL`, `RETDI`. `RLPAG`: `DELPG`, `DLOBJ`, `DLPAG`,
`GPADR`, `MASKE`, `WOBJE`, `WUSER`.

## NOT VALIDATED
- What `EXSEC` bit 3 is (a "clear freed pages" option by the look of it), and who sets it.
- `GSIZE`, `GDEVB`, `WBLOC`, `FBFBU`, `RBFBL`, `WBFBL`, `CL1DB` inside.
