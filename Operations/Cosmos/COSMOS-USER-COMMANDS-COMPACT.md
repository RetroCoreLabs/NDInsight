# COSMOS user commands - compact reference

Taken from **ND-60.163.4 EN COSMOS User Guide** (COSMOS Basic Module ND 210374D, SINTRAN III version K),
[the manual in this folder](<ND-60.163.4 EN COSMOS User Guide.md>). Everything below is what the manual
states; nothing is added from other sources.

Page references: **p. N** is the page number printed in the manual (the one its own index uses);
**[fN]** is the `## Page N` heading in the Markdown file. They differ by 13 throughout (p. 12 = [f25]).

Which of these the emulated machines carry out today, and which tests check them: the coverage matrix in
the nd-lang repository, `docs/cosmos-coverage.md`. Each item there has the same id as here (CT1, RF5, ...).

In the manual's examples the local system is MAIN, the remote system MINOR, the user DONNA-COSMAN.
Parameters in `< >`; every command may be abbreviated as in SINTRAN, and every parameter may be given on the
command line or left for the prompt (p. 18 [f31]).

---

## 1. CONNECT-TO (terminal access to a remote system) - chapter 2, appendix F, A

| id | What the user types | What happens / what is printed | Page |
|----|----|----|----|
| CT1 | `@CONNECT-TO` | `COSMOS CONNECT-TO PROGRAM VERSION-D, NOV.1,1985` then the prompt `C-T:`. Will not start if the COSMOS subsystems are not installed and started, or if the user is already connected (see CT16). | p. 11-12 [f24-f25] |
| CT2 | `@CONNECT-TO <system name>` or `C-T: CONNECT-TO <system name>` | Connects at once. The system may be named by name or number (`ND-260` = `MINOR`). No system given = your own system. | p. 13-14, 20 [f26-f27, f33-f34] |
| CT3 | (after connecting) | `=== CONNECTION ESTABLISHED ===` / `TAD LOGICAL UNIT NO: 768` / `LOCAL CHARACTER IS: 0 (ASCII value)` (the value is octal) / `(Allowed idle time: 1 minute)` | p. 13-14 [f26-f27] |
| CT4 | `<ESC>`, `ENTER user`, `PASSWORD:` ... | The terminal is a "software cable": log in on the remote machine as on the local one; terminal type, mode and escape character do not change. After log-in the idle time line says 30 minutes. `WHO-IS-ON` on the remote shows the TAD number (768) as the user's terminal. | p. 6-7, 15-16 [f19-f20, f28-f29] |
| CT5 | local character (default ASCII 0 = CTRL @) **twice** | Logged out, disconnected, back at the local SINTRAN: `-- DISCONNECTED FROM: MINOR --` / `Returning to: MAIN , as user: DONNA-COSMAN` / `MAIN@` | p. 16 [f29] |
| CT6 | local character **once** | `-- To disconnect, RETYPE local-character --`; typed again within 3 seconds = disconnect; otherwise the user stays on the remote system. | p. 17 [f30] |
| CT7 | local character once **after** logging out on the remote | Disconnects at once (same two lines as CT5). | p. 17 [f30] |
| CT8 | (no keyboard activity) | Not logged in: disconnected after 1 minute. Logged in: after 30 minutes. Text: `-- CONNECTION TIMEOUT --` / `To ensure that T.A.D.'s are available to active users,` / `a T.A.D. not logged in cannot be held` / `for more than 1 minute.` (logged in: `an inactive connection cannot be held for more` / `than 30 minutes.`) then the CT5 lines. In the last minute the terminal beeps every 5 seconds. | p. 14, 110-111 [f27, f123-f124] |
| CT9 | `C-T: HELP <command>` (or `HELP,,,`) | Lists commands matching the prefix; default all. Output starts with `The ASCII character : 0 octal, will terminate your connection if typed twice within 3 seconds. After you log out, the remote connection can be terminated by typing this character once.` then `HELP <COMMAND: >`, `LIST-SYSTEMS <SYSTEM-NAME: >`, `CONNECT-TO <SYSTEM NAME: >`, `LIST-LOCAL-CHARACTER`, `LIST-TIMEOUT-VALUES`, `EXIT`, `SERVICE-PROGRAM`. | p. 19 [f32] |
| CT10 | `C-T: LIST-SYSTEMS <system name>` | Prompt `SYSTEM-NAME:`; empty = all systems. Columns: number, name (synonyms), SYSTEM status, T-ACC, TADs in use / free. Status is one of `LOCAL`, `NOT FOUND` (name defined, no system), `OFF NET`, `ON NET`, `UNAVAIL.`, `W. A. N.` (not on the local network). T-ACC `YES`/`NO`. `(A)` instead of TAD numbers = the system runs COSMOS version A. WAN systems give T-ACC/TAD only when named in full (a message is then sent there). | p. 20-22 [f33-f35] |
| CT11 | `C-T: LIST-LOCAL-CHARACTER` | `OCTAL VALUE OF LOCAL CHARACTER: 0` | p. 109 [f122] |
| CT12 | `C-T: LIST-TIMEOUT-VALUES` | `TIMEOUT ON` / `Number of minutes inactive when not logged in: 1` / `Number of minutes inactive when logged in    : 30` | p. 110 [f123] |
| CT13 | `C-T: EXIT` | Back to SINTRAN. | p. 12, 109 [f25, f122] |
| CT14 | `C-T: SERVICE-PROGRAM` | `CONNECT-TO service-program  - Version D`, prompt `CT-SERV:` (operator command, documented in the Operator Guide ND-30.025). `CT-SERV: CHANGE-LOCAL-CHARACTER` asks `ASCII VALUE:` - octal, or decimal with a `D` suffix (`32` = `26D` = CTRL Z). The change lasts only while CONNECT-TO runs; users cannot change it for good. | p. 102, 109 [f115, f122] |
| CT15 | SCRIPT: a `:SYMB` file with `*SCRIPT: /SINGLE/`, `*INPUT: CONNECT-TO MINOR`, `*MACRO: LOGIN-DEFAULT,/MYSELF/,,FLOPPY-USER` or `*MACRO: LOGIN-SPECIFIED <user> <password>`, `*DISPLAY-ON:`, `*INPUT: <program>`, `*ENDSCRIPT: /SINTRAN/`, optional `*CT-INFO-OFF:`; then `CT-SERV: INITIALIZE-SCRIPT` (`SCRIPT-FILE:`) and `CT-SERV: DUMP-PROGRAM` (`PROG-FILE: "GO-QUICK"`) | INITIALIZE-SCRIPT prints `--- SCRIPT NAME --------- : /SINGLE/`, `CT info status ------- : CT INFO ON` (or `CT INFO OFF (IN SCRIPT ONLY)`), `Remote command mode -- : NOT ALLOWED`/`ALLOWED`, `Command mode return to : LOCAL COMMAND MODE`. Running the dumped `:PROG` prints the banner, `Connected to: MINOR, TAD no: 770, as USER: DONNA-COSMAN`, `(Allowed idle time: 30 minutes)`, runs the program and disconnects (CT5 lines) when it ends. | p. 137-142 [f150-f155] |
| CT16 | (user errors) | `TERMINAL ACCESS DENIED:` / `You are already remotely connected. Please return` / `to your local system and disconnect before new connection.` - and `TERMINAL ACCESS DENIED:` / `The CONNECT-TO program can not be started from a Batch job.` / `Allowed execution modes are: interactive-mode and mode-jobs.` | p. 90 [f103] |
| CT17 | (connect errors) | `UNSUCCESSFUL CONNECT:` followed by one of: `Unknown remote system name <system name>`, `Remote terminal access not running on: <system name>`, `Remote system <system name> not available`, `No free TAD at present on system: <system name>, try later`, `Remote terminal access at present closed on system <system name>` | p. 90 [f103] |
| CT18 | (system errors) | `xxxx MALFUNCTION: (See supervisor / yyyyyy : nn)` with xxxx = `TERMINAL ACCESS` or `SYSTEM`, e.g. `SYSTEM MALFUNCTION: (See supervisor / REMOTE : 4)`, `SYSTEM MALFUNCTION: (See supervisor / CONNCT : 26)`. May be followed by `SINTRAN error message: nnnnn`, `TAD protocol error: nnnnn`, `Network inaccessible, XMSG error: nnnn`, `Proper operation of TAD not possible on system ssssss`. | p. 89 [f102] |
| CT19 | (command errors) | `Ambiguous command`, `Illegal parameter`, `Illegal parameter format`, `Illegal command` | p. 90 [f103] |
| UE1 | User Environment menu: `@` then `CONNECT-TO` or `TRANSFER-FILE` after `Task:` | Enters the subsystem as from SINTRAN. | p. 105-106 [f118-f119] |

---

## 2. Remote file access in SINTRAN - chapter 3, appendix G, B

### 2.1 The remote file name (p. 25-27 [f38-f40])

```
SYSTEM(REMOTE-USER(PASSWORD:PROJECT-PASSWORD)).(DIRECTORY:USER)OBJECT-NAME:TYPE
\______________ access information ___________/ \______ SINTRAN file name ______/
```

| id | Rule | Page |
|----|----|----|
| RF1 | The period separates access information from the file name. The file-name part has the normal SINTRAN syntax. Example `MINOR(DONNA(XYZ:INVOICE)).(PACK-ONE:SUE)INFO:OUT`. The manual's examples also use square brackets `MINOR[SUE(OOF)]`, `MINOR(TOM[XYZ])`, `(TOM[XYZ])` interchangeably with round ones. | p. 25-27, 33 [f38-f40, f46] |
| RF2 | SYSTEM default: the system you are logged in on. REMOTE-USER default: your user name; **if REMOTE-USER does not exist, FLOPPY-USER is used**. PASSWORD: if you are REMOTE-USER your own password is tried; otherwise the default is carriage return (no password). PROJECT-PASSWORD default: yours; with no project password write `(USER(PASSWORD))` without the colon. A directory for the remote user: `SYSTEM(DIR:REMOTE-USER(PASSWORD))`. | p. 26, 52 [f39, f65] |
| RF3 | `.<FILE-NAME>` with nothing before the period = the default remote system (SET-DEFAULT-REMOTE-SYSTEM, RF17). **Without the period the default remote system is not used** - the file is local. | p. 25, 37-39, 126-127 [f38, f50-f52, f139-f140] |
| RF4 | A new file is written in double quotes after the period: `MINOR(TOM(XYZ))."REMOTE::TEXT"`; when the directory is given it goes inside the quotes too: `."(PACK-ONE:TOM)TEMP:SYMB"`. | p. 30, 33, 41 [f43, f46, f54] |
| RF22 | Access is refused when the system is not in the network, the user does not exist, the password or project password is wrong, or the user has no access to the file. | p. 33 [f46] |

### 2.2 SINTRAN commands that take a remote file name

Full list (appendix G, p. 115 [f128]): `ALLOCATE-FILE`, `ALLOCATE-NEW-VERSION`, `APPEND-SPOOLING-FILE`, `CLOSE-FILE`,
`CONNECT-FILE`, `COPY`, `COPY-FILE`, `CREATE-FILE`, `CREATE-NEW-VERSION`, `DELETE-FILE`, `DUMP`, `DUMP-REENTRANT`,
`EXPAND-FILE`, `FILE-STATISTICS`, `LIST-FILES`, `LIST-OPEN-FILES`, `LIST-RTOPEN-FILES`, `LOAD-BINARY`, `OPEN-FILE`,
`PLACE-BINARY`, `RECOVER`, `RENAME-FILE`, `RFILE`, `RTCLOSE-FILE`, `RTCONNECT-FILE`, `RTOPEN-FILE`, `SCRATCH-OPEN`,
`SET-BLOCK-POINTER`, `SET-BLOCK-SIZE`, `SET-BYTE-POINTER`, `SET-PERIPHERAL-FILE`, `SET-PERMANENT-OPENED`,
`SET-TEMPORARY-FILE`, `WFILE`.

| id | Command and the manual's example | Result the manual states | Page |
|----|----|----|----|
| RF5 | `@LIST-FILES` / `FILE NAME: MINOR(TOM(XYZ)).LETTERS:TEXT` / `OUTPUT FILE:`; another user's files through TOM's rights: `MINOR(TOM(XYZ)).(JERRY)REPORTS:TEXT` | The remote files are listed (the manual shows no output). | p. 28-29 [f41-f42] |
| RF6 | `@FILE-STATISTICS` / `FILE NAME: MINOR(TOM(XYZ)).LETTER:TEXT` / `OUTPUT FILE:` | Statistics of the remote file; the example on p. 70 [f83] shows the normal SINTRAN form (`FILE 23:(PACK-ONE:...)REPORT:TEXT;1`, `(INDEX FILE)`, access lines, `OPENED n TIMES`, dates, `n PAGES, n BYTES IN FILE`). | p. 29, 70 [f42, f83] |
| RF7 | `@CREATE-FILE` / `FILE NAME: MINOR(TOM(XYZ)).(PACK-ONE:TOM)REMOTE::TEXT` / `NO. OF PAGES: 1` | Remote contiguous file of 1 page; 0 pages or CR = indexed file. No type given = `:DATA`. | p. 30 [f43] |
| RF8 | `@CREATE-NEW-VERSION` / `FILE NAME: MINOR(TOM(XYZ)).(PACK-ONE:TOM)REMOTE:TEXT` / `NO. OF PAGES:` | Two versions: `REMOTE:TEXT;1` (latest) and `;2`. | p. 39, 116 [f52, f129] |
| RF9 | `@RENAME-FILE` / `FILE NAME: MINOR(TOM(XYZ)).(PACK-ONE:TOM)REMOTE:TEXT;2` / `NEW FILE NAME AND TYPE: USELESS:TEXT` | Renamed on the remote. The new name **does not accept** access information (and no period). | p. 40, 116 [f53, f129] |
| RF10 | `@EXPAND-FILE` / `FILE NAME: MINOR(TOM(XYZ)).(PACK-ONE:TOM)REMOTE:TEXT;1` / `NO. OF PAGES: 10` | 1 page becomes 11. No space: `Space already allocated.` | p. 40, 117 [f53, f130] |
| RF11 | `@DELETE-FILE` / `FILE NAME: MINOR(TOM(XYZ)).(PACK-ONE:TOM)USELESS:TEXT` | Remote file deleted. | p. 27, 40, 117 [f40, f53, f130] |
| RF12 | `@SET-TEMPORARY-FILE` / `FILE NAME: MINOR(TOM(XYZ)).'(PACK-ONE:TOM)TEMP:SYMB'` (new name quoted) | New remote file `TEMP:SYMB`, emptied each time it has been read. | p. 41, 118 [f54, f131] |
| RF13 | `@OPEN-FILE` / `FILE NAME: MINOR(TOM(XYZ)).REMOTE:TEXT` / `ACCESS MODE (R,W,RW,RX,WX,WA,RC,WC): WX` | `FILE NUMBER IS 000101`. A new file: name in double quotes (`MINOR(TOM(XYZ))."REMOTE::TEXT"`). | p. 30, 118 [f43, f131] |
| RF14 | `@LIST-OPEN-FILES` / `OUTPUT FILE:` | Local and remote open files: `FILE NUMBER 000100: (PACK-ONE:SCRATCH)SCRATCH19:DATA;1` / `FILE NUMBER 000101: MINOR.(PACK-ONE:TOM)REMOTE:TEXT;1` (remote file shown as `SYSTEM.` + file name, no user or password). `LIST-RTOPEN-FILES` the same for RT programs. | p. 119 [f132] |
| RF15 | `@RECOVER` / `SUBSYSTEM NAME: BIGHELPER(FLOPPY-USER).(SYSTEM)SCAN-DATA`, or simply `MAIN@BIGHELPER(FLOPPY-USER).SCAN-DATA` | Loads and runs the remote `:PROG`. With no user given, the file is looked for under the remote user, then under SYSTEM. "Do not call reentrant subsystems on remote systems." | p. 119-120 [f132-f133] |
| RF16 | `@COPY-FILE` / `DESTINATION FILE: MINOR(TOM[XYZ]).REMOTE:TEXT` / `SOURCE FILE: LOCAL:TEXT`; `@COPY` / `TO DEVICE:` / `FROM DEVICE:` | COPY-FILE copies page by page when both are mass-storage files; COPY copies byte by byte to the maximum byte pointer and ends with `END OF FILE`. **Note:** appendix B (p. 94 [f107]) names COPY-FILE as an example of a command that does **not** accept remote access ("if you use COPY-FILE instead of TRANSFER-FILE") - the manual contradicts itself; lane 2 must decide. | p. 120, 94 [f133, f107] |
| SP3 | `@APPEND-SPOOLING-FILE` / `PERIPHERAL FILE NAME: MINOR(TOM[XYZ]).LINE-PRINTER` / `FILE NAME: BUDDHA(JOE[VIP]).REPORT:TEXT` / `NUMBER OF COPIES: 5` / `TEXT (TERMINATED WITH '.'):` / `PRINTING MESSAGE INDEPENDENT OF SPOOLING CONDITIONS?` | File and printer may be on two different remote systems. The remote queue then shows `BUDDHA.(PACK-SIX:JOE)REPORT:TEXT;1` / `APPENDED BY TOM` / `1 COPY, 17942 BYTES IN FILE` / `*** USER MESSAGE: ...`. | p. 121 [f134] |
| RF19 | The other appendix-G commands (ALLOCATE-*, CLOSE-FILE, CONNECT-FILE, DUMP, DUMP-REENTRANT, LOAD-BINARY, PLACE-BINARY, RFILE, WFILE, RT*-FILE, SCRATCH-OPEN, SET-BLOCK-*, SET-BYTE-POINTER, SET-PERIPHERAL-FILE, SET-PERMANENT-OPENED) | Listed only; the manual gives no example. | p. 115 [f128] |

### 2.3 Default remote system and remote mode

| id | Command | Result | Page |
|----|----|----|----|
| RF17 | `@SET-DEFAULT-REMOTE-SYSTEM` asks `Remote system name:`, `Remote user name:`, `Password:` (not echoed), `Project Password:` (not echoed). All four may be on the command line (`SET-DEFAULT-REMOTE-SYSTEM MINOR TOM XYZ INVOICE`), then they are visible. | Kept until log-out or the next SET-DEFAULT-REMOTE-SYSTEM; **not** seen inside subsystems such as File-Transfer (which has its own, FT7). Afterwards `.(PACK-ONE:TOM)REMOTE:TEXT` or `.REMOTE:TEXT` names the remote file. | p. 37-39 [f50-f52] |
| RF18 | `@SET-REMOTE-MODE` (after RF17); `@SET-LOCAL-MODE` turns it off | In remote mode a file name without system and period is looked for (1) in your files on the local system, (2) user SYSTEM's local files, (3) the default user's files on the remote system, (4) user SYSTEM's files on the remote system. `MAIN@SCAN-DATA` / `MAIN@RECOVER SCAN-DATA` then runs `SCAN-DATA:PROG` from the first of the four places that has it. Local mode is normal; the default remote system stays, used with the period. | p. 42-43 [f55-f56] |

### 2.4 Programs and subsystems (p. 31-36 [f44-f49])

| id | Rule | Page |
|----|----|----|
| RF20 | Editors (NOTIS-WP, PED, TED, QED), compilers and other programs open remote files by the same names: random read and write, random write, common and append access allowed; **sequential access is not implemented**. No log-in on the remote system is needed. NOTIS-WP example: `WP:Store document: MINOR.R-FILE:TEXT`, new file `MINOR."R-FILE:TEXT"`. | p. 31-33 [f44-f46] |
| RF21 | `BACKUP-SYSTEM` / `COPY-USERS-FILES` with `SOURCE DIR-NAME /PACK-ONE/ : MINOR(FLOPPY-USER).PACK-ONE` (or `MINOR(TOM(XYZ)).PACK-ONE`, `MINOR(EXTRA-MAIN:FL-US).PACK-TWO`); listing shows `MINOR.(PACK-ONE-969:FLOPPY-USER)REPORT:TEXT;1`. | p. 34-36 [f47-f49] |

### 2.5 Error texts in remote file access (appendix B, p. 93-94 [f106-f107])

System errors: `NO ANSWER FROM REMOTE SYSTEM,` / `FILE ACCESS CONNECTION ABORTED` (remote went down);
`FILE ACCESS REENTRANT SEGMENTS NOT LOADED`; `FILE ACCESS CONNECTION ABORTED BY FILE SERVER`;
`FILE ACCESS CONNECTION ABORTED BY FILE SERVER ADMINISTRATOR`; `NO MORE REMOTE FILE ACCESS DATA SEGMENTS AVAILABLE`;
`FILE ACCESS PROTOCOL ERROR, CONNECTION ABORTED`; `FILE ACCESS INTERNAL ERROR,` / `CALL NOT VALID IN CURRENT STATE`;
`FILE ACCESS TRANSPORT LAYER ERROR,` / `ALL CONNECTIONS ABORTED`; `FILE ACCESS INTERNAL ERROR,` / `INVALID PARAMETER VALUE`;
`FILE ACCESS NOT RUNNING OR CRASHED,` / `ALL CONNECTIONS ABORTED`; `REMOTE FILE SERVER IS NOT AVAILABLE`.

User errors: `UNKNOWN REMOTE SYSTEM NAME`; `ILLEGAL ACCESS CODE ON REMOTE FILE` (an access other than random
read/write or random read/write/append, or a SINTRAN command that does not accept remote files).

---

## 3. File-Transfer (`@TRANSFER-FILE`, prompt `F-T:`) - chapter 4, appendix H, C

| id | What the user types | What happens / what is printed | Page |
|----|----|----|----|
| FT1 | `@TRANSFER-FILE` | `COSMOS File-Transfer (version D) of 1985.11.11 11:00` / `Hello DONNA-COSMAN` / `F-T:`. Neither end of a transfer needs to be the system you are logged in on (third and fourth systems allowed). The server opens only one file at a time. | p. 47-48, 58 [f60-f61, f71] |
| FT2 | `F-T: TRANSFER-FILE <To>,<From>` or `@TRANSFER-FILE <To>,<From>` direct (`MAIN@TRANSFER-FILE MINOR[DONNA-COSMAN].'LET:TEXT',,,` - the commas take the default From) | Like COPY-FILE (page by page). Name syntax `REMOTE-SYSTEM(REMOTE-USER(PASSWORD)).(DIR:USER)FILENAME:TYPE` - **no project password**; default type **:SYMB**. Empty `From?` = the same file name as `To?` on the local system. Output: `No. of pages in file: 5` / `To: LET:TEXT, Created: 1985.11.07 08:55:16` / `From: LET:TEXT, Created: 1985.11.07 08:45:11` / `     Last written: 1985.11.07 08:46:41` / `Current page index: 4` / `Completed. Transfer rate: 17 Kbytes/sec`. Direct from SINTRAN prints the banner and returns to `MAIN@`. | p. 50-58 [f63-f71] |
| FT2a | password rule | No password given: your password is tried, then CR. Unknown remote user: FLOPPY-USER (no password) is used; a new file then lands in FLOPPY-USER's area if it does not exist there. | p. 53-55 [f66-f68] |
| FT3 | `F-T: TRANSFER <To>,<From>` | Copies the pages up to the maximum byte pointer (a 20481-byte file in 20 pages becomes 12 pages). Only inside F-T unless made reentrant. Output line `No of pages in file according to max byte pointer: 4`. | p. 51, 59 [f64, f72] |
| FT4 | `F-T: TRANSFER-PART-OF-FILE <To>,<From>,<First page>,<No. of pages>,<Start outpage>` | Asks `First page?` (default 0), `No. of pages?` (default all pages; too big is not an error), `Start outpage?` (default = First page). Used to finish a transfer broken by a link or system failure. | p. 60-61 [f73-f74] |
| FT5 | `F-T: COMPRESS-FILE <To>,<From>,<Mode>` (page by page) / `F-T: COMPRESS <To>,<From>,<Mode>` (to max byte pointer) | `Mode?` (`?` lists them): `NORMAL-TRANSFER` (none; same as TRANSFER-FILE/TRANSFER), `COMPRESSION-MODE` (default on CR: compress at source, decompress at destination), `OMIT-DECOMPRESSION` (stored compressed: 53 pages became 14, bytes unchanged), `OMIT-COMPRESSION` (send a compressed file and decompress it), `COMPRESS-HERE` / `DECOMPRESS-HERE` (remote-to-remote, the step done locally). Last line `Completed. Compression rate: n Kbytes/sec`. | p. 62-71 [f75-f84] |
| FT6 | `F-T: HELP <command name>` or `? <command name>`; `HELP,,,`; `?` at `To?`/`From?`/batch prompts | HELP lists `Transfer <To>,<From>`, `Transfer-file <To>,<From>`, `Transfer-part-of-file <To>,<From>,<First page> <Last page>,<Start outpage>`, `Append-remote-batch <Batch system and user name>, <Input file>,<Output file>`, `Set-default-remote-system <System name>, <User name>,<Password>`, `Get-default-remote-system`, `List-names <System name or no>`, `Compress <To>,<From>,<Mode>`, `Compress-file <To>,<from>,<Mode>`, `Set-advanced-mode`, `Help or ? <Command name>`, `? typed in Transfer(-file)/Append-remote-batch is used to get syntax information`, `Exit`. `?` at `To?` prints `Syntax: SYSTEM(REMOTE-USER(PASSWORD)).(DIRECTORY:USER)FILENAME:TYPE` / `Default: MAIN(DONNA-COSMAN(PASSWORD)). As in SINTRAN III` / `NOTE: DONNA-COSMAN's password and CR will be tried if no password is specified.` / `If REMOTE-USER does not exist, then FLOPPY-USER() is used.` / `You will have REMOTE-USER's file access on remote machine.` and asks again. | p. 48-49, 53 [f61-f62, f66] |
| FT7 | `F-T: SET-DEFAULT-REMOTE-SYSTEM` (`Remote system name?`, `Remote user name?`, `Password?` not echoed; no project password) / `F-T: GET-DEFAULT-REMOTE-SYSTEM` | GET prints `Remote system name: MINOR` / `Remote user name: FRIENDLY-USER` (before any SET: the local system and user). Then `."SECURE:TEXT"` goes to the default system; **without the period the file is local**. Parts may be given: `(PETER)."MAIN-FILE:TEXT"` = default system, user PETER, default password. | p. 125-128 [f138-f141] |
| FT8 | `F-T: LIST-NAMES <System name or no>` | Systems reachable from that system: columns `System`, `Port`, `Free SPs`, `Name` (one line per name, names end with a period; first line the `*XFTRA.` server with its port and free count). `LIST-NAMES 590` = `LIST-NAMES MAIN`. | p. 72 [f85] |
| FT9 | `F-T: APPEND-REMOTE-BATCH` | Asks `Batch system and user name?` (syntax `SYSTEM(REMOTE-USER(PASSWORD))`), `Input file?` (`(DIRECTORY:USER)INPUT-FILE:TYPE`, as in SINTRAN), `Output file?`; answers `OK`. The input file must already be on the remote system (copy it with TRANSFER-FILE first). Only inside F-T. | p. 128-131 [f141-f144] |
| FT10 | `F-T: SET-ADVANCED-MODE` (prompt becomes `F-T(Adv):`), `F-T(Adv): DEFINE-TRANSFER-CONDITIONS` | Asks `No of buffers?`, `Size in bytes?`, `Secure messages?` (always answer YES). Normal is two 1024-byte buffers. | p. 132-133 [f145-f146] |
| FT11 | `F-T: EXIT` | Back to SINTRAN. | p. 69 [f82] |
| FT12 | errors (appendix C) | System: `NO ACCESS TO REMOTE SYSTEM`, `NO REMOTE BATCH SERVICE HERE`, `FACILITY NOT YET IMPLEMENTED`, `REMOTE SYSTEM NOT DEFINED IN ROUTING TABLES`, `XMSG IS NOT RUNNING`, `TIMEOUT, A MESSAGE IS LOST`. User: `ILLEGAL PARAMETER TYPE`, `ILLEGAL SYSTEM NUMBER`, `UNKNOWN REMOTE SYSTEM NAME`, `DESTINATION FILE NAME MUST BE GIVEN`, `ILLEGAL FILE NAME SYNTAX`. Compression: `COMPRESSION NOT IMPLEMENTED AT REMOTE SERVER` (no XFTRAD on the remote), `CANNOT DECOMPRESS, THE SOURCE FILE IS NOT COMPRESSED`. | p. 97-98 [f110-f111] |

---

## 4. Remote spooling - chapter 5, appendix G

| id | What the user types | What happens / what is printed | Page |
|----|----|----|----|
| SP1 | `@COS-SPOOL-SERVIC` (prompt `C-S-S:`) | Banner `COSMOS Spooling Service program (version D) of 1985.11.11 11:00`. `HELP,,,` lists `Define-printer <Local spooling file>,<Remote system>,<Remote printer> <Extra header>,<No. of local spooling files>`, `List-printers`, `Delete-printer <Local printer name>`, `Change-password <Remote system name>`, `Get-file-statistics`, `List-server-errors`, `Get-error-message <Error value (dec)>`, `Help <Command name>`, `Exit`, `List-all-commands`. DEFINE-PRINTER, DELETE-PRINTER, CHANGE-PASSWORD are for the supervisor. | p. 78 [f91] |
| SP1a | `C-S-S: LIST-PRINTERS` | Table `Local printer name` / `Remote system and printer name` (e.g. `MINOR.PHILIPS`) / `Header` (`X`); last row `<Default printer>`. | p. 79 [f92] |
| SP1b | `C-S-S: GET-FILE-STATISTICS` | `File statistics for last transferred file:` with `Date transferred:`, `File name:`, `No. of pages transferred: 1 + header (1 page) = 2`, `No. of bytes transferred: ...`, `Sent to system:`, `Remote file name:`, `Transfer status: OK.` | p. 84 [f97] |
| SP1c | `C-S-S: LIST-SERVER-ERRORS`; `C-S-S: GET-ERROR-MESSAGE 16972` | Dated lines (`-- Date: 85.12.19 16:14:39` / `Cannot transfer (PACK-ONE:TOM)MY-FILE:SYMB;1` / `to CHICAGO.LINE-PRINTER`, `XMSG error (dec/oct): 16972/41114`); GET-ERROR-MESSAGE prints the XMSG error text (`No access to remote system`). | p. 86 [f99] |
| SP2 | `@APPEND-SPOOLING-FILE` / `PERIPHERAL FILE NAME: COSMOS-SPOOLING` / `FILE NAME: REPORT:OUT` / `NUMBER OF COPIES: 2` / `TEXT (TERMINATED WITH '): @ROUTE OPTICS.DP-55` / `@MESSAGE FORMAT A4'` / `PRINTING MESSAGE INDEPENDENT OF SPOOLING CONDITIONS?: NO`; also any output to a local printer name (`HELP R DP-55`, NOTIS `Output device: DP-55`) | Printed on the remote printer; without `@ROUTE` on the default printer; `@ROUTE` must come before `@MESSAGE`; the message appears as `*** USER-MESSAGE: FORMAT A4` in the remote queue, appended by `RT-PROGRAM XFTRA`. | p. 80-83 [f93-f96] |
| SP4 | (printer defined with Header X) | A header page `C O S M O S   S P O O L I N G   S Y S T E M` with `TRANSFERRED :`, `FROM SYSTEM :`, `USER NAME   :`, `FILE NAME   :` (the spooling file name, e.g. `DP-55::1`). | p. 85 [f98] |
| SP5 | `@LIST-SPOOLING-QUEUE COSMOS-SPOOLING,,` | Files waiting to be sent: `DP-55::1 , LAST USED BY MARY-COSMAN` / `1 COPY , 826 BYTES IN FILE`; often already `QUEUE IS EMPTY.` | p. 76, 81 [f89, f94] |

---

## 5. Points where the manual contradicts itself

- COPY-FILE with a remote file: appendix G (p. 120) shows it working; appendix B (p. 94) gives it as the example of a
  command that refuses remote access. Needs a lane-2 measurement against real SINTRAN.
- Project password: allowed in SINTRAN remote file access (chapter 3), not implemented in File-Transfer (p. 52, 125).
- Default file type: `:DATA` in CREATE-FILE (p. 30), `:SYMB` in TRANSFER-FILE (p. 53).
- Brackets: the examples mix `( )` and `[ ]` (and `{ }` on p. 66); OCR may have changed some of them. Check against
  the scan before relying on square brackets.

## 6. What lane 2 printed where it differs from the manual

Measured 2026-12-09 on SINTRAN III VSX/500 L in the nd100x emulator (no real hardware), program
`COS-CONN-TO-E02:PROG`; full transcript in nd-lang `docs/measurements/cosmos-user-commands-lane2-2026-12-09.md`.
The emulated real system decides where it differs from the manual.

- CT1: banner `COSMOS CONNECT-TO PROGRAM VERSION - E02 , September 25, 1987` (manual: version D).
- CT3: lines indented four spaces; `(REMOTE AND LOCAL SYSTEMS ARE THE SAME)` for a connection to itself;
  `LOCAL CHARACTER IS : 0 (ascii value)`.
- CT6: one local character prints nothing; the manual's `-- To disconnect, RETYPE local-character --` is not in E02.
- CT9: same words, indented, `seconds.After` with no space.
- RF1-RF19: every file command takes `SYS(USER).NAME`, `SYS.NAME` and `.NAME` as remote, even with no XMSG system
  defined; on a pack without the file-access segments the answer is `FILE-ACCESS REENTRANT SEGMENTS NOT LOADED`.
- RF17: prompts `REMOTE SYSTEM NAME:`, `USER NAME:`, `PASSWORD:`, `PROJECT PASSWORD:`; an unknown system is taken
  without a word. SET-REMOTE-MODE and SET-LOCAL-MODE print nothing.
