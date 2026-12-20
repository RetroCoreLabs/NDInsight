# GFIAC 057771B - the access a user has to one file

S3FS (segment 006, L07), 057771B-060146B. The routine file holds only the first seven words; the rest
was read from `006-S3FS.dis`. In: caller X low byte = the asking user (`,B10`, X AND 377B), caller A:D =
the object index (A = directory index in the high byte, user index in the low byte; `,B6` = A >> 8, the file's
directory index - corrected 2026-12-20, earlier text called `,B6` the owner's user index). Out (link+1): A = five access
bits (bit 0 read, 1 write, 2 append, 3 common, 4 directory - the names in ndfs-c `object_entry.h`).

## Steps (read in the bytes)
1. `ROBJE`; `,B23` = entry word 15B (byte 26, the access word: own bits 0-4, friend 5-9, public
   10-14). `ROBJB`, then `GNFLA`.
2. If bit 3 of the `GNFLA` answer is **set**, the access word is cut to read + common in all three
   tiers (AND 022451B, 060014B-060020B: `BSKP ONE 30` skips the jump past the cut when bit 3 is set). Corrected
   2026-12-20: earlier text here said "clear", which was the wrong way round.
3. Owner test (060021B-060027B, read): `LDA I` through 060134B loads `CUSER` (resident 146274B), `LDT ,B0`
   loads the caller's A, and `SKP IF DA EQL ST` compares the **whole word**. `CUSER` holds the logged-in
   user's directory index in its high byte (`GMAIN` 047670B shifts it right 8 and hands it to `GDIRT` as a
   directory index) and the user index in its low byte (`TUSEN` ANDs it with 377B). So the owner is
   "same directory AND same user index"; then the answer is the own tier (AND 37B).
4. Otherwise (060030B-060112B), `GMAIN`, `TUSEN`/`GUSEN`/`GUSEI` and `RUSER` find the owner's user
   entry; its eight friend slots (from word 55B of the buffer `RUSER` returns in X - the constant at 060144B
   that `LDA 64` at 060060B reads) are searched for one whose user index
   matches and whose bit 15 (in use) is set. Found: answer = friend tier (`,B23` >> 5) AND that slot's
   own five bits (slot >> 8) (060076B-060110B).
5. No friend slot: the public tier (`,B23` >> 10 AND 37B, 060114B-060117B).
6. Errors from `ROBJE`, `GNFLA`, `GMAIN` and the user routines are passed back.

## Callees, read in the bytes
- `GNFLA` (050323B) calls `GDIRT` (050124B) with X = 2, takes A AND 377B, then `GNAMT` (050223B) with
  X = 13B: it reads field 13B of a directory-table entry. Its bit 3 decides step 2.
- The word read at step 3 is resident 146274B, named `CUSER` in the L07 symbol list
  (`segments-ref/003-S3CP/003-S3CP.symbols.txt`).
- `TUSEN` (053174B) reads `CUSER`: negative is **error 62B** ("No user entered" in the ND-60.128.5 error
  table); otherwise it answers `CUSER` AND 377B, the user index.
- `GMAIN` (047653B) also reads `CUSER`, and when it is -1 takes another path through `GNEXM`; its
  error 147B comes from a bit 11 test.

## The rules, written plainly (bytes + manual + lane 2)
1. A file has three access groups of five bits (read, write, append, common, directory): public, friend,
   owner.
2. A user who is a friend of the file owner gets **the file's friend group combined (AND) with that
   friend's own setting** (SET-FRIEND-ACCESS). Manual: SET-FRIEND-ACCESS rule 2.
3. **A friend never falls back to the public group**, even when public gives more. Manual: CREATE-FRIEND
   rule 4. Bytes: a matching friend slot returns at 060110B, the public group is only read when no slot
   matches.
4. **The owner gets the owner group only**, with no fall back to public either (measured, runs S3OW1-S3OW2).
4b. Anyone else gets the public group. **SYSTEM included**: with public N, SYSTEM got NOT READ ACCESS
   and NOT WRITE ACCESS on another user's file (runs S3SY1-S3SY2).
5. An owner has at most eight friends, all in the same main directory (CREATE-FRIEND rule 2; eight slots
   in the bytes). A new friend gets RWA (CREATE-FRIEND rule 3, not measured).
6. When bit 3 of the device's field 13B (see below) is **set**, every group is cut to read and common.

Measured on lane 2 (nd-lang runs S3AC1-S3AC3, `docs/measurements/s3fs-vs-ndfs-c-2026-12-19.md`): file
access public RW, friend RW, owner RWACD; S3B a friend with setting R. S3B could read but writing gave
**NOT WRITE ACCESS** (rules 2 and 3); S3C, not a friend, could read and write (rule 4).

Owner test measured on lane 2 (nd-lang runs S3OW1-S3OW2): file access public RWA, friend RWA, owner R. The
owner S3A could read but writing gave **NOT WRITE ACCESS** (rule 4). SYSTEM could read and write the same
file, but public allowed that too, so whether SYSTEM is treated specially is not shown.

Field 13B (rule 6): `GNFLA` takes the user index from `GDIRT` field 2 and reads field 13B of that entry
in the NAME table (resident, base 127510B, 16B words per entry, read at 050254B-050260B). The only writer
is ENTER-DIRECTORY (`ICHRE` 140303B, through `PNAMT`), which also reads the field and tests bit 3
(140275B-140304B) after a `GNFLA` and a `MON 124` (ForceReserve) call.

Around field 13B in ENTER-DIRECTORY (140243B-140304B, read): after `MON 124`, error **147B** ("Device
unit reserved for special use") and **145B** ("Illegal on tape device") exits; bit 8 of the `GNFLA` answer
leads to `TUSSY` (053047B); field 13B bit 3 set makes it write the field back (`PNAMT`); bit 10 leads to the
tape path (`GDEVB`, `WTAPE`). Error names from the ND-60.128.5 error table.

Who writes the NAME table: `PNAMT` only from ENTER-DIRECTORY (`ICHRE` 140303B), which writes field 13B
back with the value it just read; `PDNMT` from `NRPIT` (040000B) and `SMSSI` (160070B), both with X = 10B, so
field 10B, not 13B (the constants at 040153B and 160167B). No S3FS code was found that changes field 13B, so
its bits are most likely set when the system is built (the table is resident, base 127510B) - NOT
VALIDATED; it would need the running machine's memory to read.

## Field 13B read on a running machine (2026-12-20)
Private copy of the lane-2 disc, nd100x started by hand with its debugger. Breakpoint at 050336B (GNFLA's
call of `GNAMT` with X = 13B) on the condition that the words at 050335B/050333B match the carve; it stopped
at log-in on level 1. There: T = 0, the word at 050336B = 135014B, its pointer = 050223B (`GNAMT`), the
table base word = 127510B, the entry size word = 16B, all as carved. Through the data page table, entry 0
at 127510B begins with the name `DISC-75MB-1'`; so the NAME table names the **device** the directory is on.
Word 13B of that entry = **002001B** (bits 0 and 10 set, bit 3 clear): no cut, which fits every write that
worked on lane 2. (The instruction page table does not map 127510B there; only the data one does.)

So rule 6 most likely means "the device is write-protected / read-only": a set bit 3 leaves read and common
only. That meaning is a GUESS from the effect; not measured with bit 3 set. Bit 10 is set on this disc, so
the earlier label "bit 10 leads to the tape path" for ENTER-DIRECTORY 140306B is also unproved.

## A write-protected disc does NOT set field 13B bit 3 (measured 2026-12-20)
The manuals have no software write-protect command: `HELP PROT` and `HELP WRITE` list nothing on lane 2, and
the ND-60.128.5 ENTER-DIRECTORY format has only directory, device, unit, F/R and subunit. So a write-protected
drive was tried: two private lane-2 copies, each with archive floppy ND-disk-00178 in floppy unit 0, one copy
read-only on the host (nd100x then marks the drive write-protected), one writable. As SYSTEM:
`ENTER-DIRECTORY ,FLOPPY-DISC-1,0` worked on both. Then the same breakpoint as above, stopped with T = 1, read
NAME-table entry 1 (`FLOPPY-DISC-1'`) through the data page table:

| Floppy | Field 13B of `FLOPPY-DISC-1'` | RELEASE-DIRECTORY |
|---|---|---|
| write-protected | **020401B** (bits 0, 8, 13) | MASTER BLOCK TRANSFER ERROR |
| writable | **020401B** | worked |

The value was the same again after the failed release. So bit 3 is not the drive's write protection, and
SINTRAN does not set it when a write fails. The main disc has 002001B (bits 0, 10), the floppy 020401B (bits
0, 8, 13): they differ between these two devices. What bit 3 means and what sets it: still NOT VALIDATED. Since
nothing in S3FS or the commands tried writes it (see "Who writes the NAME table"), it is most likely fixed
when the system is generated - a GUESS, not checked against SINTRAN-GENERATION.

## TUSSY 053047B (read 2026-12-20)
ENTER-DIRECTORY calls it when field 13B bit 8 is set; the floppy above has bit 8 set and the main disc not,
GUESS: this is how rule 1 of ENTER-DIRECTORY in ND-60.128.5 is made ("floppy directories: permitted for all users"). Steps:
1. Calls 055540B, which calls 054527B with X = 17B and returns a word in T (that routine is not carved here).
2. If that call fails with error 147B (Device unit reserved for special use) or 47B (No such user name in main
   directory), or `CUSER` is negative (nobody logged in): **allowed** (053075B-053105B).
3. Any other error from it: passed back.
4. If `CUSER` equals T: **allowed** (053056B-053063B).
5. Otherwise word 0 of the directory entry of the user's own directory (`CUSER` >> 8, through 030225B):
   bit 11 set means **allowed**; clear gives error **25B** ("You are not authorised to do this", 053064B-053074B).
`GMAIN` gives error 147B for the same bit 11 (047676B), so bit 11 of directory word 0 is most likely "reserved
for special use" - GUESS. What 055540B/054527B look up (which user T is): NOT VALIDATED.

NOT VALIDATED: what field 13B bit 3 means and what sets it; steps 4 onward (060032B-060047B: the directory
compare against `GMAIN`'s answer and the `TUSEN`/`GUSEN`/`GUSEI` path for a file in another directory).
