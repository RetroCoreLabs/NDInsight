# GFILI 057173B: the order a file name is looked up in (own user, then SYSTEM) - L07

Carve 2026-12-25 of `GFILI.ASM` in this folder (S3FS, segment 006). [V] read in the bytes, [I] inferred.
GFILI is on the 50B open path (and others: see the 54B note `../../../mon-analysis/54B-DeleteFile/EMPTY-USER-PART.md`).
GOBJI (056326) is the per-user look-up: exact name wins, else one unique abbreviation, else 56B (none) or 57B
(more than one); see `../056326-GOBJI/README.md`.

## Steps [V]

1. 057214-057217: if the name starts with `(`, B-40 := 0 (a user was given); otherwise it stays -1.
2. 057242: SEPFS splits the name. 057263: **GOBJI in the user's own directory and user** (or the user named).
3. **Found (exact or a unique abbreviation): taken at once** (057265 on). SYSTEM is not looked at.
4. Not found, 057405-057417: only if the error is **56B or 57B** and **no user was given** (B-40 = -1):
   - 057425: GSYSI gives SYSTEM's user; 057443: **GOBJI in SYSTEM**.
   - Found exactly (T = 1): taken (057455 -> 057267).
   - Found as an abbreviation (T = 0): taken, **unless** the own-user error was 57B (ambiguous); then 57B is
     returned (057451-057454).
   - SYSTEM gives 56B: the own-user error (56B or 57B) is returned (057500-057503). Any other error from SYSTEM is
     returned as it is.
5. Any other own-user error, or a user was given: that error is returned, SYSTEM is not tried.

## What it means [I from the steps]

- A unique abbreviation in the own user beats an exact name in SYSTEM. So `MEMTOF` opens the user's own
  `MEMTOF-2326A` when that is the only own file starting with MEMTOF, even when `(SYSTEM)MEMTOF` exists.
  This matches DUMPFL on lane 2 (reported by the coordinator, 2026-12-25).
- If the own user has two or more files starting with the name, an exact SYSTEM file is used; a SYSTEM
  abbreviation is not (57B).
- With `(USER)` or `()` given, only that user is searched.

NOT VALIDATED: the error texts of 56B/57B; GSYSI's exact result (by its use, SYSTEM's directory and user).

## How 50B reaches GFILI [V, added 2026-12-25]

ND-100 MON 50: OPFIL 103034 -> OLDOP -> FOPEN 067432 (pointer 103341) -> FCON 067002 (pointer 067565) -> FFILE 065144
(pointer 067340) -> GCFIL 064670 (pointer 065273) -> GFILI (pointer 065134, call at 065064).
GCFIL sends a name in double quotes (`"`) to the create path (CROBJ / CRNEW). Any other name goes to GFILI
(065062-065064), whether it ends in `'` or has a `;` part.
The ND-500 monitor call 50B does its open with the same ND-100 MON 50 (S3SM5 103027), so it uses the same search
order. See `../../../mon-analysis/50B-OpenFile/FILE-NUMBER.md`.
