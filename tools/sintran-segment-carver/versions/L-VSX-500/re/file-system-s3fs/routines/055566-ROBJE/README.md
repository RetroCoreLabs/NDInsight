# ROBJE 055566B - read an object entry into the object buffer

S3FS (segment 006, L07), 055566B-055747B. `FOBJB` 055563B is two words that give X = 007635B,
the resident object buffer.

In: T = directory, A = block, D = object index (user*256 + entry). Out (+1): X = the object
buffer, with the 32-word entry at buffer+26B (entry word n = buffer word 26B+n). The buffer stays
locked (`XLOCK` of word 0); `ROBJB` / `WOBJE` let it go (by their use; not read).

| Buffer word | Holds | Where read |
|---|---|---|
| 0 | lock | 055575B |
| 1 | directory held (-1 none) | 055577B-055604B, 055711B |
| 2-3 | block and index held | 055613B-055620B, 055713B |
| 4-5 | first object-file page of the (block, user) group held | 055624B-055640B |
| 6-25B | its 8 page addresses, filled by `RINDX` | 055645B-055651B, 055653B-055661B |
| 26B-65B | the entry | 055677B-055702B |

Steps: same directory, block and index as held: done. Else page K = ((block,index) >> 8) << 3
= block*2048 + user*8 (055607B-055611B). If K differs from words 4-5: store it, `GDDRT` field
15B (the object-file pointer), `RINDX` with X = buffer+4 (fills words 6-25B). The page address is
word pair 6 + 2*((index >> 5) AND 7); 0 means "no page": entry word 0 := 0 (a free entry).
Else `RBLOC` the page, copy 32 words from (index AND 37B)*32 to buffer+26B, `RELBU`.

So **entry e of user u in block b is object-file page b*2048 + u*8 + e/32, word (e AND 37B)*32**.
An entry whose page does not exist reads as free.

NOT VALIDATED: what `RINDX` does inside (it is passed the object-file pointer from `GDDRT` and
gives 8 page addresses, like `FINDX`).
