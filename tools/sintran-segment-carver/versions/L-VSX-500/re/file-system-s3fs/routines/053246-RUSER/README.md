# RUSER 053246B - read a user entry into the user buffer

S3FS (segment 006, L07), span 053246B-053407B. Bytes: `RUSER.ASM`. Pseudo code: `RUSER.pseudo.c`.

## What it does

In: T = directory index, A = user index. Out (success, link+1): X = the user buffer, with the
32-word user entry at buffer+25B. The buffer stays LOCKED on success; `RUSEB` or `WUSER` let it go
(the unlock is only on the error path here, 053361B-053365B).

The buffer (from `FUSEB`) is laid out like this, read in the stores below:

| Word | Holds | Where read |
|---|---|---|
| 0 | lock word, passed to `XLOCK` / `XUNLO` | 053255B, 053363B |
| 1 | directory the buffer holds (-1 = none) | 053257B-053264B, 053351B |
| 2 | user index the buffer holds (-1 = none) | 053265B, 053302B-053307B, 053353B |
| 3-4 | cleared, then filled by `RINDX` (X = buffer+3) | 053272B-053277B |
| 5-24B | 8 double words: disc address of each page of the user file, one per 32 users | 053315B-053321B |
| 25B-64B | copy of the user entry (40B = 32 words) | 053337B-053342B |

Steps: lock the buffer. If it holds another directory: mark both cached numbers -1, call
`GDDRT` (X = 17B), clear words 3-4, call `RINDX` (fills the page addresses). If it holds another
user: user/32 must be at most 7 (8 pages = 256 users), else `ERRFATAL`. Take the page address
word pair 5+2*(user/32). If it is 0: clear word 25B (no entry). Else `RBLOC` the page (T = directory, A = high address word AND 377B), copy the 32 words at (user AND 37B)*32 into buffer+25B with `COPYB`, and
`RELBU` the page. Store directory and user in words 1 and 2.

## Validated in the bytes
All of the above, by address. The constants: 053374B = 3, 053377B = 5, 053400B = 377B, 053402B = 37B,
053403B = 25B, `SAT 40` = 32 words.

## NOT VALIDATED
- What `FUSEB`, `GDDRT` (X = 17B) and `RINDX` do inside. That the 8 page addresses come from the
  user file's index block (the name RINDX suggests it).
- That a 0 page address means "no such user" to the callers.
