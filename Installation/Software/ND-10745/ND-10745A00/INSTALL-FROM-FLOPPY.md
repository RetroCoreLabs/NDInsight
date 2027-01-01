# Installing ND-Ada A00 from floppy

> Status: COMPLETE on real SINTRAN (installed, a small program compiled). sintranx: PARTIAL (stops before copying, in the ND-500 monitor).
> Version page: [README.md](README.md) - Product: [../README.md](../README.md) - Tool data: [../TOOLCHAIN.md](../TOOLCHAIN.md)

"Real SINTRAN" on this page is SINTRAN III VSX/500 L running on the nd100x emulator; sintranx is a program that
runs SINTRAN programs on a PC.

## 1. The floppies

| Volume name | Catalogue id | Image md5 | Disk |
|---|---|---|---|
| `10745A00-XX-01D` | `nd-10745-a00-d1-fa0a2c6f` | `fa0a2c6f13e0efd3d821e8f589933b0c` | 1 of 2 (INSTALL-ADA-A00, ADA-INST-DD-A00, the compiler) |
| `10745A00-XX-02D` | `nd-10745-a00-d2-0cf0bd0a` | `0cf0bd0aed1791ead95fbc26614e03f2` | 2 of 2 |

Installer: `(FLOPPY-USER)INSTALL-ADA-A00:PROG` on XX-01D.

## 2. Before you start

- **Products that must be installed first:** the ND-500 monitor as a reentrant program (J04 here) and the
  Linkage-Loader (H02 here). Without them the installer still prints INSTALLATION COMPLETE but makes no
  compiler (it hides the ND-500 monitor's output).
- **Users:** ADA-COMMON (5000 pages) and ADA-TEST (2000 pages), made with `ndtool --useradd`
  on the disk image.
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

Every other question: RETURN. The full word-for-word list of questions is not kept; these are the main lines.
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
| not measured yet | ADA-COMPILER-A00:PSEG / :DSEG / :LINK | 183 / 133 / 19 pages |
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

| Step | Real SINTRAN | sintranx | Same? |
|---|---|---|---|
| Installer without user ADA-COMMON | the IMPORTANT NOTE and the question, `There is no user ADA-COMMON`, @ | the same | SAME |
| Installer with ADA-COMMON, no floppy | `DIRECTORY NOT ENTERED`, NO SUCH PAGE | `There are only 0 pages instead of 70` | DIFFERS |
| Installer with the floppy entered, users ADA-COMMON (5000 pages) and ADA-TEST (2000) | as in 3: goes on to `Copying compiler and linker loader domains` | `INSTALLATION OF ND-ADA VERSION A00`, `Checking ADA-COMMON is correctly set up`, `Initialising.....`, `Deleting unwanted files (if any) in ADA-COMMON`, then @ with no other text; XX-02D is never asked for | DIFFERS |

On sintranx the installer runs ND-500-MONITOR inside; it prints
`DESCRIPTION FILE ERROR: DESCRIPTION-FILE` and exits. Two opens before that, of LINKAGE-LOADER:DOM and
DESCRIPTION-FILE:DESC, end with error 56B (no such file). Files the sintranx run made:

| User | File | Bytes | md5 |
|---|---|---|---|
| ADA-COMMON | ADA-INST-DD-A00:PROG | 219856 | `62d9d691a9e272735c0ed9586f57cd8e` |
| ADA-COMMON | X-COM-SCRATCH--X:0123 | 0 | - |
| SYSTEM | INSTALL-ADA:TEMP | 286 | `6a955cab93319b0b40dcfc6fa90cecb8` |
| SYSTEM | TERM-HANDLING:SAVE | 29 | `ecd065aa4f22b25905ed09d604ee2a7e` |
| SYSTEM | X-COM-36:MODE | 73 | not measured yet |
| SYSTEM | X-COM-36:SAVE | 66814 | `19736d8ef32f8ea4cae232ceab865842` |

**How real SINTRAN finds the installer with the floppy entered** (as DIR INDEX 40):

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

So on real SINTRAN the installer must be named with the volume, as in section 3.

## 7. Known problems

- On a pack without the reentrant monitor and the Linkage-Loader, three
  `NO SUCH FILE NAME` for `"ADA-LILO:PSEG"`, `:DSEG`, `:LINK` and no compiler, but INSTALLATION
  COMPLETE is still printed.

## 8. Not measured yet

- The user each file was made on, and every md5.
- The full question list word for word.
- Where real SINTRAN finds DESCRIPTION-FILE when the installer runs the ND-500 monitor.

## 9. Sources

- norskdata-software-archive `catalog/floppies.json` (the floppy records).
- The installer's own text, file `INSTALL-ADA-A00:PROG` on XX-01D.
