# GFIAC 057771B - the access a user has to one file

S3FS (segment 006, L07), 057771B-060146B. The routine file holds only the first seven words; the rest
was read from `006-S3FS.dis`. In: caller X low byte = the asking user (`,B10`, X AND 377B), caller A
high byte = the file owner's user index (`,B6`), A:D = the object index. Out (link+1): A = five access
bits (bit 0 read, 1 write, 2 append, 3 common, 4 directory - the names in ndfs-c `object_entry.h`).

## Steps (read in the bytes)
1. `ROBJE`; `,B23` = entry word 15B (byte 26, the access word: own bits 0-4, friend 5-9, public
   10-14). `ROBJB`, then `GNFLA`.
2. If bit 3 of the `GNFLA` answer is **set**, the access word is cut to read + common in all three
   tiers (AND 022451B, 060014B-060020B: `BSKP ONE 30` skips the jump past the cut when bit 3 is set). Corrected
   2026-12-20: earlier text here said "clear", which was the wrong way round.
3. If the asking user equals the word that `LDA I` at 060021B reads through 060134B, the answer is the
   own tier (AND 37B, 060021B-060027B).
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

NOT VALIDATED: what field 13B bit 3 is called and what sets it; what `TUSSY` tests; the exact owner comparison in the bytes (step 3 against `CUSER`, `GMAIN` at 060032B).
