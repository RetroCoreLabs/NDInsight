# Installing ND-Ada A00 from floppy

> Status: COMPLETE on real SINTRAN (installed, a small program compiled). sintranx m19: PARTIAL (stops before copying, in the ND-500 monitor).
> Version page: [README.md](README.md) - Product: [../README.md](../README.md) - Tool data: [../TOOLCHAIN.md](../TOOLCHAIN.md)

## 1. The floppies

| Volume name | Catalogue id | Image md5 | Disk |
|---|---|---|---|
| `10745A00-XX-01D` | `nd-10745-a00-d1-fa0a2c6f` | `fa0a2c6f13e0efd3d821e8f589933b0c` | 1 of 2 (INSTALL-ADA-A00, ADA-INST-DD-A00, the compiler) |
| `10745A00-XX-02D` | `nd-10745-a00-d2-0cf0bd0a` | `0cf0bd0aed1791ead95fbc26614e03f2` | 2 of 2 |

Installer: `(FLOPPY-USER)INSTALL-ADA-A00:PROG` on XX-01D.

## 2. Before you start

- **Pack:** ND-PLANC.IMG, then nd100x `tools/installs/nd500-monitor-reentrant` (J04) and
  `tools/installs/linkage-loader-h02` (H.02). Without them the installer still prints
  INSTALLATION COMPLETE but makes no compiler (it hides the ND-500 monitor's output).
- **Users:** ADA-COMMON (5000 pages) and ADA-TEST (2000 pages), made with `ndtool --useradd`.
  The installer's own text asks for a user ADA-COMMON with at least 70 pages free to begin and
  700 after its deletes. 750 pages was too few (`There are only 678 pages instead of 700`).
- **Logged in as:** SYSTEM.

## 3. What was typed, and every question with its answer

```
@ENTER-DIRECTORY 10745A00-XX-01D,FLOPPY-DISC-1,0
@(10745A00-XX-01D:FLOPPY-USER)INSTALL-ADA-A00
  IMPORTANT NOTE ...
  Type "CR" to continue, or "ABORT" to abort the installation :   -> RETURN
  INSTALLATION OF ND-ADA VERSION A00
  Checking ADA-COMMON is correctly set up
  Deleting unwanted files (if any) in ADA-COMMON
  Copying compiler and linker loader domains
  Copying files required for ADA-ENVIRONMENT
  Building ADA-ENVIRONMENT
  Remove floppy 10745A00-XX-01D / Insert floppy 10745A00-XX-02D     -> (XX-02D put in) RETURN
  Copying run-time system and remaining required files
  INSTALLATION COMPLETE
  Don't forget to delete (SYSTEM)X-COM-:MODE!
```

Every other question: RETURN. The full word-for-word list of questions was kept only in a log
folder that no longer exists; the lines above are those written in the measurement page.
Without the second floppy the installer prints `WRONG floppy!! Try once more` five times,
`Too many errors`, `A B O R T E D`.

After the installer, in ND-500-MONITOR:

```
DEFINE-STANDARD-DOMAIN ADA,(ADA-COMMON)ADA-COMPILER-A00
DEFINE-STANDARD-DOMAIN LINK-LOAD-ADA,(ADA-COMMON)LINK-LOAD-ADA
```

## 4. Files the install made

| User | File | Pages or bytes |
|---|---|---|
| not measured yet (the measurement does not name the user) | ADA-COMPILER-A00:PSEG / :DSEG / :LINK | 183 / 133 / 19 pages |
| not measured yet | ADA-LILO-A00:PSEG / :DSEG / :LINK | 79 / 69 / 13 pages |
| not measured yet | DESCRIPTION-FILE | not measured yet |
| not measured yet | ADA-ENVIRONMENT:ALIB | 10241 bytes |
| ADA-COMMON | ADA-DEMO-A00:ADA, ADA-DEMO-A00:MODE (from the installer's notes) | not measured yet |

md5 of each file: not measured yet.

## 5. How to check it worked

- `LIST-STANDARD-DOMAINS` shows ADA and LINK-LOAD-ADA.
- Logged in as ADA-TEST, source `procedure HELLO is begin null; end HELLO;` (4 lines, even
  parity): `CREATE-FILE TEST:ALIB,0`, `ND ADA` (`- ND - ADA COMPILER - Version: A00 - MAY 17, 1985`),
  `LIBRARY`, `CREATE-LIBRARY-PARTITION TEST`, RETURN, `EXIT`, `COMPILE HELLO 0` prints
  `*** NO DIAGNOSTICS ***`, 17 code bytes, 44 data bytes, 4 source lines, and makes
  ADA-TEST-0000001:NRF (177 bytes).

## 6. Real SINTRAN and sintranx

| Step | Real SINTRAN (lane 2) | sintranx | Same? |
|---|---|---|---|
| Installer without ADA-COMMON | `There is no user ADA-COMMON`, @ | the same | SAME |
| The same on m23: `INSTALL-ADA-A00`, RETURN at `Type "CR" to continue` | the IMPORTANT NOTE and the question (boot 214, started from the floppy by its full name) | m23, installer on SYSTEM: the note and question the same to the byte, the INSTALLATION banner, `Checking ADA-COMMON is correctly set up`, `There is no user ADA-COMMON`, @ | SAME up to the user check (boot 214 had ADA-COMMON, so it went on) |
| `GIVE-USER-SPACE ADA-COMMON 750` | pages given | NOT SO MUCH SPACE UNRESERVED IN DIRECTORY | DIFFERS (the test root has too few free pages) |
| Installer with ADA-COMMON, no floppy | `DIRECTORY NOT ENTERED`, NO SUCH PAGE | `There are only 0 pages instead of 70` | DIFFERS |
| Installer with the floppy entered | as in 3 | starts ND-500-MONITOR, its opens of LINKAGE-LOADER:DOM and DESCRIPTION-FILE:DESC give 56B, `DESCRIPTION FILE ERROR: DESCRIPTION-FILE`, exits (sintranx m18) | DIFFERS |
| The same on sintranx m19, users ADA-COMMON (5000 pages) and ADA-TEST (2000) put in the root copy's USERS.JSON | goes on to `Copying compiler and linker loader domains` | `INSTALLATION OF ND-ADA VERSION A00`, `Checking ADA-COMMON is correctly set up`, `Initialising.....`, `Deleting unwanted files (if any) in ADA-COMMON`, then @ with no other text; XX-02D is never asked for | DIFFERS |

**How real SINTRAN finds the installer with the floppy entered** (boot 171 of MON lane low,
2026-12-26: base8 md5 `76b596e9e24c9029ed741b1387aa7eae`, floppy XX-01D md5 `fa0a2c6f...`,
SYSTEM; `ENTER-DIRECTORY,,FLOPPY-DISC-1,0` enters it as DIR INDEX 40). The install itself did
not run in this boot, and it made no files (only SYSTEM-OUTPUT-1:SYMB and PMA-ERS-BUFFER:DATA grew).

| Typed at @ | Real SINTRAN answer |
|---|---|
| `INSTALL-ADA-A00` | `NO SUCH FILE NAME` |
| `IN-ADA-A00` | `NO SUCH FILE NAME` |
| `(FLOPPY-USER)INSTALL-ADA-A00` | `NO SPACE IN DEFAULT DIRECTORIES` |
| `LIST-FILES INSTALL-,,` | nothing listed |
| `LIST-FILES (FLOPPY-USER)INSTALL-,,` | `NO SPACE IN DEFAULT DIRECTORIES` |
| `LIST-FILES (10745A00-XX-01D:FLOPPY-USER)INSTALL-,,` | `FILE 0 : (10745A00-XX-01D:FLOPPY-USER)INSTALL-ADA-A00:PROG;1` |
| `FILE-STATISTICS (FLOPPY-USER)DESCRIPTION-FILE:DESC,TERMINAL` | `NO SPACE IN DEFAULT DIRECTORIES` |
| `ND`, then `LIST-DOMAINS` | `ND-500/5000 MONITOR Version J04 88. 6.16 / 88. 8.17`, then `NO SUCH COMMAND OR DOMAIN` |

So on real SINTRAN the installer must be named with the volume, as in section 3. The run with
the full name on this base is still to do.

**The sintranx m19 run** (sintranx 22e5102, ndmonlib 4a34b1c, 2026-12-26, a fresh private copy of
the test root, SYSTEM; WSL `~/app-keep/sys-ada19-m19`). Typed:
`ENTER-DIRECTORY 10745A00-XX-01D,FLOPPY-DISC-1,0`, `(10745A00-XX-01D:FLOPPY-USER)INSTALL-ADA-A00`,
RETURN at the IMPORTANT NOTE. The lines above are from its `n.txt`. Inside, the installer runs
ND-500-MONITOR, which prints `ND-500/5000 MONITOR Version J04 88. 6.16 / 88. 8.17`, then
`DESCRIPTION FILE ERROR: DESCRIPTION-FILE`, and exits (text rebuilt from the A register of each
2B OutByte call in that run's ND-500-MONITOR log, bit 7 cleared). In the same log two 50B
OpenFile calls end with error 56B (no such file); the application lane reads their names, two
bytes at a time, as LINKAGE-LOADER:DOM and DESCRIPTION-FILE:DESC (the names were not rebuilt for
this page). Which files real SINTRAN finds for those two
names is row MLA-ADA / boot 171.

Files the sintranx run made (from the root's file list before and after):

| User | File | Bytes | md5 |
|---|---|---|---|
| ADA-COMMON | ADA-INST-DD-A00:PROG | 219856 | `62d9d691a9e272735c0ed9586f57cd8e` |
| ADA-COMMON | X-COM-SCRATCH--X:0123 | 0 | - |
| SYSTEM | INSTALL-ADA:TEMP | 286 | `6a955cab93319b0b40dcfc6fa90cecb8` |
| SYSTEM | TERM-HANDLING:SAVE | 29 | `ecd065aa4f22b25905ed09d604ee2a7e` |
| SYSTEM | X-COM-36:MODE | 73 | not read for this page |
| SYSTEM | X-COM-36:SAVE | 66814 | `19736d8ef32f8ea4cae232ceab865842` |

USERS.JSON changed; nothing removed; no compiler files made.

## 7. Known problems

- Plan question 46 (new-planc test-system-layout page): unreserved pages of the sintranx test root.
- On a pack without the reentrant monitor and the Linkage-Loader, three
  `NO SUCH FILE NAME` for `"ADA-LILO:PSEG"`, `:DSEG`, `:LINK` and no compiler, but INSTALLATION
  COMPLETE is still printed.

## 8. Not measured yet

- The user each file was made on, and every md5.
- The full question list word for word.
- A real-SINTRAN run with the full installer name `(10745A00-XX-01D:FLOPPY-USER)INSTALL-ADA-A00`
  and the before/after file diff kept. Boot 171 used the short names only (table in section 6).
- Where real SINTRAN finds DESCRIPTION-FILE when the installer runs the ND-500 monitor.

## 9. Sources

- new-planc repository, `docs/measurements/test-system-layout-2026-12-13.md`, "Phase 3: the two
  Ada installers" (2026-12-23), runs A and B.
- new-planc repository, `docs/measurements/ada-install-2026-12-01.md` sections 2-3 (measured by the nd-lang session).
- new-planc repository, `tools/image/lane2-commands/MLA-ADA.cmds`.
- WSL `~/mlow-keep/b171-transcript.txt`, `b171-session.log`, `b171-files-diff.txt`, `b171-images.txt` (boot 171, read for this page).
- WSL `~/app-keep/sys-ada19-m19` (sintranx m19 run: n.txt, out.txt, before.txt, after.txt, MON logs).
