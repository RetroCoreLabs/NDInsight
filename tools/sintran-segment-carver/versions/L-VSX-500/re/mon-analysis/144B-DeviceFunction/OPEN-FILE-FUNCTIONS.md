# 144B DeviceFunction on an open file: which functions exist, and what function 1 does

Why: COBOL's first WRITE on a SELECT/FD file stops sintranx at 144B. ndmonlib has only
function 0 (read) on an open file measured for the ND-100. The stop seen is from
`~/app-keep/sys-kbig2-m8/PAPPKB-20261225-055505-T36-3.LOG` (m8): call #6, P=017044, A=002342
(the list). List word 0 is 002332, and the word there holds 1: function 1.

[V] = read in the bytes or the source. [I] = read from the code, not measured. [OPEN] = not known.

## The L07 split between an open file and a device (006-S3FS, XMRW 026446)

```
026446 LDA ,B 20 ; SAT 100 ; SKP IF DA GRE ST ; JMP 026470   word ,B 20 < 100B -> device path
026452 SAT 177   ; SKP IF DT GRE SA ; JMP 026470              word ,B 20 > 177B -> device path
026455 LDA ,B 25 ; JAF 026461                                  word ,B 25 not 0 -> 026461
026457 LDA (026557)=102130 RFILE ; JMP 026465                  word ,B 25 = 0: read
026461 SAT 1 ; SKP IF DA EQL ST ; JMP 026554                   word ,B 25 not 1 -> error
026464 LDA (026560)=102132 WFILE
026465 STA ,B 30 ; LDA ,B 20 ; JMP 026607                      the file routine to use goes in ,B 30
026554 LDA (026570)=000201 ; STA ,B 12                         the error: 201B
```

The bytes are [V]. The symbol names come from FILSYS-SYMBOLS: MAGTP=026354, XMRW=026446,
RFILE=102130, WFILE=102132.

What follows [I]:
- Word ,B 20 is the device number. 100B-177B is the range of open-file numbers, so a number in
  that range is taken as an open file. Version J's source makes the same test on an open-file
  number (`IF A.OFNBR<100 OR >177 THEN A:=201`, NPL-SOURCE-2 24-SYMBOLIC-DEBUGGER.NPL, PT3MC144).
- Word ,B 25 is the function code.

**Functions on an open file:** only 0 and 1. Function 0 sends the call to RFILE (the read-file
routine) and function 1 to WFILE (the write-file routine). Every other function gives error
201B, which is "Illegal function code" in Developer/MON/Monitor Calls.md, the error table.

## The device path (not a file), from the version-J source

Source: NPL-SOURCE-2/NPL-CLEAN/24-SYMBOLIC-DEBUGGER.NPL, PT3MC144 and M144X. This is version J,
not L07, so for L07 all of it is [I].

| Function | What it is |
|---|---|
| 0, 2, 4, 25B, 26B, 36B, 43B | read (26B: a byte record, the count in bytes) |
| 1, 3, 27B, 44B, 52B, 55B | write (27B: a byte record) |
| 20B, 24B, 57B, 64B, 65B, 70B | handed to the device driver with no data move (status and similar) |
| 42B, 46B, 56B, 63B | read format or disc address; the answer is a word at READWORDS |
| other codes above 4 | a device control with no data (21B clears an internal block device) |

The list, in version J's own comment: `CALL MAGTP(FUNC,CORAD,LOG.DEV,MAXWORDS,READWORDS)`.
- FUNC is the function.
- CORAD is the buffer.
- LOG.DEV is the device or open-file number.
- MAXWORDS is the number of words (bytes for 26B and 27B).
- READWORDS is set to the number of words read.

Reads and writes are at most 2000B words a page. The return is A=0 when it worked, or an error
number: 153B bad buffer address, 172B no device buffer, 201B illegal function, 205B the device
is reserved by another program, 174B not a device for 144B.

## What this predicts for COBOL's call (function 1)

All [I]:
- If list word 2 (the device number) is an open-file number (100B-177B), the call goes to WFILE.
  It writes PARA1 words from the buffer to the file.
- That WFILE here is the same routine as MON 120B (WriteToFile) is a guess from the name
  [OPEN].
- If the device number is not an open file, it goes the device way. Function 1 is a write
  there too.
- The words at 002336 (behind list word 2) and behind list words 3 and 4 were not in the log
  [OPEN]. MON lane low reads them in boot 8b.
- What 144B returns after WFILE (A and the skip) was not followed [OPEN]. On the ND-500, function
  1 on a disc file was measured (nd-lang moncall-144b-write-2026-12-02.md, probe G144W): it wrote
  PARA1 bytes at the byte pointer and did not write PARA2.

## For ndmonlib (not changed here)

For an ND-100 program on an open file:
- functions 0 and 1 are valid;
- every other function answers 201B.
Function 1 should do the ND-500's measured write with a word count. That PARA1 counts words on
the ND-100 comes from version J's comment and is [I] until boot 8b measures it.

## SORT-MERGE's stop (sintranx m12, docs lane's run, 2026-12-25)

Log: WSL `~/mlow-keep/SORT-MERGE-20261225-142125-T37-1.LOG` (md5 469eaed94f7b77e48c83caffd0464505), SYSTEM, terminal 37. Typed: `SORT SORTIN:SYMB,"SORTOUT:SYMB"` with `RECORD-DESCRIPTION 80,1,TEXT` and `KEY-DESCRIPTION 1,10,ASCENDING,ASCII`.

- [V log] #171 MON 50B opens SORTIN:SYMB and gets file **101B**. No other MON 50B is in the run.
- [V log] #176 MON 144B, list at 216B = {206B, 122530B, 212B, 213B, 214B}. The values are FUNC = 0, CORAD = 122530B, LOG.DEV = 101B, MAXWORDS = 13B and READWORDS at 214B. sintranx reads the 11 words "PEAR APPLE FIG BANANA" and writes 13B to 214B, then returns at P+1 with A = 0.
- [V log] #177, the same list: **FUNC = 1, LOG.DEV = 100B**, the same buffer, MAXWORDS = 13B. sintranx stops here at P = 036073, because only function 0 is measured.
- [V manual, Developer/MON/Monitor Calls.md: RandomReadScratch, RandomWriteScratch, and the file-number section] File 100B is the **terminal's scratch file**. It is opened for random read and write when the user logs in. So SORT-MERGE writes its 11 words of records to the scratch file without opening it.
- [V bytes, above] On L07, 100B is inside 100B-177B and FUNC 1 is allowed, so this call goes to **WFILE** (102132). It does not give 201B.
- [I] Expected on real SINTRAN: 11 words are written to the scratch file at its current position (after the SetStartByte call #175 on 100B, byte 0). A = 0, and READWORDS is probably set to 13B, as function 0 does here.
- [OPEN] Still not followed: the return (P+1 or a skip), whether READWORDS is written for a write, and what the scratch file holds afterwards. To settle it, MON lane low runs the same SORT on lane 2, then reads 214B and the first block of the scratch file after #177. See COBOL-WRITE-PREDICTION.md for the same open points.

## Function 1 carved further, for building it (lane 7, 2026-12-25)

All addresses are in 006-S3FS. The names come from FILSYS-SYMBOLS.

1. [V] **Functions 0 and 1 share every step up to the file routine.** 026455-026465 stores RFILE (102130) or WFILE (102132) in ,B 30 and nothing else differs. From 026607 on the code is the same for both:
   - the open-file lookup through LOGPH 010376;
   - the checks on file words 7 and 3, with errors 132B and 133B going to 026555 `STA ,B 12`;
   - the queue and message code from 026716 (MOVEW at 026750 and 027031, COMEN 027056).
2. [V] **RFILE and WFILE are one routine with two entry points:**
   - 102130 `BSET ZRO SSK` (K := 0, read);
   - 102132 `BSET ONE SSK` (K := 1, write).

   Both go on at 102133. Inside, K changes only:
   - which register gives the file entry (102152-102156);
   - the code pair for "no such file": 125B, 126B or 132B at 102162-102171;
   - the code at 102202-102206 when file word 3 bit 15 is set. A write gets 125B there and a read gets 126B; the meaning of that bit is [I].

   The checks with no K test: word 3 bit 14 set gives 133B (102173-102177).
3. [I, from 1 and 2] So function 1 **returns the same way as the measured function 0**, since the return comes from the shared path. Function 0's measured form, which sintranx already gives: P+1, A = 0, and READWORDS := the word count. For function 1 that means: write MAXWORDS words from CORAD to the file at its current position, P+1, A = 0, and very probably READWORDS := MAXWORDS. Errors come back at P+1 with A = the code: 132B (no such open file), 133B, 125B or 126B (access), 174B.
4. [OPEN] Where READWORDS is written, and the write position after a SetStartByte on the scratch file. The rest of WFILE (102207-102312, the transfer and the position update) is not followed. MON lane low's lane-2 measurement of SORT-MERGE #177 (READWORDS at 214B, then the scratch file's first block) decides 3 and 4. Build only after that.
5. For SORT-MERGE: 100B is the scratch file, opened for read and write at login, so none of the access errors apply. Expected: the 11 words "PEAR APPLE FIG BANANA" land at byte 0 of the scratch file (after #175 SetStartByte 100B to 0).

## Lane 2, boot 28: probe M144S on the scratch file 100B (MON lane low; transcript WSL `~/mlow-keep/b28-transcript.txt` lines 120-124, read by lane 7)

```
000001:N 000000 052525S 000000 000026S 000000 000026
000002:N 000000 000013S 000000 000026 040502 041504 042506 043510 023400 000000 000000 000000
```

READWORDS (PARA2) was set to 052525 before each 144B call.

- [V] Row 1. 74B sets the pointer to 0. Then **144B FUNC 1 with 13B words returns P+1 with A = 0, and READWORDS keeps 052525**: a write does not write READWORDS. After it, 75B gives skip with A = 0 and D = 26 (the byte pointer is 22, which is 11 words), and 62B gives skip with A = 0 and D = 26.
- [V] Row 2. 74B sets the pointer to 0. Then **144B FUNC 0 with 13B words returns P+1 with A = 0 and READWORDS = 13B**. After it, 75B gives D = 26. The buffer holds the written words ("ABCDEFGH'" and zeros).
- **Correction:** step 3 of "Function 1 carved further" said READWORDS is "very probably" set to MAXWORDS. That was wrong. Function 1 leaves READWORDS alone. The P+1 / A = 0 return and the write at the current byte pointer, which moves on by 2 * MAXWORDS bytes, are as predicted.
- To build function 1 on an open file: write MAXWORDS words from CORAD at the current byte pointer, move the pointer on by 2 * MAXWORDS, return P+1 with A = 0, and do not write READWORDS.
- [OPEN] The byte count after a write. 62B gave 26B (22 bytes) after writing 22 bytes from byte 0, but the count before the write was not read, so whether a write sets it to the pointer or only raises it is not known. Also open: error codes on refusal, a write that ends past the file's pages, and READWORDS on an error, were not measured.
