# MON 44B GetUserEntry: the MRUSE worker, read 2026-12-21

What the worker does with the user name and the entry, read from the L07 carve. It answers two questions from a
sintranx run of the UE installer: what 44B gives for a user name of exactly 16 characters, and what it gives for a
longer one. All addresses and values are octal. "Read" means read in the bytes of the carve; "measured" means seen on
lane 2 (SINTRAN III VSX/500 L on nd100x); anything else is marked NOT RESOLVED.

The worker named in this folder's README (`GUSEN` 055111B) is the old, wrong attribution. The README's own correction
notice gives the real one: `MCTAB[44B] = MRUSE = 105010B` in `006-S3FS`. This page reads MRUSE.

Source: `../../006-S3FS.dis` (the whole-segment disassembly) and `../../006-S3FS.ghidra-symbols.txt` (the names).

## 1. The calls MRUSE makes

The `JPL I` calls go through link cells after the code. Each cell was read in `006-S3FS.dis`, and each target was
named from the symbol file.

| Call at | Link cell | Cell holds | Target | What is set up before the call (read) |
|---|---|---|---|---|
| 105017 | 105065 | 003752 | (resident, no symbol) | the prologue, `SAB 157` |
| 105033 | 105067 | 031075 | `USCPS` | X = the caller's name address (`LDX ,B 0`), A = B+7 (a buffer in the frame), T = 146 |
| 105104 | 105250 | 046231 | `FLPAR` | X and D = that frame buffer, A = 043334 (`DUSEN`), T = 44 |
| 105224 | 105275 | 001224 | (resident, no symbol) | T = 40 |
| 105225 | 105276 | 053721 | `RUSEB` | - |
| 105231 | 105277 | 031064 | `SUCPB` | A = B+2 (the caller's buffer address), X = B+155, T = 40 |

What this shows:
- The name is first copied out of the program's memory (`USCPS`, copy from user space) into a buffer in the frame. It
  is then parsed by `FLPAR`, the file-system name parser.
- The entry is read by `RUSEB` (read user entry block). Then `SUCPB` (copy to user space) copies 40B words, which is
  32 words or 64 bytes, to the caller's buffer.

So 44B hands the program the stored 64-byte user entry word for word. MRUSE does not build any word of the entry
itself. **Read** (the T = 40 at 105230 and the `SUCPB` call at 105231). The layout of the stored entry is in
`SINTRAN/Filesystem/on-disk-format/user-entry.md`. That page checked it against a real disk; its bytes 38-39 and
42-46 are still OPEN there.

## 2. A name of 16 characters

The stored entry holds the name in bytes 2-17 (user-entry.md section 2). Since 44B copies the stored entry (section
1), a 16-character name shows in the buffer exactly as it is stored. With 16 characters there is no room for the
apostrophe in bytes 2-17. **Measured** on lane 2 for USER-ENVIRONMENT: the 16 bytes, no apostrophe, word 9 = 0
(`new-planc` repository, `docs/measurements/user-entry-16-characters-lane2-2026-12-21.md`, probe UE44).

## 3. A name that is too long: error 44B from FLPAR

`FLPAR` (046231-047203) has two places that load error code 44B:

```
046535  LDX ,B 3        046647  LDX ,B 3
046536  LDT ,B 1        046650  LDT ,B 1
046537  JPL I 56        046651  JPL I 6
046540  SAT 47          046652  SAT 47
046541  SKP IF DA UEQ ST 046653 SKP IF DA UEQ ST
046542  JMP I 56        046654  JMP I 5
046543  SAA 44          046655  SAA 44
046544  JMP I 55        046656  JMP I 4
```

Each one follows a loop that counts B+12 from 0 while it is below B+1 (046422-046434 and 046625-046635). When the
count reaches B+1, the character at that place is fetched. If it is not an apostrophe (47), A is set to 44, and the
code jumps to the exit. **Read.** Measured: 17 and 18 characters gave the return at P+1 with A = 44B (UE44 cases 1
and 5).

**NOT RESOLVED:** where B+1 (the limit) comes from. FLPAR saves its registers with `STD I 104` at 046234, and the
value MRUSE passes (T = 44 at 105103) was not traced into B+1. The carve therefore does not show that the limit is 16
for a user name. The value 16 comes from the measurement and from CREATE-USER (17 gives TOO LONG PARAMETER). For
that reason, ndmonlib builds the 44B answer only for the two lengths lane 2 measured (17 and 18). A longer name
stops by name.

## 4. What ndmonlib (79631a8 and after) builds from this

| Case | ndmonlib | Ground |
|---|---|---|
| name of 16 characters | the entry, name bytes 2-17 with no apostrophe | read (sections 1, 2) + measured |
| name of 17 or 18 characters | P+1, A = 44B, buffer untouched | read (section 3, the exit) + measured |
| name of 19 characters or more | stops by name | the limit is NOT RESOLVED and the length was not measured |
| entry bytes 42-45 (the user index twice) | written from USERS.JSON | measured on four users only; user-entry.md lists the bytes as OPEN |
