# Installing User Environment C03 from floppy

> Status: COMPLETE on real SINTRAN (ran to "installation is complete", profile server started; boot 248 again ran all three floppies to "UE P.server is started", see 6).
> sintranx: PARTIAL (stops early, see 6; the m19 run used the C02 floppy).
> Product: [../README.md](../README.md)

## 1. The floppies

| Volume name | Catalogue id | Image md5 | Disk |
|---|---|---|---|
| `210518C03-SW-01D` | `nd-210518-c03-d1-a1fe302f` | `a1fe302fe2d656c4cc367fca0d72c6d8` | installer and Swedish files |
| `210518C03-XX-01D` | `nd-210518-c03-d1-5099fea7` | `5099fea74a07601fcb31d6917a4e3acb` | 1 of 2 |
| `210518C03-XX-02D` | `nd-210518-c03-d2-405c37ac` | `405c37aca2c8374782d8353d5329806a` | 2 of 2 |

The catalogue holds a second image of each volume (`a218277b`, `ad6bb6e7`, `523a645f`); those
were not used. Installer: `(FLOPPY-USER)UE-INSTALL-C01:PROG` on SW-01D.

## 2. Before you start

- **Pack:** by file list the same as nd100x's own `ND5000.IMG` (md5 starts `7fa5fbba`); that the
  run started from byte for byte that file is not measured.
- **Logged in as:** SYSTEM, terminal type 93.
- **Space:** the installer asks for 1230 pages for user USER-ENVIRONMENT (typed at its prompt, below).

## 3. What was typed, and every question with its answer

```
@SET-TERMINAL-TYPE ,93
@ENTER-DIRECTORY 210518C03-SW-01D,FLOPPY-DISC-1,0
@COPY-FILE "(SYSTEM)UE-INSTALL-C01:PROG",(210518C03-SW-01D:FLOPPY-USER)UE-INSTALL-C01:PROG
@(SYSTEM)UE-INSTALL-C01
  ** Please wait, starting the installation procedure **                 -> RETURN
Select A or B  (default: A) ? @:                                         -> A
Do you want to go on with the installation procedure (default: Yes)? @:  -> RETURN
Do you want to install the Menu Editor (default: Yes)? @:                -> RETURN
Do you want to install the UE program library (default: Yes)? @:         -> RETURN
Do you want the Profile Server segment to be fixed (default: No)? @:     -> RETURN
Type a number from 1 to 63 (or 9999)  (default: 7)?:                     -> RETURN
If no auto reset is wanted, then type: 9999 (default: 20 min.):          -> RETURN
Do you want this option (default: No)? @:                                -> RETURN
Do you want to stop and do the reconfiguration (default: Yes) ? @:       -> N
Do you want these functions, press ? for more info (default: Yes)? @:    -> RETURN
Do you want this function (default: No)? @:                              -> RETURN
type the name of the directory, else type RETURN @:                      -> RETURN
Type RETURN when finished @:     -> @GIVE-USER-SPACE PACK-ONE:USER-ENVIRONMENT 1230
Type RETURN when finished @:                                             -> RETURN
Type "CR" and remove floppy 210518C03-SW from station 1 unit 0           -> (XX-01D put in) RETURN
Insert floppy 210518C03-XX-01 in floppy station 1 unit 0 and type "CR".  -> RETURN
Type "CR" and remove floppy 210518C03-XX-01D from station 1 unit 0       -> (XX-02D put in) RETURN
Insert floppy 210518C03-XX-02 in floppy station 1 unit 0 and type "CR".  -> RETURN
Type "CR" and remove floppy 210518C03-XX-02D from station 1 unit 0       -> RETURN
Type "return" to continue. @:                                            -> RETURN
Do you want to enable UE on all of the terminals (default: Yes)? @:      -> N
Logical terminal number (decimal). Type RETURN when finished. @:         -> RETURN
Type "return" when you have read this. @:                                -> RETURN
Type "return" when you have read this @:                                 -> RETURN
```

The floppies were changed on nd100x through its pipe control line (`\377mount 0 <image>`).
The installer then types `@UE-FUNC-C START` itself and prints
"The UE Profile server (RT-program) will be started" and "UE P.server is started".

## 4. Files the install made

38 new files, found by comparing the pack's file list with the base image:

| User | Files |
|---|---|
| SYSTEM (6) | UE-INSTALL-C01:PROG, UE-INSTALL-C:PROG, UE-INSTALL-C:COM, UE-ERMSG-EN-D00:ERR, UE-ERMSG-SW-D00:ERR, UEER-RENAME-D00 |
| USER-ENVIRONMENT (32) | names not measured yet (the pack was not kept) |

Sizes and md5: not measured yet.

## 5. How to check it worked

- `LIST-RT-PROGRAMS,,TERMINAL` shows `UEXPS 15123B 65 RTWAIT` (the profile server).
- `(USER-ENVIRONMENT)UE-RUN-C03` as SYSTEM, not logged in through UE, prints (Swedish)
  "Tyvarr - Denna funktion ar inte tillganglig, da du INTE arbetar i (inloggad pa) USER
  ENVIRONMENT." (the screen has the Swedish letters), then `--EXIT--`, and the terminal is logged
  out. That is the expected answer for a user not logged in through UE.

## 6. Real SINTRAN and sintranx

sintranx 37e9a00 (ndmonlib 1c31bb6), 2026-12-23, same floppies and answers:

| Case | Real SINTRAN (lane 2) | sintranx | Same? |
|---|---|---|---|
| Root that already has UE | questions as above up to "Deleting old UE version files"; `CREATE-FILE UE-INSTALL-C:PROG 0` gives FILE ALREADY EXISTS, with the command line echoed | the same questions, FILE ALREADY EXISTS without the echo line | SAME, form DIFFERS |
| Next step | lists the 7 files it keeps, `Type "return" to continue @:` | stops at MON 317B `LIST-FILE,,,,` ("not built here") | DIFFERS |
| Root with no UE | through `@CREATE-USER USER-ENVIRONMENT` and "requires approx. 1230 pages"; then the USER 9 block and "1230 more pages must be given" | stops at MON 317B `USER-STATISTICS PACK-ONE:USER-ENVIRONMENT,,,` | DIFFERS |
| Profile server after install | running | "Profile server not available / Unknown name" (test root, not installed by this run) | not comparable |

Later sintranx runs:

- **NOTIS lane, sintranx runs sue3 .. sue7** (WSL `~/notis-lane/sx/sue3` .. `sue7`: `drive.txt` every
  command and answer, `transcript.bin`, `run.log`, `monlog/`), each with
  `ENTER-DIRECTORY,,FLOPPY-DISC-1,0` and `(210518C03-SW-01D:FLOPPY-USER)UE-INSTALL-C01` (sue7:
  `UE-INST-C07`), RETURN at each question, then ESC. Last lines of each transcript (bit 7 cleared):
  sue3 reaches "Do you want to install the UE program library"; sue5 now gets the USER-STATISTICS
  block and "340 more pages must be given to SINTRAN user PACK-ONE:USER-ENVIRONMENT"; sue4 ends
  with `FATAL-ERROR TERMINATION DISABLED` and a "not measured" line about termination commands;
  sue6 leaves a dump UE-INSTALL-001:DUMP; sue7 ends after the text about UE-INST-ERMSG-C:TEMP.
  Where each of sue4, sue6, sue7 stopped and why was not read for this page.
- The sintranx m19 run of 2026-12-26 used the C02 floppy, not C03: see
  [../ND-210518C02/INSTALL-FROM-FLOPPY.md](../ND-210518C02/INSTALL-FROM-FLOPPY.md).

**Real SINTRAN, boot 169 of MON lane low** (2026-12-26; base8 md5
`76b596e9e24c9029ed741b1387aa7eae`, floppy SW-01D md5 `a1fe302f...`, SYSTEM; WSL
`~/mlow-keep/b169-*`). `(210518C03-SW-01D:FLOPPY-USER)UE-INSTALL-C01` started (`** Please wait,
starting the installation procedure **`), then printed `Unknown terminal type. Some terminal
types:` and asked `Terminal type:` again and again; the row typed no number (an `N` gave
`Non-digits given, retype answer!`). It ended looping on `Do you really want to escape the
installation procedure?`. No install. Unlike the full run in section 3, this boot did not type
`SET-TERMINAL-TYPE ,93` first. Files made in SYSTEM: UE-INSTALL-C:PROG (151062 bytes, 45 pages),
UE-INSTALL-C:COM (90017 bytes, 44 pages), X-COM-001:MODE (0 bytes), X-COM-001:SAVE (33 pages),
TEMP-FILE-1D:TEMP (0 bytes).

**Real SINTRAN, boot 243 of MON lane low** (2026-12-26; its own base pack, md5
`db22cda7c92bd294a5f6ccf5eb93722b`, with user USER-ENVIRONMENT added beforehand with a quota of 0
pages; floppy SW-01D md5 `a1fe302f...`, SYSTEM; WSL `~/mlow-keep/b243-*`). Boot 233 was the first
try of this row; its rerun is 243. Typed: `ENTER-DIRECTORY,,FLOPPY-DISC-1,0`, then
`(210518C03-SW-01D:FLOPPY-USER)UE-INSTALL-C01`. No terminal type question came (how the terminal
type was set in this pack: not read for this page). The questions came as in section 3 ("Language:
Swedish", "on ND computer no: 100"), every answer RETURN except `N` at the reconfiguration question.
At "1230 more pages must be given" the row typed `@GIVE-USER-SPACE PACK-ONE:USER-ENVIRONMENT 1230`.
The installer then copied the whole first floppy, every file ending `-- OK.`, and printed
`-- Directory 210518C03-SW released.` It then asked `Insert floppy 210518C03-XX-01 in floppy station
1 unit 0 and type "CR".`; the row changed no floppy, so each RETURN gave `DIRECTORY NOT ON SPECIFIED
UNIT` and `Wrong floppy inserted !!!`, and after an ESC it looped on `Do you really want to escape
the installation procedure?`. The install is not finished. Boot 248 runs it with both floppy changes.
New files, from the pack's file list before and after:

| User | File | Bytes | Pages |
|---|---|---|---|
| SYSTEM | X-COM-001:MODE | 113 | 1 |
| SYSTEM | X-COM-001:SAVE | 67280 | 33 |
| SYSTEM | UE-INSTALL-C:PROG | 151062 | 45 |
| SYSTEM | UE-INSTALL-C:COM | 90017 | 44 |
| SYSTEM | UE-TEMP:SYMB | 121 | 2 |
| SYSTEM | UE-ERMSG-EN-D00:ERR | 260096 | 127 |
| SYSTEM | UE-ERMSG-SW-D00:ERR | 324352 | 159 |
| SYSTEM | UEER-RENAME-D00:PROG | 40960 | 20 |
| USER-ENVIRONMENT | UE-LOG-FILE:DATA, UE-USER-PROFILE:DATA, BE-USER-PROFILE:DATA, UE-TERM-PROFILE:DATA, BE-TERM-PROFILE:DATA | 0 each | 0 each |
| USER-ENVIRONMENT | UE-PMAN-SW-C03:CONF | 188664 | 30 |
| USER-ENVIRONMENT | UE-LOGIN-SW-C03:CONF | 143292 | 7 |
| USER-ENVIRONMENT | UE-FUNC-SW-C03:CONF | 159778 | 16 |
| USER-ENVIRONMENT | UE-ME-SW-C03:NDPF | 63488 | 31 |
| USER-ENVIRONMENT | UE-ME-SW-C03:CONF | 158720 | 15 |
| USER-ENVIRONMENT | UE-RSTAT-SW-C03:TEXT | 10278 | 6 |
| USER-ENVIRONMENT | UE-HIERAR-SW-C03:MENU | 37380 | 19 |
| USER-ENVIRONMENT | UE-STDHIE-SW-C03:CONF | 144462 | 8 |
| USER-ENVIRONMENT | UE-STDHIE-SW-C03:NDPF | 20480 | 10 |
| USER-ENVIRONMENT | UE-ACTIV-SW-C02:RPRT (the floppy carries a C02 file here) | 22528 | 11 |

The byte counts of the :CONF files are larger than their page counts times 2048; the list prints
them as they are, the reason was not read for this page. md5 of each file: not measured yet (pack
kept as `b243-pack/`). These are the files of the first floppy only; the full run in section 4
made 38.

**Real SINTRAN, boot 248 of MON lane low: the whole install, all three floppies** (2026-12-26;
the same base pack as boot 243, md5 `db22cda7c92bd294a5f6ccf5eb93722b`, user USER-ENVIRONMENT
there with a quota of 0 pages; SYSTEM; WSL `~/mlow-keep/b248-transcript.txt`,
`b248-files-diff.txt`, pack `b248-pack/`, read for this page).

Typed first: `SET-TERMINAL-TYPE ,93`, `ENTER-DIRECTORY,,FLOPPY-DISC-1,0`, then
`(210518C03-SW-01D:FLOPPY-USER)UE-INSTALL-C01`. The questions and answers were those of section 3
up to the pages question: RETURN at each, `N` at "Do you want to stop and do the reconfiguration",
and `@GIVE-USER-SPACE PACK-ONE:USER-ENVIRONMENT 1230` at "1230 more pages must be given". There
was no directory-name question in this run.

Each floppy, in the order the installer asked for them (the floppies were changed through
nd100x's pipe control line):

| Floppy (md5) | What the installer printed | Files copied |
|---|---|---|
| 210518C03-SW-01D (`a1fe302f...`) | "The UE files will now be copied from the discettes. -- 1.2 Mbyte discette", then `-- Directory 210518C03-SW released.` and `Type "CR" and remove floppy 210518C03-SW` | 13: UE-PMAN-SW-C03:CONF, UE-LOGIN-SW-C03:CONF, UE-FUNC-SW-C03:CONF, UE-ME-SW-C03:NDPF, UE-ME-SW-C03:CONF, UE-RSTAT-SW-C03:TEXT, UE-HIERAR-SW-C03:MENU, UE-STDHIE-SW-C03:CONF, UE-STDHIE-SW-C03:NDPF, UE-ACTIV-SW-C02:RPRT to USER-ENVIRONMENT; UE-ERMSG-EN-D00:ERR, UE-ERMSG-SW-D00:ERR, UEER-RENAME-D00:PROG to SYSTEM |
| 210518C03-XX-01D (`5099fea7...`) | `Insert floppy 210518C03-XX-01 ... and type "CR".` -> RETURN; `-- Directory 210518C03-XX-01D is entered.` ... `released.` | 7: UE-MENU-C00, UE-RUN-C03, UE-LOGIN-C03, UE-PMAN-MAIN-C03, UE-PMAN-EXT-C03, UE-MEUTIL-C03, UE-MEMAIN-C03 (all :PROG) |
| 210518C03-XX-02D (`405c37ac...`) | `Insert floppy 210518C03-XX-02 ...` -> RETURN; `-- Directory 210518C03-XX-02D is entered.`; `-- The file DDBTABLES-E:VTM is not copied (a more recent revision present)`; `released.`; `-- The discettes are copied  -  OK` | 11: NDP-COMPILER-E:PROG, UE-PLIB-P1-C03:BRF, UE-PLIB-D1-C03:BRF, UE-PLIB-P2-C03:BRF, UE-PLIB-D2-C03:BRF, UE-PLIB-P5-C03:NRF, UE-PLIB-D5-C03:NRF, UE-PLIB-C00:IMPT, UE-PLIB-C02:DEFS, UE-PSERVER-C03:PROG, UE-FUNC-C03:PROG |

After the floppies:

```
-- The Swedish texts will now be loaded into the program files.
Type "return" to continue. @:                                            -> RETURN
The Swedish UE files are loaded into the programs and then deleted.
-- The MODE file (USER-ENVIRONMENT)UE-LOAD:MODE contains commands which load and dump the UE system.
-- This is terminal number: 1D.
Do you want to enable UE on all of the terminals (default: Yes)? @:      (no key shown in the transcript; the installer went on)
-- The MODE file (USER-ENVIRONMENT)UE-ENABLE:MODE contains commands which enable the terminals.
-- You may edit this file later on (see the UE Reference Manual, ND-60.194.03, chapter 5.2).
               ** All files are now installed. **
-- If an error occurs later on, then correct the error and execute:
--    @MODE (user-environment)ue-load:mode,,,
--    @UE-FUNC-C START
Type "return" when you have read this. @:                                -> RETURN
      ** The UE system will now be loaded and dumped reentrant. **
@UE-FUNC-C START    The UE Profile server (RT-program) will be started.
1988-12-16 10:00:27 UE P.server is started
-- The specified terminals will now be enabled for the User-Environment.
USER-BREAK TERMINATION DISABLED
FATAL-ERROR TERMINATION DISABLED
-- You must update your HENT-MODE and LOAD-MODE job files.
-- Insert in the HENT-MODE file:
--      @MODE (USER-ENVIRONMENT)UE-LOAD:MODE,,
--      @MODE (USER-ENVIRONMENT)UE-ENABLE:MODE,,
-- Insert in the LOAD-MODE file (behind the point where you start XMSG):
--      @UE-FUNC-C START       (NOT @RT UEXPS !!)
Type "return" when you have read this @:
```

The run's script pressed ESC right after "dumped reentrant" showed. The lines below that were read from the screen after the
ESC, and from then on every line typed (EXIT, LIST-TERMINATION-HANDLING, LIST-FILES, WHO-IS-ON,
LOGOUT) only brought back `Do you really want to escape the installation procedure? @:`. So the
screen after the dump could not be used, and nothing was checked on the running system in this
boot. Whether the ESC changed what the dump did: not measured yet.

Files on the pack afterwards, from the file list before and after (the system's own segment, RT,
output and error-log files left out). SYSTEM, 7: X-COM-001:MODE (45 bytes, 1 page),
X-COM-001:SAVE (67280, 33), UE-INSTALL-C:COM (90017, 44), UE-TEMP:SYMB (81, 2),
UE-ERMSG-EN-D00:ERR (260096, 127), UE-ERMSG-SW-D00:ERR (324352, 159), UEER-RENAME-D00:PROG (40960, 20).
TEMP-FILE-1D:TEMP was removed. USER-ENVIRONMENT, 32:

| File | Bytes | Pages |
|---|---|---|
| UE-LOG-FILE:DATA | 0 | 0 |
| UE-USER-PROFILE:DATA | 208128 | 3 |
| BE-USER-PROFILE:DATA | 208896 | 3 |
| UE-TERM-PROFILE:DATA | 207104 | 2 |
| BE-TERM-PROFILE:DATA | 208896 | 2 |
| UE-LOAD:MODE | 1353 | 1 |
| UE-ENABLE:MODE | 25 | 1 |
| UE-IS75B-POOL:DATA | 20480 | 10 |
| UE-ME-SW-C03:NDPF | 63488 | 31 |
| UE-RSTAT-SW-C03:TEXT | 10278 | 6 |
| UE-HIERAR-SW-C03:MENU | 37380 | 19 |
| UE-STDHIE-SW-C03:CONF | 144462 | 8 |
| UE-STDHIE-SW-C03:NDPF | 20480 | 10 |
| UE-MENU-C00:PROG | 738 | 1 |
| UE-ACTIV-SW-C02:RPRT | 22528 | 11 |
| UE-RUN-C03:PROG | 264192 | 126 |
| UE-LOGIN-C03:PROG | 167936 | 71 |
| UE-PMAN-MAIN-C03:PROG | 399360 | 111 |
| UE-PMAN-EXT-C03:PROG | 407552 | 50 |
| UE-MEUTIL-C03:PROG | 411648 | 79 |
| UE-MEMAIN-C03:PROG | 401408 | 124 |
| NDP-COMPILER-E:PROG | 151552 | 35 |
| UE-PLIB-P1-C03:BRF | 69373 | 34 |
| UE-PLIB-D1-C03:BRF | 753 | 1 |
| UE-PLIB-P2-C03:BRF | 72571 | 36 |
| UE-PLIB-D2-C03:BRF | 777 | 1 |
| UE-PLIB-P5-C03:NRF | 64840 | 32 |
| UE-PLIB-D5-C03:NRF | 972 | 1 |
| UE-PLIB-C00:IMPT | 2578 | 2 |
| UE-PLIB-C02:DEFS | 3171 | 2 |
| UE-PSERVER-C03:PROG | 196608 | 87 |
| UE-FUNC-C03:PROG | 264192 | 122 |

Four files copied from the SW floppy are gone afterwards: UE-PMAN-SW-C03:CONF, UE-LOGIN-SW-C03:CONF,
UE-FUNC-SW-C03:CONF and UE-ME-SW-C03:CONF. That fits the line "The Swedish UE files are loaded into
the programs and then deleted". Which program each was loaded into was not read for this page.
UE-INSTALL-C:PROG, present after boot 243, is not on SYSTEM after this run. md5 of each file: not
measured yet (pack kept).

## 7. Known problems

- sintranx before m19: MON 317B (run a command line) did not carry out LIST-FILE and
  USER-STATISTICS for the installer (this C03 floppy, sue runs above). Whether m19 gets past them
  with C03: not measured yet.

## 8. Not measured yet

- md5 of every file made (boot 248 lists names and sizes, section 6).
- A check on a running system after a clean install with no ESC: boot 248's screen after the
  dump could not be used (section 6).
- The whole run on sintranx.

## 9. Sources

- new-planc repository, `docs/measurements/test-system-layout-2026-12-13.md`: "Lane-2 reference
  for the whole UE-INSTALL-C01 (C03) run" and "UE installer UE-INSTALL-C01 (UE C03) on sintranx".
- WSL `~/app-keep/uer1/questions-and-answers.txt` (read for this page), `transcript.txt`,
  `emulator.err` (guest MON trace).
- new-planc repository, `docs/measurements/ue-installer-commands-lane2-2026-12-21.md`.
- WSL `~/mlow-keep/b169-session.log`, `b169-images.txt`, `b169-files-diff.txt` (boot 169, read for this page).
- WSL `~/mlow-keep/b243-transcript.txt`, `b243-images.txt`, `b243-files-before.txt`, `b243-files-after.txt`,
  `b243-users.txt` (boot 243, read for this page).
- WSL `~/mlow-keep/b248-transcript.txt`, `b248-images.txt`, `b248-files-diff.txt` (boot 248, read for this page).
- WSL `~/notis-lane/sx/sue3`..`sue7` (sintranx runs; drive.txt and the transcript ends read, monlog/ not read).
