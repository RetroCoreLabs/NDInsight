# LIST-FILES with an empty name: whose files it lists (the UE installer's `LIST-FILE,,,,`), L07

Carve 2026-12-25. [V] read in the bytes or in the log, [I] inferred, NOT VALIDATED where said.
Listing: S3FS (segment 006) `../006-S3FS.dis`. Symbols: SYMBOL-1-LIST (L07).

## The answer

LIST-FILES takes the user from three words: **USDI 146275** (the directory) and **USNO 146276** (the user number),
and CUSER 146274 next to them. **MON 241B NewUser** changes all three. The UE installer calls 241B NewUser
USER-ENVIRONMENT (log #140) and never switches back before `LIST-FILE,,,,` (#664). So the listing is
USER-ENVIRONMENT's, although the program runs as SYSTEM.
The answer is none of the other words that were asked about: the RT description, the last ENTER-DIRECTORY,
321B, 323B or 70B.

## 1. LIST-FILES reads the user from USDI and USNO

- LIFIL 155476 hands the FILE NAME text (,B 46) to SEPOB 056645 at 155607, then keeps its answer: T in ,B 150,
  A in ,B 152, D in ,B 153 [V]. The rest of LIFIL was not read.
- SEPOB, when the user part starts with `'` (empty), takes CUSER into ,B 52 (056750-056754) [V]. When the
  directory part is empty too, it takes USDI into ,B 50 and USNO into ,B 51 (056755-056764), with no error [V].
  At the end (057103-057110) it gives back ,B 50, ,B 51 and ,B 52 [V].
  The same read is in `../mon-analysis/54B-DeleteFile/EMPTY-USER-PART.md`.
- That an empty FILE NAME (`LIST-FILE,,,,`) arrives at SEPOB as empty directory and user parts is [I]. The text
  CLPAR leaves for an empty parameter was not read for this case.

## 2. What writes these words

Every instruction in every carved segment that stores to them through a pointer word [V, a scan of the bins; a
store through X after loading the pointer would not be found by it]:

| Routine | Addresses | What |
|---|---|---|
| ENUSE 114361 (also MRENU 114353) | 114600-114606 | USDI := ,B 36; USNO := ,B 37; CUSER := ,B 33 * 400B + ,B 35. This is the body shared by log-in and MRENU |
| SUSCN 106377 (241B NewUser) | 106426-106435, 106476, 106514-106516 | first call: keeps the old user (146300 := USDI * 400B + USNO, SCUSE 146277 := CUSER); then MRENU; on an error from MRENU, USDI and USNO are put back from ,B 30-31 |
| RUSCN 106562 (242B OldUser) | 106603-106610 | USDI, USNO and CUSER are written back (from the kept word; not read in detail) |
| OLDOP 103037 (open) | 103064-103071 save, 103315-103321 restore | saved at the start and put back at the end of an open, so not a lasting change |
| OPSCR 072163, CRALF 105562, RLUSE 115020, INITF 027652 | 072311-072315, 106001-106005, 115142, 027752 | not read for this question |
| S3CP | 062505-062520, 062712-062716, 065110-065114 | the 065034 save and restore (320B) was already ruled out; the other two were not read |

- The 241B worker is SUSCN: `../mon-analysis/241B-NewUser/README.md`; 241B -> SUSCN [V there].
- That MRENU's path (SSM = 1) reaches the stores at 114600-114606 is [I]. The branches between 114420 and 114577
  were not followed word by word.

## 3. What the UE installer did (sintranx m10 log)

Log: WSL `~/app-keep/sys-u5-m10/UE-INSTALL-C-20261225-074038-T36-5.LOG` (user SYSTEM, terminal 36) [V]:

| # | Call | What |
|---|---|---|
| 25, 33, 39, 47 | 242B OldUser | each one just before a 241B (what it restores was not read) |
| 27, 35, 41, 49 | 241B NewUser | SYSTEM |
| 138 | 242B OldUser | |
| 140 | 241B NewUser | **USER-ENVIRONMENT** (skip return, A = 0) |
| 141-663 | | no other 241B or 242B. 317B runs DELETE-USERS-FILES (16 times) and TERMINAL-MODE; 321B is called with A = 1, 2, 3, 4, 7 |
| 664 | 317B | `LIST-FILE,,,,` |

So at #664 CUSER, USDI and USNO are USER-ENVIRONMENT's [I from section 2]. LIST-FILES with an empty name then
lists USER-ENVIRONMENT's files, which is what lane 2 showed.

## For ndmonlib [I]

The default user for LIST-FILES (and for any name with an empty or no user part) has to be the user that 241B
NewUser set last, not the program's log-in user. 242B OldUser puts it back. The same three words are used by
the 54B delete (EMPTY-USER-PART.md), so DELETE-USERS-FILES before #664 ran with the same user.

NOT VALIDATED: the rest of LIFIL after SEPOB; whether 317B runs the command with these same words (they are in
the program's area at 146274, which 317B shares with the program, [I]); RUSCN's restore in detail.
