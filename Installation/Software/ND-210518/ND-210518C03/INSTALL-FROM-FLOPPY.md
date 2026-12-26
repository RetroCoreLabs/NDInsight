# Installing User Environment C03 from floppy

> Status: COMPLETE on real SINTRAN (ran to "installation is complete", profile server started).
> sintranx: PARTIAL (on m19 stops at MON 244B on the entered floppy, see 6).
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
- **Application lane, sintranx m19, 2026-12-26** (WSL `~/app-keep/sys-ue19-m19-m19`). Note: this
  run used the **C02** floppy `210518C02-EN-01D` (catalogue `nd-210518-c02-d1-c339bde8`, md5
  `c339bde88a55217fd71d5cf62e744eb5`), not C03. Typed: `GIVE-USER-SPACE PACK-ONE:USER-ENVIRONMENT 340`,
  `ENTER-DIRECTORY ,FLOPPY-DISC-1,0`, `(210518C02-EN-01D:FLOPPY-USER)UE-INSTALL-C01`; answers
  RETURN, A, Y, Y, then RETURN at each prompt except N at the 6th. It gets past the 317B stops,
  prints "This installation requires approx. 1230 pages on user USER-ENVIRONMENT.", then stops:
  `GetDirEntry (244B) from the ND-100, directory 50B (210518C02-EN-01D on FLOPPY-DISC-1 unit 0):
  the host gives no directory record for an entered directory`, at P=074101 (from `screen.txt`).

## 7. Known problems

- sintranx before m19: MON 317B (run a command line) did not carry out LIST-FILE and
  USER-STATISTICS for the installer. Passed on m19.
- sintranx m19: MON 244B GetDirEntry gives no directory record for the entered floppy
  (plan question 67, new-planc test-system-layout page).

## 8. Not measured yet

- The names, sizes and md5 of the 32 USER-ENVIRONMENT files.
- The whole run on sintranx.
- A real-SINTRAN rerun with the before/after file diff kept: boot 169 (UE floppy) of MON lane
  low, WSL `~/mlow-keep/b169-*`.

## 9. Sources

- new-planc repository, `docs/measurements/test-system-layout-2026-12-13.md`: "Lane-2 reference
  for the whole UE-INSTALL-C01 (C03) run" and "UE installer UE-INSTALL-C01 (UE C03) on sintranx".
- WSL `~/app-keep/uer1/questions-and-answers.txt` (read for this page), `transcript.txt`,
  `emulator.err` (guest MON trace).
- new-planc repository, `docs/measurements/ue-installer-commands-lane2-2026-12-21.md`.
- WSL `~/notis-lane/sx/sue3`..`sue7` (sintranx runs; drive.txt and the transcript ends read, monlog/ not read).
- WSL `~/app-keep/sys-ue19-m19-m19` (sintranx m19 run, `screen.txt`).
