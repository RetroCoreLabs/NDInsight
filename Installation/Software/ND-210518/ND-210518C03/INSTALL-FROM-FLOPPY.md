# Installing User Environment C03 from floppy

> Status: COMPLETE on real SINTRAN (all three floppies, "All files are now installed", the profile server started).
> sintranx: PARTIAL (stops early, see 6).
> Product: [../README.md](../README.md)

"Real SINTRAN" on this page is SINTRAN III VSX/500 L running on the nd100x emulator; sintranx is a program that
runs SINTRAN programs on a PC.

## 1. The floppies

| Volume name | Catalogue id | Image md5 | Disk |
|---|---|---|---|
| `210518C03-SW-01D` | `nd-210518-c03-d1-a1fe302f` | `a1fe302fe2d656c4cc367fca0d72c6d8` | installer and Swedish files |
| `210518C03-XX-01D` | `nd-210518-c03-d1-5099fea7` | `5099fea74a07601fcb31d6917a4e3acb` | 1 of 2 |
| `210518C03-XX-02D` | `nd-210518-c03-d2-405c37ac` | `405c37aca2c8374782d8353d5329806a` | 2 of 2 |

The catalogue holds a second image of each volume (md5 starts `a218277b`, `ad6bb6e7`, `523a645f`); those
were not used. Installer: `(FLOPPY-USER)UE-INSTALL-C01:PROG` on SW-01D.

## 2. Before you start

- **Logged in as:** SYSTEM. Type `SET-TERMINAL-TYPE ,93` first: without a known terminal type the installer prints
  `Unknown terminal type. Some terminal types:` and asks `Terminal type:` again and again.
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

The file can also be started straight from the floppy:
`@(210518C03-SW-01D:FLOPPY-USER)UE-INSTALL-C01`. The question for the name of the directory does not always come.

If the floppy is not changed when the installer asks for the next one, it answers
`DIRECTORY NOT ON SPECIFIED UNIT` and `Wrong floppy inserted !!!` and asks again.

The installer then types `@UE-FUNC-C START` itself and prints
"The UE Profile server (RT-program) will be started" and "UE P.server is started".

What the screen shows at each floppy:

| Floppy | What the installer prints | Files copied |
|---|---|---|
| 210518C03-SW-01D | "The UE files will now be copied from the discettes. -- 1.2 Mbyte discette", every file ending `-- OK.`, then `-- Directory 210518C03-SW released.` and `Type "CR" and remove floppy 210518C03-SW` | 13: UE-PMAN-SW-C03:CONF, UE-LOGIN-SW-C03:CONF, UE-FUNC-SW-C03:CONF, UE-ME-SW-C03:NDPF, UE-ME-SW-C03:CONF, UE-RSTAT-SW-C03:TEXT, UE-HIERAR-SW-C03:MENU, UE-STDHIE-SW-C03:CONF, UE-STDHIE-SW-C03:NDPF, UE-ACTIV-SW-C02:RPRT to USER-ENVIRONMENT; UE-ERMSG-EN-D00:ERR, UE-ERMSG-SW-D00:ERR, UEER-RENAME-D00:PROG to SYSTEM |
| 210518C03-XX-01D | `-- Directory 210518C03-XX-01D is entered.` ... `released.` | 7: UE-MENU-C00, UE-RUN-C03, UE-LOGIN-C03, UE-PMAN-MAIN-C03, UE-PMAN-EXT-C03, UE-MEUTIL-C03, UE-MEMAIN-C03 (all :PROG) |
| 210518C03-XX-02D | `-- Directory 210518C03-XX-02D is entered.`; `-- The file DDBTABLES-E:VTM is not copied (a more recent revision present)`; `released.`; `-- The discettes are copied  -  OK` | 11: NDP-COMPILER-E:PROG, UE-PLIB-P1-C03:BRF, UE-PLIB-D1-C03:BRF, UE-PLIB-P2-C03:BRF, UE-PLIB-D2-C03:BRF, UE-PLIB-P5-C03:NRF, UE-PLIB-D5-C03:NRF, UE-PLIB-C00:IMPT, UE-PLIB-C02:DEFS, UE-PSERVER-C03:PROG, UE-FUNC-C03:PROG |

After the floppies:

```
-- The Swedish texts will now be loaded into the program files.
Type "return" to continue. @:                                            -> RETURN
The Swedish UE files are loaded into the programs and then deleted.
-- The MODE file (USER-ENVIRONMENT)UE-LOAD:MODE contains commands which load and dump the UE system.
-- This is terminal number: 1D.
Do you want to enable UE on all of the terminals (default: Yes)? @:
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

## 4. Files the install made

From the pack's file list before and after (the system's own segment, RT, output and error-log files left out).

SYSTEM:

| File | Bytes | Pages |
|---|---|---|
| UE-INSTALL-C:COM | 90017 | 44 |
| UE-INSTALL-C:PROG (gone again when the install is finished in one of two runs) | 151062 | 45 |
| UE-TEMP:SYMB | 81 | 2 |
| UE-ERMSG-EN-D00:ERR | 260096 | 127 |
| UE-ERMSG-SW-D00:ERR | 324352 | 159 |
| UEER-RENAME-D00:PROG | 40960 | 20 |
| X-COM-001:MODE | 45 | 1 |
| X-COM-001:SAVE | 67280 | 33 |

USER-ENVIRONMENT, 32 files:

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
| UE-ACTIV-SW-C02:RPRT (the floppy carries a C02 file here) | 22528 | 11 |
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

Four files copied from the SW floppy are gone afterwards, as the installer says ("loaded into the programs and then
deleted"):

| File | Bytes | Pages |
|---|---|---|
| UE-PMAN-SW-C03:CONF | 188664 | 30 |
| UE-LOGIN-SW-C03:CONF | 143292 | 7 |
| UE-FUNC-SW-C03:CONF | 159778 | 16 |
| UE-ME-SW-C03:CONF | 158720 | 15 |

Some files have a byte count larger than their pages times 2048; the list prints them so. md5 of each file: not
measured yet.

## 5. How to check it worked

- `LIST-RT-PROGRAMS,,TERMINAL` shows `UEXPS 15123B 65 RTWAIT` (the profile server).
- `(USER-ENVIRONMENT)UE-RUN-C03` as SYSTEM, not logged in through UE, prints (Swedish)
  "Tyvarr - Denna funktion ar inte tillganglig, da du INTE arbetar i (inloggad pa) USER
  ENVIRONMENT." (the screen has the Swedish letters), then `--EXIT--`, and the terminal is logged
  out. That is the expected answer for a user not logged in through UE.

## 6. Real SINTRAN and sintranx

The same floppies and answers:

| Case | Real SINTRAN | sintranx | Same? |
|---|---|---|---|
| A system that already has UE | questions as above up to "Deleting old UE version files"; `CREATE-FILE UE-INSTALL-C:PROG 0` gives FILE ALREADY EXISTS, with the command line echoed | the same questions, FILE ALREADY EXISTS without the echo line | SAME, form DIFFERS |
| Next step | lists the 7 files it keeps, `Type "return" to continue @:` | stops at monitor call 317B, `LIST-FILE,,,,` | DIFFERS |
| A system with no UE | through `@CREATE-USER USER-ENVIRONMENT` and "requires approx. 1230 pages"; then the USER 9 block and "1230 more pages must be given" | stops at monitor call 317B, `USER-STATISTICS PACK-ONE:USER-ENVIRONMENT,,,`; a later version prints the USER-STATISTICS block and "340 more pages must be given to SINTRAN user PACK-ONE:USER-ENVIRONMENT" | DIFFERS |

On sintranx the C02 floppy stops at another place: see
[../ND-210518C02/INSTALL-FROM-FLOPPY.md](../ND-210518C02/INSTALL-FROM-FLOPPY.md).

## 7. Known problems

- Do not press ESC while the system is loaded and dumped reentrant: from then on every line typed brought back
  `Do you really want to escape the installation procedure? @:`.
- On sintranx, monitor call 317B (run a command line) did not carry out LIST-FILE and USER-STATISTICS for the
  installer.

## 8. Not measured yet

- md5 of every file made.
- The whole run on sintranx.

## 9. Sources

- norskdata-software-archive `catalog/floppies.json` (the floppy records).
- UE Reference Manual, ND-60.194.03, chapter 5.2 (named by the installer).
