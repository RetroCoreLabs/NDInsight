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
1. Calls `GSYSI` 055540B, which returns user SYSTEM's word (directory index * 400B + user index; see below).
2. If that call fails with error 147B (Device unit reserved for special use) or 47B (No such user name in main
   directory), or `CUSER` is negative (nobody logged in): **allowed** (053075B-053105B).
3. Any other error from it: passed back.
4. If `CUSER` equals T: **allowed** (053056B-053063B).
5. Otherwise word 0 of the directory entry of the user's own directory (`CUSER` >> 8, through 030225B):
   bit 11 set means **allowed**; clear gives error **25B** ("You are not authorised to do this", 053064B-053074B).
Bit 11 of directory word 0 is the RESERVE-DIRECTORY flag (read, section "Directory word 0 bit 11" below);
`GMAIN` gives error 147B (Device unit reserved for special use) for it (047676B). T is user SYSTEM's word (GSYSI, section below).

## A file in another directory (060030B-060053B, read 2026-12-20)
Names from the L07 FILSYS-SYMBOLS list (`segments-ref/006-S3FS/006-S3FS.symbols.txt`): 047653B `GMAIN`,
053174B `TUSEN`, 055111B `GUSEN`, 053740B `GUSEI`, 053246B `RUSER`, 055540B `GSYSI`, 054527B `GMUSI`,
030225B `GDIRA`, 030235B `GNAMA`. What each name stands for is not written anywhere found; the meanings below
come from the code read, not from the names.
1. `GMAIN` (error passed back). It loads `CUSER` >> 8 (the user's directory) into T before its own calls; that
   T still holds that value at 060033B is NOT VALIDATED (`GDIRT` is called in between).
2. If the file's directory (`,B6`) equals T: `TUSEN` gives the user index (`CUSER` AND 377B) and that is the
   asking user's index in the file's directory (`,B7`, 060050B-060053B).
3. If not: `TUSEN`, then `GUSEN` with X = B + 11B (a buffer in the frame), then `GUSEI` with T = the file's
   directory. `GUSEI` failing, or answering 0, gives the **public** tier (060044B-060046B, jump to 060114B);
   otherwise its answer is the asking user's index in the file's directory (`,B7`). Reading of the code
   takes the user's name and looks it up in the file's directory (settled in "GUSEN, GUSEI and GSYSI read" below).
4. `RUSER` reads the owner's user entry (owner index `,B10` in the file's directory); the friend slots are then
   compared with `,B7` (060065B-060112B).
So a friend in another directory is matched through the user's index in the FILE's directory; a user with no
entry there gets public.

## Who writes field 13B: search of all 71 carved L07 segments (2026-12-20)
- Every `JPL I` call of `PNAMT` (050231B) or `PDNMT` (050226B), in every `segments-ref/*/*.asm`: three call
  sites, each in both 006-S3FS and its copy 012-S3SFS. `PDNMT` at 040060B (X = 10B) and 160146B (X = 10B);
  `PNAMT` at 140304B in ENTER-DIRECTORY, with X = 13B (the word at 140414B) and A = the value `GNAMT` read at
  140277B, written back only when bit 3 is set (140301B).
- Every code word that refers to a word holding the table base 127510B, and 60 words after it, for a store with
  `,X 13`: only 030275B (`STZ ,X 13`), which is in `CABST` on another structure, not this table.
- Every `JPL I` call of `GNAMA` (030235B, which gives X = the NAME-table entry address: T * 16B + 127510B):
  18 sites; none stores with `,X 13` in the 40 words after.
- Readers seen: `GNNAM` (133274B) and `GDINA` (134035B) walk the table and stop at an entry whose word 13B is
  0, so 0 in field 13B marks an unused entry - read in the loops, the meaning is a GUESS.
- The carved resident image `SINTRAN-DATA_commoncode` holds zeros at 127510B, so that carve is not the
  running table (another mapping).
So no carved code changes field 13B. A write watch on 127523B from power-on (nd100x `-W 0127523:w`, virtual)
stopped many times in the bootstrap's copy loops (001432B, 001505B, 002040B, 147705B) before SINTRAN ran, and
was not followed to the end. Who first fills the table (the bootstrap image, or start-up code in a part not
carved): NOT VALIDATED.

## GUSEN, GUSEI and GSYSI read (2026-12-20)
`GUSEN` 055111B (in: T = directory, A = user index, X = a buffer): `GDIRT` field 0 of the directory - bit 15
clear gives error 26B (Directory not entered), bit 11 set gives 147B (the `NGUSN` entry 055113B skips that
test). Then `RUSER`; if the entry is in use (buffer word 25B bit 15) it copies 20B words (the 32-character user
name) from the user entry (buffer word 26B on) into the caller's buffer with `COPYS` 030104B; `RUSEB` gives the
buffer back. So GUSEN = "the user's NAME".

`GUSEI` 053740B (in: X = a name, T = a directory): the same two directory tests, then it walks every in-use
user entry of that directory (user-file pages through `GDDRT` field 17B and `RINDX`, 40B words a user, 40B users
a page) and compares the names with `COMPS` 041552B. `COMPS` compares character by character, a `-` in the
pattern lets it stop at a word end, and it has three exits: no match, abbreviation, exact (both names reach
the `'` together).
- Exact match: answer T = that user's index, A = 1 (054042B-054047B).
- No exact match, one abbreviation match: T = that index, A = 0 (054100B-054102B).
- No match: error 46B (No such user name); more than one abbreviation: error 45B (Ambiguous user name).
In GFIAC (060043B-060047B) an error or A = 0 both give the public tier. So **a user in another directory is
found by his exact name**; an abbreviation-only match counts as "not found".

`GSYSI` 055540B: `LDX` at 055545B loads X = 010017B and calls `GMUSI`. In the carved data page images
`044-S3IDPIT` and `053-S3SDPIT` (load base 4000B) the words at 010017B-010022B are 051531B 051524B 042515B
023400B = `SYSTEM'`. `GMUSI` 054527B parses that name, walks the entered directories (`GUSEI` in each; 46B goes
on to the next, 45B counts as ambiguous) and returns directory index * 400B + user index (054611B-054614B), the
same layout as `CUSER`; error 47B when no main directory holds the name. So **GSYSI returns user SYSTEM's word**,
and step 4 of `TUSSY` means "the logged-in user is SYSTEM". Read live 2026-12-20 on a private lane-2 copy: stopped
in GNFLA (050336B, level 1, S3FS mapped), the data page table gives `SYSTEM'` at 010017B (53 59 53 54 45 4D 27 00).

## Directory word 0 bit 11 = reserved by RESERVE-DIRECTORY (read 2026-12-20)
The S3CP command table (053723B-053731B) gives RESERVE-DIRECTORY (name 056701B) the routine 131654B `CREDI`
and UNRESERVE-DIRECTORY (name 060152B) 131656B `CRLDI`. Both set `,B16` (0 reserve, 1 unreserve) and call
`SRESD` 131256B or `SRELD` 131260B through 131727B/131730B. That routine takes the directory entry (X, `,B12`):
- reserve (`,B16` = 0): bit 11 already set gives error **326B** "Directory already reserved for special use";
  word 0 AND 1777B not 0 gives **41B** "Files open on this directory"; the checks on words 25B/26B give **53B**
  "User is entered" (names from the ND-60.128.5 error table); then 131443B-131460B writes entry words 26B and
  25B and sets **bit 11** (`BSET ONE 130`, 131457B) in word 0;
- unreserve (131462B on): recounts words 25B/26B and clears bit 11 (`BSET ZRO 130`, 131537B).
Only one other `BSET ONE 130` on a loaded word was found in S3FS (150133B, on a frame word, not traced). So in
TUSSY step 5 a user whose own directory is reserved is allowed. 
Directory words 25B and 26B (read, 131345B-131421B and 131462B-131535B): when word 0 bit 14 is set, the
routine counts how many of two words have this directory index in their high byte - `CUSER` (146274B, through
131440B) and `,B10` - and gives 53B if word 25B is larger than that count. When word 0 bit 12 is set it does
the same for word 26B with `USDI` (146275B, through 131437B; name from the L07 symbol list) and `,B11`. After
reserving, and again on unreserve, the counts are stored into 25B and 26B. So 25B and 26B count users entered
with this directory (25B checked against `CUSER`, the user's main directory; 26B against `USDI`); reserving is
refused while anyone else is entered. `,B10`/`,B11` come from two calls of the resident routine at 004762B
(131322B, 131326B), not read; the manual's rules 4-5 suggest they are users SYSTEM and RT - GUESS. That bit 14 /
bit 12 mean "used as main" / "used as default directory": GUESS, not read.

## Where field 13B comes from: the generated device-name segment (read 2026-12-20)
`GNNAM` 133205B (used by ENTER-DIRECTORY for the device name) walks the device-name segment 101-S3DNAM (load base
164000B, entries of 21B words up to 177623B), compares names with `COMPS` (errors 30B no such device name, 31B
ambiguous), then takes the first NAME-table entry (127510B, 16B words) whose word 13B is 0 and copies the first
16B words of the device entry into it (`T` = 16B, the copy routine at 001224B, 133311B-133314B). So the NAME
table, field 13B included, is a copy of the generated device entry. Checked: the S3DNAM entries `DISC-75MB-1'`
(13B = 002001B) and `FLOPPY-DISC-1'` (020401B) are word for word what the running machine showed.

Field 13B over all named entries of 101-S3DNAM (100-S3SDNAM is the same file byte for byte): **no device has bit
3 set** (the only hit is in the junk after the last entry). The low bits follow the controller number in the
name: DISC-2-..., DISC-4-..., DISC-6-... give 002002B/002004B/002006B; DISC-SCSI-n ... DISC-8-SCSI-n give
002021B ... 002027B, 002020B (8 wraps to 0, so bit 3 is not part of that number). Other values seen: 000101B
(DISC-14MB, 21MB), 024001B (MAG-TAPE), 020041B (STREAMER), 102202B-102206B (DISC-30/60/90MB), 020401B (FLOPPY).
On this generated system, then, the GFIAC cut never happens. What bit 3 means, and which generation option would
set it: NOT VALIDATED (the SINTRAN-GENERATION manuals were not searched for the device-name table layout).
