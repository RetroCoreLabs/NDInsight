# 50B OpenFile: how the file number is chosen, and when a closed number comes back (L07)

Carve 2026-12-25. [V] read in the bytes, [I] inferred, NOT VALIDATED where said.
Two tables are involved: the ND-100 open-file table, which every 50B uses, and the ND-500 file-number
table, which only the ND-500 monitor call 50B uses on top of it.

Listings: S3FS (segment 006, base 026000) `../../006-S3FS.dis`; the ND-500 monitor segment S3SM5
(segment 030, base 040000) `../../030-S3SM5.dis`. Symbols from `SYMBOL-1-LIST` and `N500-SYMBOLS` (L07).

## 1. The ND-100 number (MON 50 from an ND-100 program, and inside every ND-500 50B)

Path [V]: MON 50 -> OPFIL 103034 -> OLDOP 103037 -> FOPEN 067432 (pointer 103341) -> FCON 067002 (pointer 067565).

FOPEN 067432-067571 [V]:
- The table is OPTAB 147515 to ENDOP 147715: 64 two-word slots, numbers 100B to 177B.
- The number starts at 100B. FOPEN walks up the table and takes the **first slot whose two words are both 0**
  (067440-067456).
- Every slot used: **error 122B** (067452).
- The chosen number goes to FCON in D. FCON checks it against 100B up to 100B + DV100 (147514), else error 127B.
  A slot that is not empty is error 130B (FCON 067251-067311).
- After a good open, if the open-file block's word 6 has bit 2 set, the file is moved to slot **120B** if that slot
  is empty, else to **121B** if that one is empty (067476-067551). Word 6 is the file-type flags, and bit 2 is
  spooling in ndfs-c's names; see `../../file-system-s3fs/routines/067002-FCON/README.md`. OPSPO = 147555 is
  slot 120B. If neither is empty, the file keeps its first number.
- The number comes back in A.

Close [V]: FCLOS 067612 -> FCL1 067772 zeroes both slot words at 070013-070014. That happens early in the close,
before the rest of the work. There is one branch around it (070003-070011: block word 7 bit 15, with ,B1 not -1)
that I have not followed.
[I] So a closed number is free at once, and the next open takes it again if it is the lowest free one.

[I] Whose table: OPTAB lies in the system segment's data area. PH-P2-OPPSTART.NPL 047357-047420 reads in "RT's
system segment" and clears it from DV100+1 on. Whether background programs have one table per terminal, and which
table an ND-500 process uses, is NOT VALIDATED.

## 2. The ND-500 number (ND-500 monitor call 50B)

ND-500 call table MCADD (S3SM5 040066), entry 50B = 110066 (OPEN) [V]. It reads the call's parameters from ,X 100
and on: ,X 100-101 is the double word in which the caller gives a file number, or 0. A nonzero high word goes to
065552 (MILFN) [V]. The low word is kept in ,B -76 as the asked-for number n [V, through the code below].
Then 5MOPE 102610 sets kind 1 (MDOPE 102602 is kind 2 for 220B, MSCRO 102574 is kind 3 for 235B) [V].

Checks before the open, common code 102622-102740 [V]:
- n negative: **error 127B**.
- n not 0, and FCONV 101110 finds n in use: **error 130B**. FCONV looks in FOPTA 173456 (one word per number 0-177B)
  and, for numbers from 200B up, in the three-word entries of EXFOP 173656-174016.
- n below 200B and FSGTA 173216 + n not 0: **error 130B**.

The open itself [V]: the ND-100 MON 50 (103027; MON 220 for kind 2, MON 235 for kind 3), with A = the name and
T = the mode. Its answer m (the ND-100 number from section 1) is kept in ,B -177.

The number given to the ND-500 program [V] (103046-103120):
- **n not 0: n is used** (103047 jumps past the search).
- **n = 0:** if FCONV says m is free in the ND-500 table, **the ND-500 number is m**, the same as the ND-100 number
  (103051-103054, then 103104-103105).
  Otherwise the lowest free number from **130B to 177B** is used (103055-103070).
  None free: the path at 103071-103103 (a message routine at 062205, then A = 001000 and out).
  The meaning of 001000 there is NOT VALIDATED.
- The number goes back to the caller only when n was 0 (OPEN 110237-110244: RETAP 066246 with T = 1) [V]. That the
  T = 1 means the file-number parameter is [I].

Close [V]: CLEEF 101354 clears FOPTA + n (101367 / 101374 / 101376) and FSGTA + n (101400, pointer 101443 =
173216), or for n from 200B the EXFOP entry (101412-101425). [I] So a closed ND-500 number is free at once as well.

## What this predicts [I]

- An ND-500 program's first open with 0 gets the same number as the ND-100 open, which is the lowest free from
  100B. With nothing else open that is 100B; with 100B taken, 101B. The linker log (#69 got 101B) fits this.
- An open with a number given (linker #74, 117B) keeps that number, unless it is in use (130B) or negative (127B).
- Close, then open: the same number again.

NOT VALIDATED: who fills FOPTA + n and what it holds (SFOPE 101735 / DIRFT 101030 are called after the open,
103121-103134; not read); the 120B/121B move on lane 2; whether an ND-500 process and its terminal share one
ND-100 table.
