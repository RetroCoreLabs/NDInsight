# MON 244B (GetDirEntry): the directory entry SINTRAN returns for PACK-ONE, word by word

244B hands the caller a straight copy of SINTRAN's own directory-table entry, 21 words. This page shows one real entry and says
what is known of its words.

## What the worker returns [V bytes, L07 S3FS]

The GDIEN read path does not build the entry. It copies it:
- 107211-107222: GDIRA (030225) finds the directory's in-memory entry, with T = 25B words.
- 107250-107261: the worker copies those 21 words straight into the caller's buffer.
- The flag in A comes from two bits of a word read at 107264-107277: A=1 or 3.

## The entry of PACK-ONE

Seen on SINTRAN III L on the nd100x emulator, directory index 0. Word numbers are decimal, values octal.

| Word | Value | What it is |
|---|---|---|
| 0 | 150004 | written when the directory is entered; bit 15 is set [V] |
| 1 | 001100 | written when the directory is entered |
| 2 | 000000 | written when the directory is entered |
| 3 | 002500 | written when the directory is entered |
| 4 | 000000 | written when the directory is entered |
| 5-9 | PACK-ONE' | the name, ended by an apostrophe |
| 10-12 | 0 0 0 | |
| 13-14 | 040000 044374 | the object-file pointer, a double word |
| 15-16 | 040000 044376 | the user-file pointer, a double word |
| 17-18 | 000000 044044 | the bit-file pointer, a double word |
| 19 | 000000 | not known |
| 20 | 011572 | not known |

An emulator that returns 0 in words 0-4 and 13-18 gives an entry SINTRAN never gives. The program OEA-AREAS-A00 shows an empty list
with such an entry; which word it tests is not known. Its buffer is at 032066-032112, and two records in its data
bank point there (031460-031464: 000013 032066 000000 000035 000001; 032617-032622: 000012 000011 032066 000012
000011), which look like PLANC array or record descriptors [I].
