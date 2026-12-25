# 244B index 0 (PACK-ONE): real SINTRAN's entry against sintranx's, for OEA-AREAS-A00's empty list

## What the worker returns [V bytes, L07 S3FS]

The GDIEN read path does not build the entry. It copies it:
- 107211-107222: GDIRA (030225) finds the directory's in-memory entry, with T = 25B words.
- 107250-107261: the worker copies those 21 words straight into the caller's buffer.
- The flag in A comes from two bits of a word read at 107264-107277: A=1 or 3.

So the buffer holds exactly SINTRAN's own directory-table entry.

## The two entries

- **Real SINTRAN (lane 2):** nd-lang probe MONWE row e, in new-planc
  docs/measurements/nd100-calling-forms-batch4-2026-12-09.md.
- **sintranx (m8):** the OEA log in ~/app-keep/sys-nxt15-m8, call #151.

| Word | Lane 2 | sintranx m8 |
|---|---|---|
| 0 | 150004 | 0 |
| 1 | 001100 | 0 |
| 2 | 000000 | 0 |
| 3 | 002500 | 0 |
| 4 | 000000 | 0 |
| 5-9 | PACK-ONE' | PACK-ONE' |
| 10-12 | 0 0 0 | 0 0 0 |
| 13 | 040000 | 0 |
| 14 | 044374 | 0 |
| 15 | 040000 | 0 |
| 16 | 044376 | 0 |
| 17 | 000000 | 0 |
| 18 | 044044 | 0 |
| 19 | 000000 | 000007 |
| 20 | 011572 | 032715 |

The words that differ:
- **0-4:** the words SINTRAN writes when it enters the directory, per ndmonlib's 244B comment.
  Word 0 has bit 15 set [V].
- **13-18:** the object, user and bit-file pointers, as double words.
- **19-20:** these are 0 and 011572 on lane 2. sintranx puts 7 and 032715 there [V]. The meaning
  of 19-20 is [OPEN].

ndmonlib writes 0 into words 0-4 and 13-18 by the owner's decision of 2026-12-09
("table pointers 0"). That is a choice, not a measurement.

## OEA's test [OPEN]

I did not find the code in OEA-AREAS-A00 that accepts or rejects the entry. Its MON calls run
through a run-time routine (EXR SL at 161621, the return at 161622). The program logic that reads
the buffer at 032066 was not traced.

Most likely, by the table [I, not read in OEA]:
- either word 0 (the entered word, bit 15);
- or a pointer in words 13-18;

decides "no areas". Giving lane 2's words 0-4 and 13-18 would test that. A breakpoint on reads of
032066-032112 in OEA under sintranx gives the exact word.

## OEA trace, second try, 2026-12-25 [V bytes, I meaning]

The call site and the reader were not reached by static reading:
- The program bank (file word 400B on) holds no word equal to any buffer address 032066-032112.
  So the code reaches the buffer only through pointers.
- The data bank holds two descriptor-like records that point at 032066:
  - 031460-031464: 000013 032066 000000 000035 000001;
  - 032617-032622: 000012 000011 032066 000012 000011.
  These look like PLANC array or record descriptors for DirEntry [I].
- Nothing in the program bank names 031460 or 032617 directly either. The descriptors are
  reached through the frame (B-relative).

**Still [OPEN]:** the accept word. A read watch on 032066-032112 (or on the descriptors
031460-031464 and 032617-032622) after call #151, under sintranx with the debugger, names the
instruction and the word.
