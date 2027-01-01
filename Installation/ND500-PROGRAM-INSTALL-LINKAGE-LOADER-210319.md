# Installing an ND-500 Program Product on SINTRAN III VSX/500 L

**Worked example**: ND-500 LINKAGE-LOADER, product number 210319, distribution floppy
`210319H02-XX-01D`.

This page explains what an ND-500 product is made of, the three ways to put this one on a pack, and what
can go wrong. Every command is traced to a manual, a repo document, or a listing shown below. Anything
not traceable is marked UNVERIFIED.

**See also**:

- [Software/ND-210319/ND-210319H02/INSTALL-FROM-FLOPPY.md](Software/ND-210319/ND-210319H02/INSTALL-FROM-FLOPPY.md)
  - the installer's questions and answers, one by one.
- [INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md](INSTALL-ND-LINKAGE-LOADER-AND-BACKUP-SYSTEM.md)
  - the same product and the Backup System, with the pitfalls seen (called G1, G2, ... there).
- [ND-500-MON Setup and Operations Guide](../Reference-Manuals/500/ND-500-MON-SETUP-AND-OPERATIONS-GUIDE.md)
  - domains, PLACE-DOMAIN, standard domains, swap files ("the guide" below).

---

## 1. The floppy

An image of this floppy is 1,310,720 bytes (norskdata-software-archive, catalogue id
`nd-210319-h02-d1-016307c9`). Its volume label and files, as `ndtool -t` lists them:

```
Volume: 210319H02-XX-01D

USER: FLOPPY-USER
  [0000]  1988-03-03 17:49:34  (FLOPPY-USER)IN-NLL-XX-H02:PROG;1    194484 bytes   66 pages
  [0001]  1988-03-03 17:50:13  (FLOPPY-USER)IN-NLL-XX-H02:XCOM;1     26030 bytes   13 pages
  [0002]  1988-03-03 17:50:24  (FLOPPY-USER)IN-NLL-XX-H02:INIT;1     15514 bytes    8 pages
  [0003]  1988-03-03 17:50:36  (FLOPPY-USER)DESCRIPTION-FILE:DESC;1  22528 bytes    8 pages
  [0004]  1988-03-03 17:50:44  (FLOPPY-USER)LINKAGE-LOAD-H02:PSEG;1 123989 bytes   61 pages
  [0005]  1988-03-03 17:51:30  (FLOPPY-USER)LINKAGE-LOAD-H02:DSEG;1 2184977 bytes  44 pages
  [0006]  1988-03-03 17:52:13  (FLOPPY-USER)LINKAGE-LOAD-H02:LINK;1      0 bytes    0 pages
  [0007]  1988-03-03 17:52:15  (FLOPPY-USER)LINKAGE-LOAD-H02:UTIL;1   2440 bytes    2 pages
```

**ND documents that name product 210319**:

- `Installation/Installation-Description/ND-211049-1-EN.md`
  (lists 210319 LINKAGE-LOADER for ND-500 as a required product)
- `Installation/Installation-Description/ND-210895-2-EN.md`
  (lists `210319H` LINKAGE-LOADER for ND-500)
- `Installation/Installation-Description/ND-211114-1-EN.md`
  (requires Linkage Loader version H or later)
- `Installation/Installation-Description/ND-895067-2-EN.md`
- `Reference-Manuals/500/ND-500-MON-SETUP-AND-OPERATIONS-GUIDE.md`

---

## 2. What an ND-500 program product consists of

From `ND-500-MON-SETUP-AND-OPERATIONS-GUIDE.md` section 3.0, which cites manual ND-60.136.04A
chapter 2:

- The executable unit is a **DOMAIN**, not a file. "For practical purposes a domain may be
  considered equivalent to a program."
- A domain is made of 1 to 32 **segments**. Each segment is a set of SINTRAN files sharing one
  name:
  - `:PSEG` - the instruction (program) segment. Read-only at run time, read directly from the
    file, never written back, needs no swap-file space.
  - `:DSEG` - the data segment.
  - `:LINK` - used only during loading and by the symbolic debugger, not at run time.
- **A domain is NOT a file.** The segment tables for all domains of one user live in that user's
  `DESCRIPTION-FILE:DESC`. There is no "program file" to run - you name the domain and the
  Monitor resolves it.
- Each user has their own description file, up to 256 domains. Domain names are 1 to 16
  characters, alphanumeric or hyphen.
- Compiler output before loading is an `:NRF` relocatable file. NLL turns `:NRF` into
  `:PSEG` / `:DSEG` / `:LINK` plus a description-file entry.

So for product 210319 the actual product is the four files
`LINKAGE-LOAD-H02:PSEG` / `:DSEG` / `:LINK` / `:UTIL` plus the `DESCRIPTION-FILE:DESC` entry that
names the domain. `:UTIL` is not a domain segment type from the manual list. What `:UTIL` contains is
not known; the installer copies it to user UTILITY.

`IN-NLL-XX-H02:PROG` / `:XCOM` / `:INIT` are the ND-100 installer program and its data, not part
of the delivered ND-500 product.

**Where each file must end up**:

| File | Destination |
|------|-------------|
| `LINKAGE-LOAD-H02:PSEG` / `:DSEG` / `:LINK` | user `DOMAIN-USER` (installer default) |
| `DESCRIPTION-FILE:DESC` entry for domain `LINKAGE-LOAD-H02` | user `DOMAIN-USER` |
| `LINKAGE-LOAD-H02:UTIL` | user `UTILITY` |
| Standard-domain name `LINKAGE-LOADER` | ND-500 Monitor standard-domain table (SYSTEM only) |

---

## 3. What to look for on the pack first

List the users and files of the pack (`LIST-FILES`, or `ndtool -u` and `ndtool -t` on an image):

- **The Backup System**: `(UTILITY)BACKUP-SERV-I02:PROG`, `(UTILITY)BACKUP-SYS-I02:PROG`,
  `(SYSTEM)BACKUP-LOAD-I:MODE` or a later version. Without it the installer stops.
- **Users `DOMAIN-USER` and `UTILITY`** with free pages.
- **A half done install.** If `(UTILITY)LINKAGE-LOAD-H02:UTIL`, `(SYSTEM)IN-NLL-XX-H02:INST` and
  `(SYSTEM)IN-NLL-XX-H02:LOGG` are there but `DOMAIN-USER` has **0 files**, an earlier run of the
  installer reported success and copied no domain (G12). Use route B or C.
- **The ND-500 Monitor**: `(SYSTEM)ND-500-MON-J:PROG`, `(SYSTEM)SWAPPER-K:PSEG`,
  `(SYSTEM)SWAPPER-K:DSEG`, `(SYSTEM)CONTROL-STORE:DATA`.
- **The boot files** `HENT-MODE:MODE`, `LOAD-MODE:BATC` and `ND500-HENT` on SYSTEM (section 6). A
  pack can lack all three; then they have to be made.

---

## 4. Prerequisites

| Prerequisite | Command if missing |
|---|---|
| ND-500 Monitor, swapper and control store | not covered here |
| Backup System installed | install it FIRST ([Backup-System I05](Software/ND-210337/ND-210337I05/INSTALL-FROM-FLOPPY.md)) |
| User `DOMAIN-USER` with space | `CREATE-USER DOMAIN-USER` then `GIVE-USER-SPACE DOMAIN-USER, 1000` |
| User `UTILITY` with >= 177 free pages | `GIVE-USER-SPACE UTILITY, 500` |
| Free pages on SYSTEM | `GIVE-USER-SPACE SYSTEM, <n>` |
| Logged in as SYSTEM | required for `DEFINE-STANDARD-DOMAIN` (SYSTEM only, guide section 4.1) |
| A swap file defined | `CREATE-FILE` contiguous, then `DEFINE-SWAP-FILE <name>` (guide section 2.5). The definition survives a warm start, not a cold start. |

The guide states that the swapper is normally loaded automatically on the first ND-500 process.

**Syntax reminders**:

- `@` is the SINTRAN PROMPT. Do not type it at the terminal. Inside a `:MODE` or `:BATC` file the
  `@` IS part of each line.
- Double quotes mean "create this". They wrap the ENTIRE specification INCLUDING the `(USER)`
  prefix: `"(DOMAIN-USER)LINKAGE-LOAD-H02"`, never `(DOMAIN-USER)"LINKAGE-LOAD-H02"`.
- Command-name abbreviation is character-PREFIX per name part.

---

## 5. Install procedure

### 5.0 Mount the distribution floppy

Put the floppy in the drive, then in SINTRAN, logged in as SYSTEM:

```
ENTER-DIRECTORY
DIRECTORY NAME:                       (empty CR - taken from the floppy label)
DEVICE NAME: FLOPPY-DISC-1
DEVICE UNIT: 0
```

Verify:

```
LIST-DIRECTORIES-ENTERED
LIST-FILES (210319H02-XX-01D:FLOPPY-USER)LINKAGE
```

Expect `DIR INDEX nn : FLOPPY-DISC-1 UNIT 0 : 210319H02-XX-01D`.

### 5.1 Route A - run the product installer (the way ND intended)

```
(210319H02-XX-01D:FLOPPY-USER)IN-NLL-XX-H02:PROG
```

The installer presents a 5-module menu that **must be run in order 1 to 5**:

```
1  Get start information       (which users get the domain / utility files:
                               defaults DOMAIN-USER and UTILITY)
2  Delete product files        (strict YES/NO answers)
3  Check environment and resources
4  Copy product files          (only allowed after module 3 says environment OK)
5  Exit program
```

A prompt reading `(default: X)` wants a VALUE, and
plain CR accepts the default - answering `y` there is taken as a literal user name and terminates
the installer. Module 2's questions insist on real `YES` / `NO`.

**Verify module 4 before believing `INSTALLATION FINISHED`:**

```
LIST-FILES (DOMAIN-USER)
```

If that listing is empty, module 4 failed silently. Go to route B.

### 5.2 Route B - install from the floppy by hand

The floppy is itself a complete, runnable NLL installation under FLOPPY-USER: it carries a
`DESCRIPTION-FILE:DESC` plus the `:PSEG` / `:DSEG` / `:LINK` files. So NLL can be started from
the floppy and told to copy itself onto the disk.

Log in as the user who should OWN the loader. Domains on SYSTEM are found automatically for every
user, so SYSTEM avoids needing a standard domain at all; the installer's own convention is
DOMAIN-USER.

```
ND-500
N500: RECOVER-DOMAIN (210319H02-XX-01D:FLOPPY-USER)LINKAGE-LOAD-H02
NLL: COPY-DOMAIN (210319H02-XX-01D:FLOPPY-USER)LINKAGE-LOAD-H02,"LINKAGE-LOAD-H02"
NLL: LIST-DOMAIN
NLL: EXIT
```

`COPY-DOMAIN` with a quoted destination creates a new domain, and the destination always lands on
the CURRENT user - no user prefix is allowed on it (guide section 3.3, manual section 6.1.8).
Entering NLL creates the current user's `DESCRIPTION-FILE:DESC` if it is missing.

Test the local copy with the floppy no longer involved:

```
N500: LINKAGE-LOAD-H02
NLL: EXIT
```

Then, as SYSTEM, give it the short name:

```
N500: DEFINE-STANDARD-DOMAIN LINKAGE-LOADER (DOMAIN-USER)LINKAGE-LOAD-H02
```

(Drop the `(DOMAIN-USER)` prefix if the owner is SYSTEM.) `DEFINE-STANDARD-DOMAIN` is user SYSTEM
only.

Release the floppy:

```
RELEASE-DIRECTORY 210319H02-XX-01D
```

Status of route B: the commands come from manual ND-60.136.04A sections 6.1.8, 8.1.1 and 8.1.2. Seen on
the RetroCore emulator: with the floppy entered, `PLACE-DOMAIN (210319H02-XX-01D:FLOPPY-USER)LINKAGE-LOAD-H02`
and `RUN` start the loader from the floppy, and `COPY-DOMAIN` works from its prompt. The sequence above,
with `RECOVER-DOMAIN` and from start to end, is UNVERIFIED.

### 5.3 Route C - place the files with ndtool, offline

`ndtool` (from norskdata-ndfs) can write files straight into a disk image, without the floppy device.
Extract from the floppy image, then put into the pack image. **The emulator must be STOPPED** while
writing.

```
ndtool -x -o nll <floppy.img>

ndtool --put nll/LINKAGE-LOAD-H02.PSEG DOMAIN-USER/LINKAGE-LOAD-H02:PSEG <pack.img>
ndtool --put nll/LINKAGE-LOAD-H02.DSEG DOMAIN-USER/LINKAGE-LOAD-H02:DSEG <pack.img>
ndtool --put nll/LINKAGE-LOAD-H02.LINK DOMAIN-USER/LINKAGE-LOAD-H02:LINK <pack.img>
ndtool --put nll/DESCRIPTION-FILE.DESC DOMAIN-USER/DESCRIPTION-FILE:DESC <pack.img>

ndtool --chmod "PUBLIC+R" DOMAIN-USER/LINKAGE-LOAD-H02:PSEG <pack.img>
```

Repeat `--chmod` for every file copied in.

**This places the files, but it is NOT a complete install:**

- **The description file on the floppy names its own directory.** Its segment entries carry the prefix
  `(210319H02:FLOPPY-USER)`. Copied to another user, the domain lists and resolves, but the later open of
  `:PSEG` / `:DSEG` goes to a directory that is not on the pack. Either keep the floppy entered and place
  the domain from there (route B), or make the entry with `COPY-DOMAIN`.
- `--put` leaves the new file `PUBLIC=NONE`, which produces `NOT READ ACCESS` for any non-owner.
  Always follow with `--chmod 'PUBLIC+R'`.
- ndtool writes sparse files FULL. `LINKAGE-LOAD-H02:DSEG` is 2,184,977 bytes logical but only 44
  pages on the floppy; the copy becomes 1067 pages. With 1000 pages reserved for DOMAIN-USER
  **the copy overflows the quota.** Raise it first with `ndtool --quotaadd DOMAIN-USER <pages>`.
- The path form is `USER/NAME:TYPE` with a slash. The `(USER)NAME:TYPE` form MANGLES
  the name - do not use it.
- Run `ndtool --fsck` before and after, and compare. A pack that SINTRAN runs well on can have errors
  already (for example a cross-link or a free-but-referenced block).
- Copying `DESCRIPTION-FILE:DESC` wholesale brings the FLOPPY user's whole domain table with it.
  For a user who already has domains it overwrites them: there is one description file per user.

`DEFINE-STANDARD-DOMAIN` cannot be done by ndtool at all - the standard-domain table is a Monitor
run-time table, so that step always happens inside the running system.

---

## 6. Persistence - what does not survive a restart

The standard-domain table "survives a warm start but not a cold start" (guide section 4.1). The
domain files themselves are ordinary SINTRAN files and do survive.

So after every COLD start the standard-domain definition must be re-issued. The ND convention,
per the installer's own closing message:

```
Append to the ND500-HENT file on user SYSTEM:

@ND-500-MONITOR
DEFINE-STANDARD-DOMAIN LINKAGE-LOADER (DOMAIN-USER)LINKAGE-LOAD-H02
```

If the pack has no `ND500-HENT` file and no `HENT-MODE:MODE`, they must be
created and wired into the boot chain. `HENT-MODE:MODE` is the cold-start mode file;
`LOAD-MODE:BATC` is the warm-start batch file
(`Operations/SINTRAN/ND-30.003.007 EN SINTRAN III System Supervisor.md`, appendix H).

UNVERIFIED: whether `ND500-HENT` is meant to be a `:MODE` file invoked from `HENT-MODE:MODE`, or
a separate file with its own invocation. The installer message quotes the name without a type.

Inside a `:MODE` file every SINTRAN command line carries its own `@`, and a `:BATC` file
starts logged out so it must `@ENTER SYSTEM,...` and end with `@EXIT`.

---

## 7. How ND-500 install differs from ND-100 install

| | ND-100 product | ND-500 product |
|---|---|---|
| Delivered artefact | `:PROG` (runnable file) or `:BPUN` (binary punch) | a DOMAIN: `:PSEG` + `:DSEG` + `:LINK` plus a `DESCRIPTION-FILE:DESC` entry |
| How it is made runnable by name | `DUMP-PROGRAM-REENTRANT` (or prompted `DUMP-REENTRANT` for `:BPUN`, which needs start/restart addresses) into the segment file | `DEFINE-STANDARD-DOMAIN` in the ND-500 Monitor, SYSTEM only |
| Where "installed" state lives | the segment file `SEGFIL0:DATA`, plus RT-LOADER segments | the user's description file (on disk) plus the Monitor's standard-domain table (in memory) |
| Loader used to build it | `RT-LOADER` / `BRF-LINKER` from `:BRF` | `ND-500-LINKAGE-LOADER` from `:NRF` |
| Cold-start rebuild | `HENT-MODE:MODE` re-runs the RT-LOADER loads and reentrant dumps | re-issue `DEFINE-STANDARD-DOMAIN` (the segment FILES persist; only the name table is lost) |
| Namespace | one system-wide reentrant-subsystem name space | per-user domain namespace, up to 256 domains per user |
| Invocation | `@NAME` at the SINTRAN prompt | `@ND-500 NAME`, or `NAME` at the `N500:` prompt |
| Verification | `LIST-REENTRANT` | `LIST-DOMAIN`, `LIST-STANDARD-DOMAINS`, `WRITE-DOMAIN-STATUS` |

The practical consequence: **segment-file space can never explain a missing ND-500 domain.**
Segment files are an ND-100 reentrant mechanism; the NLL install never touches them. It copies
plain files and defines a standard domain.

Note that a real product install mixes both worlds - product 210319 ships an ND-100 installer
program (`IN-NLL-XX-H02:PROG`) that installs an ND-500 domain, and its prerequisite (the Backup
System) is a pure ND-100 product installed with `DUMP-PROGRAM-REENTRANT`.

---

## 8. What could go wrong

These errors were all seen during installs, unless marked otherwise.

1. **`TOO LONG PARAMETER` from `@ND-500-LINKAGE-LOADER`.** Misleading. With no standard domain
   defined the name is treated as a domain name, and domain names are limited to 16 characters -
   `ND-500-LINKAGE-LOADER` is 21. It says nothing about the product being missing. The honest
   probe is `N500: LINKAGE-LOADER`, which answers
   `DESCRIPTION FILE ERROR: DESCRIPTION-FILE / NO SUCH FILE NAME` when NLL has never been
   installed for that user.

2. **Module 4 reports success and copies nothing.** The installer prints
   `Copying the domain ...`, `COPYING FINISHED` and
   `Defining the domain: LINKAGE-LOADER as a standard-domain` with no error, yet DOMAIN-USER has
   0 files. The message is printed BEFORE the work and the result is not checked. Always
   verify with `LIST-FILES (DOMAIN-USER)`. The root cause is not known.

3. **`User DOMAIN-USER does not exist!` aborts the whole installer.** It re-prompts once then
   quits with `YOU HAVE ABORTED THE PROGRAM`. Create the user with pages first.

4. **`The subsystem BACKUP-SYSTEM is not found.` / `The environment is NOT OK.`** Module 3 fails
   hard if the Backup System is not installed. Install it first.

5. **`Illegal user name` / `User 'y' don't exist` then termination.** A `(default: X)` prompt was
   answered `y`. Those prompts want a value; CR accepts the default.

6. **`NOT REQUIRED ACCESS TO SEGMENT` on RECOVER-DOMAIN.** File access on the segment files. Fix
   with `SET-FILE-ACCESS` on the `:PSEG` and `:DSEG` (RW needed on `:DSEG` if the data segment
   swaps away from its original file). Documented in ND-60.136.04A chapter 14. The ndtool
   equivalent of this failure is `--put` leaving `PUBLIC=NONE`.

7. **`NO SUCH (AMBIGUOUS) DOMAIN ON THE SPECIFIED USER`.** The domain name inside the floppy's
   description file differs from the file name. Run
   `N500: LIST-DOMAIN (210319H02-XX-01D:FLOPPY-USER)` to see the real name.

8. **Quota overflow when using ndtool.** See section 5.3.

9. **Directory-prefix abbreviation quirks.** `(21:fl)` worked with one floppy entered; `(21-fl)`
   gave `NO SUCH USER NAME IN MAIN DIRECTORY` (hyphen instead of colon). With two product
   floppies entered, the second needed a longer prefix. Also `LIST-DIRECTORIES-ENTERED` takes a
   directory NAME, so a parenthesized spec gives `ILLEGAL CHARACTER IN PARAMETER`.

10. **Cold start silently loses the loader.** Everything works until the next cold start, then
    `LINKAGE-LOADER` stops resolving because the standard-domain table is empty. The files are
    still there. See section 6.

11. **Leftover installer files.** `(SYSTEM)IN-NLL-XX-H02:LOGG` and `:INST` must be deleted by
    hand.

---

## 9. Not known

- What `LINKAGE-LOAD-H02:UTIL` is for.
- Whether `ND500-HENT` is a `:MODE` file and how it is chained from `HENT-MODE:MODE`.
- The root cause of the silent module 4 failure.
- Route B, from start to end, on a running machine.
