# MON 233B (octal) - SetTemporaryFile (STEFI)

Rebuilt 2026-12-13 on the byte-verified dispatch model (see `../317B-ExecuteCommand/README.md` and
`SINTRAN/CARVING-HANDOFF.md` section 3a). All addresses and values octal. Image: `006-S3FS` (load 026000,
symbols `FILSYS-SYMBOLS`, L07). Tags: **[V]** read in the bytes, **[S]** symbol name, **[M]** measured on
lane 2, **[OPEN]** not read.

The earlier text of this folder described `SETTF` (106043) as the 233B worker and a "fall-through GOTAB"
bridge. Both were wrong: `SETTF` is the entry that MON 275B SetTerminalName uses (MCTAB[275B]). The files
`233B-SetTemporaryFile.ASM` and `.pseudo.c` beside this README still show the SETTF path, which belongs to 275B; a correction
at the top of each says so.

## 1. Dispatch [V]

```
MON 233B -> ENT14 -> GOTAB[233B] = MFELL -> CALLP -> MCTAB[233B] = 106052 STEFI
```

`dd if=../../../segments/044-S3IDPIT.bin bs=1 skip=2134 count=2 | od -An -tx1` -> `8c 2a` = 106052.

## 2. The chain in 006-S3FS [V]

| Address | What | Evidence |
|---|---|---|
| 106052 `STEFI` | `BSET ONE SSM`, `BSET ONE SSK`, `JMP 106065` | dd skip=49236: `174270 174220 124011` |
| 106065-106107 | SSM=1, SSK=1 -> mode 3, stored at B+123 | `SAA 3` at 106076 |
| 106110-106115 | `JPL I` -> `USCPS` 031075 [S] with A = B+21, T = 203, X = B+0; error -> status at B+2 | link cell 106202 |
| 106160-106164 | mode 3 -> `JPL I` link 106207 = **120236 `MSTMP`** [S] | link cell 106207 = 120236 |
| 120236 `MSTMP` | `BSET ONE SSK`, `BSET ZRO SSM`, join 120246 | |

The body at 120246 is shared by four entries: `MSTRM` 120233, `MSTMP` 120236, `STERF` 120241, `STMPF`
120244 [S]. Two of them (one from MON 275B via `SETTF`) make a TERMINAL file, two a TEMPORARY file. Which
side a call takes is held at B+110 (0 = terminal file, not 0 = temporary file), read from the two writes
below. How SSK/SSM become B+110 (`RADD CLD 0 DA`, `SHA LIN 2`, `STA ,B 110`, `BSET BAC 0 DA`) was not
decoded bit by bit [OPEN]; the four entry names say which is which.

### The shared body, 120246-120440 [V]

Link cells 120442-120467 resolved with `SYMBOL-1-LIST` / `FILSYS-SYMBOLS` [S]:

1. `SPUSH` (frame). Bit 1 of the entry bits set -> `TUSSY` 053047 first.
2. The file name: from a MON call (bit 0 set) `FLPAR` 046231 reads the caller's string (A = caller's A
   as the D word), else `CLPAR` 044777 takes it from the command line; both with the default type
   `DFNAM` 043465 (`:DATA` per the manual), the name into B+6, T = 203.
3. `CPTYP` 030205 with A = 010000 (temporary) or 007772 (terminal); then `REMCH` 061451, and for the
   path at 120314 `FILUS` 020274 with X = 32 or 40.
4. `GCFIL` 064670, then `GFIAC` 057771 (the file's access); its answer with bit 4 set -> **error 70B**
   (56, no directory access) [V] `SAA 70` at 120360.
5. `ROBJE` 055566 reads the object entry; X then points so that X+44 is the entry's **word 14 (the
   file type flags, bytes 28-29)** and X+45 its **word 15 (the device number)** [V for the offsets;
   that X+30 is the start of the entry is read from these two uses and the ndmonlib/RetroIO byte layout,
   not from `ROBJE`'s own code - OPEN].
6. Word 14 shifted left 4 not 0 (any of bits 0-11 set) -> `ROBJB` 056307 and **error 103B** (67, FILE
   TYPE ALREADY DEFINED in ND-60.128.5 error table) [V] 120366-120373.
7. **Temporary file: word 14 := word 14 OR 000410 (bit 8 and bit 3, bit 3 = indexed)** [V] 120376-120401
   (`BSET ONE 100 DA` bit 8, `BSET ONE 30 DA` bit 3; dd skip=59708+ gives `046044 174305 174235 006044`).
   Terminal file: word 14 bit 0 set and word 15 := 1 [V] 120403-120407.
8. `WOBJE` 055750 writes the entry back. While B+116 is not B+112, `GNEXV` 057567 takes the next version
   and the loop goes again from 120351 [V]; what B+112 and B+116 hold (whether all versions are marked)
   is [OPEN].
9. Skip return (`MIN ,B 4`), `UNLOC` 010506, `SPOP` 003776.

So the mark is **bit 8 of the file type word**, set together with the indexed bit, and only on a file
whose type word has none of bits 0-11 set. A file that has pages has its indexed bit (3) set, which is
why the manual says the file must not have been written to.

## 3. When are the contents deleted?

The manual (ND-60.128.5, SET-TEMPORARY-FILE): at the close after an open for read; the object entry
stays. Where the close tests bit 8 (`CLOFI` 103355 -> `FCLOS` 067612 ...) was not read [OPEN]. What lane 2
does: nd-lang `docs/measurements/set-temporary-file-lane2-2026-12-13.md` [M].

## 4. Not read

- The SSK/SSM -> B+110 bit steps (see section 2).
- `USCPS`, `CPTYP`, `REMCH`, `FILUS`, `GCFIL`, `GFIAC`, `ROBJE` bodies.
- The version loop's limits (B+112, B+116).
- The close path that deletes the pages.
