# COSMOS X.25 Option, version C00 - extract and installer

Everything needed to put the **COSMOS X.25 Option (HDLC DMA)**, ND product 210573, version C00,
onto a SINTRAN pack that does not have it, and what is known about how it behaves.

The files were read out of a real SINTRAN K pack that has the option installed and loaded.
This is **not** ND's own distribution floppy: no such floppy has been found. The option was found on
five packs, all copies of one pack family, and on those five all 51 files are byte-identical.

## What is in this folder

| Path | What it is |
|---|---|
| `files/X25-NETWORK/` | The 47 files of user `X25-NETWORK`. The option itself. Raw bytes, exactly as on the pack. |
| `files/SYSTEM/` | `PERFORM-G00:PROG` and `PERFORM-LIB-G00:MCRO`. Not X.25. The Operator Guide, section 2.2, names "the PERFORM subsystem" as a requirement. |
| `readable/` | The text files (`:MODE` and `:LIST`) with the ND parity bit removed, for reading only. **Never install from here.** |
| `manifest.json` | Every file with its size, SHA-256, sparse holes and access word. The install and the check work from this. |
| `x25_option.py` | `extract`, `install` and `check`. |
| `make_floppies.py`, `media/` | Builds the two 1.2 MB install floppy images (see "Install floppies"). |
| `boot-example/` | Readable text of the mode file that starts the option at boot. |

On the host a file `NAME:TYPE` is stored as `NAME.TYPE`, because a colon cannot be in a Windows name.

Two empty log files under user `RT` are **made** by the installer, not stored here:
`X25-PL-LL:LOGD` (a contiguous file of 64 pages) and `COS-X25NS:LOGS` (empty). The same two exist
on the source pack, and the open count of `X25-PL-LL:LOGD` there is 65, which suggests the
software had been started on that pack (not proven).

## Step 1 - copy the files onto a pack (offline)

Needs the `norskdata-ndfs` Python library. Point `NDFS_REPO` at its checkout (the folder that
holds `ndfs-py`). Do not use `python -I`, it ignores the variable.

```powershell
$env:NDFS_REPO = '<your norskdata-ndfs checkout>'
python x25_option.py install <pack.img> --dry-run     # checks everything, writes nothing
python x25_option.py install <pack.img>               # writes; keeps <pack.img>.pre-x25
python x25_option.py check   <pack.img>               # every file against the manifest
ndtool --fsck <pack.img>                              # compare with the result BEFORE the install
```

**The emulator must not have the pack open.** The installer refuses to go on if:
the pack has no users `SYSTEM`, `RT` and `UTILITY`; it already has user `X25-NETWORK` (use
`--force` to overwrite); it has no `(UTILITY)XMSG-LIBRARY*:BRF`; or it is short of free pages
(about 550 for the user, 64 for the log, 80 for PERFORM).

What the installer does, in order: adds user `X25-NETWORK` with 550 pages; writes every file
byte for byte with its sparse holes and its access word `0x04FF` (PERFORM `0x07FF`); creates the
two log files; reads everything back from memory and compares it with the manifest; only then
keeps a copy of the original and replaces the image in one step.

Why raw bytes: a real ND pack is mixed, some text files carry even parity and some do not, so
"text gets parity" is a guess. Copying raw bytes is exact.

## Step 2 - load it into SINTRAN (on the running machine)

Step 1 only puts files on the disk. The programs become real only when the load mode files run
on a booted machine. Log in as `SYSTEM` (a pack with the machine "unavailable" first needs
`@SET-AVAILABLE` typed on the console).

1. **XMSG must be running.** The Operator Guide: "XMSG has to be started before X.25 or the X.25
   Network Server can be started." Prerequisites on the machine, from the same guide, that the
   disk cannot show: an HDLC DMA card (ND 730) generated into SINTRAN, buffer pool monitor calls
   (TPS), at least 12 XMSG ports, and internal device 200B (64 words) if the test programs are
   used. The start-up test of `X25SUPV` reports a missing one as a fatal error.
2. **Load:** `@MODE (X25-NETWORK)X25-SYS-LOAD:MODE,,` - runs the four loads in order
   (common part and supervisor, link level, packet level, network server). The messages
   "Segment name not defined", "Segment not used", "No such RT-program name" and
   "ILLEGAL SEGMENT NAME" are to be ignored (the mode files say so). On SINTRAN K the
   `CHANGE-VARIABLE TMCTAB` step answers with an error that is also to be ignored.
   Names without the `-C00` ending work because SINTRAN accepts an unambiguous short name.
3. **Optional test systems:** `@MODE (X25-NETWORK)X25-TST-LOAD:MODE,,`.
4. **Profile:** `X25-PROFILE:MODE` first reserves HDLC buffers (logical units 1360 and 1361),
   starts the module, then answers the `CHANGE-PROFILE` prompts. The answers, decoded against
   the Operator Guide (appendix on the CHANGE-PROFILE parameters):

   | Answer in the file | Meaning |
   |---|---|
   | `PSS` | Network type (the British X.25 dialect; the default is `NDstd`) |
   | `1234567` | DTE number, this computer's X.25 address. A placeholder: the file says the supervisor must set it |
   | `0,0` `0,0` `1024,1032` `0,0` | Channel ranges: permanent none, one-way incoming none, two-way 1024 to 1032, one-way outgoing none |
   | `128` `2` | User data packet size in bytes, packet window |
   | `180,5` `200,0` `180,5` `180,5` `180,5` | Timeout in seconds and retries for restart, call request, reset, clear, interrupt. Call request retries must be 0 |
   | `B` `7` `2` `5` `1` | Link level: balanced (LAPB), window 7, timeout 2 s, 5 retries, HDLC unit 1 |
   | `N` `DTE` `P` | Normal operation, acts as DTE, permanent link |
5. **Start:** `X25-SYS-STRT:MODE`. **Do not run it unchanged on a machine whose system number is
   not 21057:** it defines `*X25GATE` with the sample number 21057, but the manual says that
   number must be the machine's own SINTRAN system number. Edit that one line, or type the
   XMSG-COMMAND part by hand.
6. **Check:** in `@(X25-NETWORK)X25-COMMAND`: `LIST-PROFILE`, `MODULE-STATUS`.

## What a load and start looks like

Seen on SINTRAN K on the RetroCore emulator, system number 100, with XMSG already running:

| Step | Result |
|---|---|
| `MODE (X25-NETWORK)X25-SYS-LOAD:MODE,,` (about 2 minutes) | Runs to the end. Segments made; `X25SUPV` priority 75 (segment 135B), `X25NS` priority 71 (segment 140B), both listed by `LIST-RT-DESCRIPTION`. Names without `-C00` are found. The "NO SUCH COMMAND" and "TOO LONG LINE" lines come from the mode file's own comment text and are harmless. |
| `SINTRAN-SERVICE`: `DEFINE-HDLC-BUFFER,1360,Y,1` and `1361` | Accepted. |
| `X25-COMMAND`, `START-MODULE,,,,` | "START-MODULE ok". Warning "no link level/packet level test modules" appears until `X25-TST-LOAD` is run. |
| `CHANGE-PROFILE,,` | Each prompt shows its stored value in quotes; a bare CR keeps it. The stored defaults equal the manual's. Operation mode answered `P` (packet level loopback). Ends with "CHANGE-PROFILE ok". |
| `OPEN-MODULE,,,,,,` then `MODULE-STATUS` | Packet level **Active**, link level **Connected**, 128 free buffers of 148 octets. |
| `FIX X25NS`; in XMSG-COMMAND `DEFINE-REMOTE-NAME,,*X25GATE,100` and `START-NETWORK-SERVER X25NS,,,Y,,` | Both "Ok". |

**After a reboot** the loaded programs and the stored profile are still there (they are on the disk).
The buffers, the started module and the Network Server are not: repeat `DEFINE-HDLC-BUFFER`,
`START-MODULE`, `CHANGE-PROFILE` (bare CR through the stored values), `OPEN-MODULE`,
`CHANGE-LOG-STATUS` and the Network Server start.

### The packet level test program: not seen working

With `X25-TST-LOAD` run, packet level loopback and DTE number `110006` (the number in the manual's
sample sessions), the two-terminal test of the Operator Guide, section 7.3, gave no result on the
emulator:

- `PACT0` and `PACT1` (priority 50) are active and wait on their input devices BAK03 and BAK04.
- `(X25-NETWORK)X25-PTEST` starts, `MODULE-ATTACH,,0` returns to the `PTST:` prompt, and a wrong command
  answers "Unknown command".
- `START-LISTEN,HELGE,,,,,,` gives no answer and no prompt, also with the Network Server not running.
  `CONNECT,2,,110006,A,HELGE` from the other terminal gives no "Received ..." line, and `MODULE-STATUS`
  keeps "Channels in use: 0". `X25-PRINTLOG` shows only one STOP entry, so the listen request does not
  reach the packet level.
- The cause is not known, nor what `PACT0` waits for on BAK03.

The guide says the Network Server `X25NS` must be stopped first (`STOP-NETWORK-SERVER X25NS,,,` in
XMSG-COMMAND). The sample sessions use `OUTPUT-FILE` and `INPUT-FILE` commands; `OUTPUT-FILE` asks for a
file name with the default "terminal".

## Install floppies (1.2 MB)

The files total 506 pages of 2 KB, which does not fit one 1.2 MB floppy (512 pages in all).
`make_floppies.py` builds two NDFS floppy images into `media/` from the master copy in `files/`:

| Image | Holds |
|---|---|
| `media/X25-DISK-1.IMG` | The option itself: 32 files (link, packet, supervisor code, network server, command, clear, diagnose and print-log programs, load and start mode files), 365 pages |
| `media/X25-DISK-2.IMG` | Test and reading material: 17 files (link and packet level test systems, demo programs, example listings) and PERFORM, 141 pages |

Both images pass `ndtool --fsck` (CLEAN) and every file was read back and compared with the manifest
when they were built. Users on the floppies are `X25-NETWORK` and `SYSTEM`, the same as on a real pack.
Rebuild with `python make_floppies.py` (needs `NDFS_REPO` and `NDTOOL`). Not tried: reading a
floppy from a booted SINTRAN with COPY-FILE.

## Starting X.25 at boot

`boot-example/X25-BOOT.MODE.txt` is the readable text of a mode file that starts the option the way
`X25-SYS-STRT:MODE` does (stop, buffers, profile, open), on HDLC 2 (logical units 1362 and 1363), DTE
number 110006, normal mode. Store it as for example `(SYSTEM)X25-BOOT:MODE` and call it from
`(SYSTEM)LOAD-MODE:BATC` right after the XMSG start file. On the emulator the module then comes up by
itself on a cold start, and `MODULE-STATUS` shows "OPEN in progress" / "CONNECT in progress" until the
other end answers.

Change two answers before you use it: `S` (symmetric, a loopback setting) to `DTE`, and the number
`110006` to a valid X.121 address. Both are explained below.

**XMSG must not have a link on the same HDLC controller.** With a line such as
`START-LINK,1362,,,-1,,` in the XMSG start file, XMSG sends a SABM (the link-connect request) with its
system number (`00 64`) attached about 60 times a second, and the X.25 option cannot use the unit.

## Connecting to an X.25 network: SINTRAN is the DTE

ND's own guide says which role to use. COSMOS X.25 Option Operator's Guide ND-30.034.01, section 5.6
"Communication Mode" ([Operations/Cosmos](../../../../Operations/Cosmos/ND-30.034.01%20COSMOS%20X.25%20Option%20Operator's%20Guide.md)):
DTE "must be used if the connection is to a public network"; DCE "can be used in point to point
connection when the other computer is a DTE"; symmetric "must be used for loopback modes. The link
level commands have the same address". An X.25 switch plays the network, so SINTRAN is the DTE and the
switch port is the DCE. No modem is needed: a modem is a DCE only at the electrical level (the cable),
and is invisible to the link protocol.

To set it by hand: `(X25-NETWORK)X25-COMMAND`, `CLOSE-MODULE`, `CHANGE-PROFILE` (Enter keeps each
value; answer `DTE` at "Communication mode"), `OPEN-MODULE`.

Frames seen with SINTRAN K on the emulator as `DTE` and a software X.25 switch as DCE:

| From | Frame | Meaning (X.25 2.4.2: A=03 DCE commands / DTE responses, B=01 the other way) |
|---|---|---|
| SINTRAN | `01 2F` | SABM, DTE command |
| switch | `01 63` | UA, DCE response |
| switch | `03 00` + `10 00 FB` | RESTART INDICATION, DCE command |
| SINTRAN | `03 21`, `01 20` + `10 00 FF` | RR response, RESTART CONFIRMATION as a DTE command |
| switch / SINTRAN | `03 31` / `03 31` | keepalive poll and its answer, every 30 s, no reset |

`OPEN-MODULE` answers "OPEN-MODULE ok" at once. With other pairings it can answer "No answer from
the remote link level".

- While the other end does not answer correctly, SINTRAN sends a SABM with the P bit set every 2 seconds
  (the profile's link timeout) and the link level stays at "CONNECT in progress".
- **Symmetric is for loopback only.** Against a standard peer the link comes up, but the 30 s
  keepalive resets it: SINTRAN answers a poll with `03 31`, which a DTE reads as a DCE command; the peer
  answers it, and SINTRAN takes that as an unasked-for F=1 response and resets the link.
- Profile `DCE` against a peer that is DTE also worked.
- To an I-frame with a wrong N(R) SINTRAN answers FRMR `03 97 31 00 08` (reason Z, invalid N(R)).
- After the other end has been restarted, SINTRAN may still call its link "Connected" while the new DCE
  waits for a SABM. `CLOSE-MODULE` / `OPEN-MODULE` sets it up again.

### The address must be a valid X.121 address

An X.121 international address starts with a 4-digit network code (DNIC) whose first digit is 2 to 7; a
leading 1 is not used. The manual's sample number `110006` is therefore refused by a PAD that checks the
address. A valid example in the PSS network (`Pss` is the network type in the profile) is network code
2342 (the real PSS DNIC) plus a local number: `234200000006`.

The channels of the switch port must be SINTRAN's: if the profile says two-way `1024,1031`, calls must
arrive on channels 1024 to 1031. An INCOMING CALL on channel 1 is neither accepted nor cleared; SINTRAN
only acknowledges the frame.

### PAD call result: SINTRAN clears the call

`CALL 234200000006` from an X.28 PAD, with this option loaded and nothing else:

| From | Frame | Meaning |
|---|---|---|
| switch | `03 22` + `14 00 0B 5C 234200000006 10000 ...` | INCOMING CALL, channel 1024, X.29 call user data `01 00 00 00` |
| SINTRAN, about 0.1 s later | `01 42` + `14 00 13 00 00` | CLEAR REQUEST, channel 1024, cause 0, diagnostic 0 |
| switch | `14 00 17` | CLEAR CONFIRMATION |

The X.25 path works end to end; SINTRAN refuses the call itself.

By ND's own product sheets a PAD terminal login needs a separate product, **COSMOS
X.29 SERVER, ND 10578** ([sheet](../../../Product-Info/ND-10578-A1-EN.md)) - an RT program that takes
incoming X.29 calls and passes each to a TAD through XMSG. It requires ND 10374 COSMOS Basic Module and
ND 10573 (this option). The X.25 Option itself has no X.29 server: its Operator's Guide mentions only
the X.25 Network Server X25NS, which carries XMSG between ND systems, not terminals.

UNVERIFIED: that the missing X.29 Server is the reason for this particular clear. SINTRAN gives cause 0
and diagnostic 0, which names no reason; it is the explanation that fits, not a measured one. No copy of
the server has been found, see [../COSMOS-X29-SERVER.md](../COSMOS-X29-SERVER.md).

## Reading the link program's own log

The link program logs every frame it handles, decoded. This is the best tool for a link that does not
come up, because it shows what SINTRAN itself made of each frame:

```
@(X25-NETWORK)X25-COMMAND
X25-C:CHANGE-LOG-STATUS        Module number: CR, Level: L, Log type: ON
   ... let it run 15-20 seconds ...
X25-C:CHANGE-LOG-STATUS        Module number: CR, Level: L, Log type: CLOSE
X25-C:EXIT
@(X25-NETWORK)X25-PRINTLOG     TER, CR (file (RT)X25-PL-LL:LOGD), C, Y, X25LL, CR, DTE, ALL, N
```

Answer the communication mode question with the mode the profile has, or the frame names come out
wrong. In symmetric mode the log shows `Illegal communication mode. Value = 259` and calls every frame
"Unrecognized A,C". The `Module number (0):` prompt of X25-COMMAND waits for a CR.

A good link set-up shows `Sent SABM` (A,C=000477, P=1; or 000457, P=0 after a DISC), `Rcvd UA P/F= 1`
(A,C=000563), `Rcvd RR`, `Rcvd I-frame N(S)=0 N(R)=0` with the RESTART REQUEST.

## For emulator writers: two HDLC receive rules this option depends on

XMSG sets both receive displacements of the HDLC DMA card to the same value and does not show either
fault. The X.25 option sets displacement 1 ("bytes, first block in frame") to 1 and displacement 2
("other blocks in frame") to 0, so it does.

1. **Displacement 1 belongs to every buffer that starts a frame**, not only to the buffer at list
   position 0. If later frames get displacement 2, the option reads each frame one byte too far in and
   the log says `Rcvd Illegal address A,C=000020` (bytes 1-2 of the I-frame). RECEIVER START picks
   displacement 1 for the first buffer; RECEIVER CONTINUE does not (the HDLC manual's command
   descriptions).
2. **The received byte count does NOT include the displacement.** When the card closes a received block
   it writes "the number of bytes received into the byte count" (HDLC manual, receiver list handling).
   SINTRAN's own HDLC driver adds the displacement itself, `A:=LIINT.LBYTC+DISP1=:T % RECEIVED MESSAGE SIZE`
   (`SINTRAN/NPL-SOURCE/NPL/MP-P2-HDLC-DRIV.NPL`, address 104615, and the same line in the version J
   source). With a count that is one too high, a 2-byte UA arrives as 3 bytes; the log then shows
   `Rcvd UA` but the link stays at "CONNECT in progress".

## The link program X25-LINK-C00, as read

A reading of the code, not proved on a running machine (octal addresses in the loaded image):

- 006147-006243: a received frame's address (high byte of the A,C word) is compared with the word at
  B-112. If equal, the frame is sorted as a command (I, RR/RNR/REJ, SABM 057, DISC 103, 017).
- 006244-006331: otherwise it is compared with B-110. If equal, it is sorted as a response
  (RR/RNR/REJ, UA 143, FRMR 207, DM 017). Anything else goes to a bad-frame counter.
- 005130-005175: those words are set from the mode in B-167: mode 1 sets B-112 = 1 and B-110 = 3,
  mode 2 the other way round, mode 3 B-112 = 1 and B-110 = 3, mode 4 zero. B-167 comes from the
  profile, and 3 is used when the profile word is 0 (003664-003673).
- 004171-004176 builds an outgoing RR with the address from B-110, which suggests one address per
  frame kind for both directions.

Which profile answer gives which mode number is not known. With the answer `DTE`, a UA with address 01 is
accepted on the wire (table above).

## Things to know before you start

- **The HDLC unit.** The profile uses HDLC 1 (logical units 1360 and 1361, octal). On a machine
  whose only link is HDLC 1 that is the same link XMSG uses between machines. The manual says the
  X.25 link must be "not reserved by any other system, eg., XMSG". For a test on one machine
  without a second link the profile has loopback modes: packet level loopback (the link level is
  not used) and link level loopback (the HDLC driver is used, nothing leaves the machine).
- **Tested on SINTRAN K only.** The files are version C00. Whether they work on SINTRAN L was not
  tried.
- **Not part of this extract:** the X.25 Operator Guide and Programmer Guide are in
  `Operations/Cosmos/`; the product sheets are one folder up.

## Provenance

- Product: ND 210573 COSMOS X.25 Option (using HDLC DMA), version C00, files dated 29 June 1988.
- Source pack: a SINTRAN K pack of 64656 pages, volume `PACK-ONE`.
- Related manuals: [COSMOS X.25 Option Operator's Guide](../../../../Operations/Cosmos/ND-30.034.01%20COSMOS%20X.25%20Option%20Operator's%20Guide.md),
  [COSMOS X.25 Programmer Guide](../../../../Operations/Cosmos/ND-60.227.1%20EN%20COSMOS%20X.25%20Programmer%20Guide.md).
