# Routines of the ND-500 swapper behind the swap-in functions, in detail

What a number of routines of `SWAPPER-K01` do with the page tables, the segment descriptors and the lists of free frames, instruction by instruction where it matters. They are used by function 5 (`MSWIN`, swap-in) and its neighbours. The overview of the swapper is in
[swapper/swapper-k01-deep-analysis.md](swapper/swapper-k01-deep-analysis.md), function 5 itself in [CARVE-ANSWER-N5SWAP-FN5-SWAP-IN-2026-08-17.md](CARVE-ANSWER-N5SWAP-FN5-SWAP-IN-2026-08-17.md).

**Where it comes from.** The listing `swapper/swapper-k01-pseg.asm` (line numbers are of that file) and the bytes of `swapper/SWAPPER-K01.PSEG` and `SWAPPER-K01.DSEG`. All is read in the code unless a line says otherwise. Addresses are octal; `[0o224370]` is a word in the data segment at that offset.

---

## 1. Short names used here

| Name | What |
|---|---|
| 1422 (slot, page) | reads the page-table entry of a page of a segment slot |
| 1755 (slot, page, value) | writes it |
| 1165 | walks a two-level page table |
| 34517 | takes a frame out of a list |
| seg6 | table in segment 6, 8 bytes for each frame: bytes 0-1 = link to the next frame, bytes 2-3 = the slot or record that owns it |
| slot descriptor | 16 bits: state in bits 14-15, base (a page number) in bits 0-13 |
| `[0o224370]`, `[0o436604]` | heads of two lists of frames |

**State of a slot descriptor:** 0 = the base is the page itself; 1 = the base is the page that holds the page table; 2 = the base is the page that holds a directory of page tables. 1422 and 1755 act on it.

## 2. 34517: take a frame out of a list (lines 4826-4885)

- `b.34` := the head cell that is passed (line 4849). Walk at 34646: `h1 := @b.34`; next at 34711-34730: `b.34` := address of seg6[link*8].
- Unlink at 34734-34752: the link of the found frame goes into the cell before it. 34772-35006 then set the frame's own link to zero.
- 34646-34700 test for zero **before** the compare. An empty list, or a frame that is not in it, ends with announce code 21B (loaded at line 4850). Frame 0 can never be found.
- The compare is on the half word as it is (`374 034 106 h1 comp b.30` at 34704). When the sweep in 72767 calls it (lines 9728-9731), the page-table entry is passed with all 16 bits, while a slot descriptor keeps only 14.

1000027120 (lines 3878-3897) returns at once when word 32 of the record is zero; it announces nothing.

## 3. 2762: put a frame in the list of a record (lines 475-494)

- `h3 := r.136; h3 =: r2.(0)`: link of the frame := old head of the record.
- `h4 =: r.136`: head of the record := the frame.
- `h1 := r.124; h1 =: r2.(2)`: bytes 2-3 := the number of the record.
- Then 2675: `record.6` += 1; announce code 50B only when the sum becomes 177777B.

## 4. 65112: page 100 (lines 8721-8769)

1. The page is 100: `w1 laddr $1000620000+; and $777777777; udiv $4000` (0x32000 / 0x800).
2. 1422 reads entry 100 of slot 1 and the value goes to `b.24`; at 65222 1755 writes the same value back.
3. Slot 4 gets the descriptor {state 1, base = low 14 bits of that entry}: `h1 putbf r.0,$16,$2` with 1 and `h1 putbf r.0,$0,$16` with the entry (8742-8762).

## 5. 66411: build a slot with a two-level page table (lines 8916-9055)

A is the slot with the source pages (slot 1), B the slot that is built.

| Step | Address | What |
|---|---|---|
| 1 | 66517 | state of B := 0 |
| 2 | 66603-66651 | `b.74` := entry 102 of A; 1755(B, 0, that value), which in state 0 sets the **base** of B := D |
| 3 | 66652 | state of B := 1 |
| 4 | 66736-67022 | three times: 1755(B, k, entry 103+k of A); in state 1 this writes page D: directory[0..2] := T0, T1, T2 |
| 5 | 67024 | state of B := 2 |
| 6 | 67111-67147 | entries 102-105 of A := their own page numbers |
| 7 | 67151-67236 | for each page i: 1755(B, i, entry pA+i of A), through 1165: directory[i>>10], then the entry at T * 2048 + 2*(i & 1777B) |
| 8 | 67240-67303 | entries pA.. of A := their own page numbers |
| 9 | 67305 | size := (b.34+1)*256, and the header is moved |

So pages 102-105 of slot A hold the directory page and the three page-table pages. What the descriptor of B held before is lost in step 2.

The state is set with `putbf` at bit 14, 2 bits wide, or in a word at bit 30 (`putbf $36,$2`).

## 6. 1165: the two-level walk (lines 173-231)

- Index in the directory = page >> 10 (`w shl r1,$66`), `and $77`, times 2; address = `b.24` * 2048 + index; a half word read with data paging off.
- **Entry zero:** 1000033313 is called (at 1326) to get a new frame. The frame is marked type 3 in seg6 (`putbf r.4,$26,$3`) and written into the directory.
- **Entry not zero:** it is the page of the page table; the caller reads the entry at that page * 2048 + 2 * (page & 1777B).

1000033313 goes to 1000032100 (line 4396), which reads fields +6 and +10 of the record at `0o700000` + slot * 144B. With zeros there it goes on to refill the pool and announces 15B after two rounds (32202-32236). This part was not read to its end.

1165 is used in 66411 (step 7) and three times in 70054.

## 7. 70054: make the table smaller when it can (lines 9165-9323)

1. Reads the first entry of each third of the table, pages k * 2000B for k = 2, 1, 0 (with `[0o436564]` = 1), and counts down from the highest that is not zero; the result is in `b.44`.
2. `b.44` > 2 -> 71205: nothing is done.
3. Otherwise (70220-70557) the page-table pages that are not used are taken out of the list `[0o224370]` and put on `[0o436604]`. For each the state of the slot is set to 1, the directory entry read, and the state set back to 2.
4. `b.44` = 1 (70570-71204): only T0 is in use. Base := T0, state := 1, and the directory page D goes on `[0o436604]` as well.

`[0o436564]` = 1 is set from word 8 = 0, through 66175.

## 8. 75410: give the frames back

While `[0o436604]` is not zero: each frame goes back to the list `[0o224370]` and is entered in slot 1 as the next page, from the page number in `[0o246410]`, which is counted up. Then the new data pages, (number + 1) * 2048 bytes, are released to the heap.

## 9. 72767: the sweep (from line 9600)

- Phase 1: the entries of slot 1 that are not zero, and the bases of the slots, are taken out of the list `[0o224370]`.
- Phase 2, state 1: the entries of the page table, then its base; the field at bit 26 in seg6 := 2, seg6[base] bytes 2-3 := the record, and a push. Then `w1 comp $2; if >< go $530` at 74655 goes to the return at 75407; a last sweep of 1024 entries is made only in state 2.
- State 0: 73442 writes the slot in seg6[base] bytes 2-3.

## 10. 71273: the page list in the message (lines 9423-9480)

- Record n is 4 bytes at message buffer + 40B + 4n: **type** = the byte at +1 (& 7), **number of pages** = the half word at +2.
- The first loop changes the type with a byte table in the data segment at `0x24014` (`w1 := [0o440024+bi4]; putbf r2.(0),$20,$3`). The bytes in the file are `00 00 00 00 00 00 00 03 00 00 00 03 ...`; type 4 becomes 3, and no type comes out as 4-7.
- The second loop works on a copy in which the count of record 0 is one less (72145-72170).
- After each record 72614-72643 write the first frame of the record into the list: seg6[frame] link := old head, `[0o224370]` := `b.30`. This is done even when the count was 1.
- 71523 sets `[0o224366]` := 177777B.

## 11. 4050: take a frame from somebody else (lines 4056-4147)

The last way to get a frame: from the top of the table of records, down to the limit in `[0o224366]` (compared without sign), then 1000035012 -> 27204 / 34517. When nothing is found it returns with an error: `retk` with `w1 = 2121B` (loaded at 4143). The same code is used at 32465. 2121B is a return code, not an announce code.

## 12. The heap

- 4007 (lines 648-660) rounds a size: 0 -> 8, otherwise ceil(x/64)*8.
- 5371 takes memory: it rounds the size it is given (at 5410), so 112 becomes 16.
- 4256 gives memory back: it multiplies the number of bytes by 8 and rounds (4266-4274), puts the block in the list in order of address, and joins it with its neighbours on both sides.
- A block that is too large is split (6013-6052), and about size/4 words are set to zero (6062-6117). Where exactly these zeros go was not settled.
- The free list starts at `[0o246400]`: word at +0 = next block, word at +4 = size.
- 26741 (lines 3840-3877) looks through the lists `[0o224554+]` in the order given by `[0o437570+]` and returns 0 when all are empty.
