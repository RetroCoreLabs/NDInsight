# COSMOS X.25 Option, version C00 - extract and installer

Everything needed to put the **COSMOS X.25 Option (HDLC DMA)**, ND product 210573, version C00,
onto a SINTRAN pack that does not have it, so its behaviour can be tested and checked.

The files were read out of a real SINTRAN K pack that has the option installed and loaded.
This is **not** ND's own distribution floppy: no such floppy has been found (a scan of 1510 images
found 366 readable NDFS packs, and the option on five of them, all copies of one pack family).
On those five packs all 51 files are byte-identical.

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

## Verified on a real boot (SINTRAN K, image after Step 1)

Run on 2026-11-16 with the emulated machine, system number 100, XMSG already running. Typed by hand:

| Step | Result on the machine |
|---|---|
| `MODE (X25-NETWORK)X25-SYS-LOAD:MODE,,` (about 2 minutes) | Ran to the end. Segments made; `X25SUPV` priority 75 (segment 135B), `X25NS` priority 71 (segment 140B), both listed by `LIST-RT-DESCRIPTION`. Names without `-C00` resolved. The "NO SUCH COMMAND" and "TOO LONG LINE" lines come from the mode file's own comment text and are harmless. |
| `SINTRAN-SERVICE`: `DEFINE-HDLC-BUFFER,1360,Y,1` and `1361` | Accepted. |
| `X25-COMMAND`, `START-MODULE,,,,` | "START-MODULE ok". Warning "no link level/packet level test modules" appears until `X25-TST-LOAD` is run. |
| `CHANGE-PROFILE,,` | Each prompt shows its stored value in quotes; a bare CR keeps it. The stored defaults equal the manual's. Operation mode answered `P` (packet level loopback). Ends with "CHANGE-PROFILE ok". The DTE number was left empty. |
| `OPEN-MODULE,,,,,,` then `MODULE-STATUS` | Packet level **Active**, link level **Connected**, 128 free buffers of 148 octets. |
| `FIX X25NS`; in XMSG-COMMAND `DEFINE-REMOTE-NAME,,*X25GATE,100` and `START-NETWORK-SERVER X25NS,,,Y,,` | Both "Ok". |

Packet level test, tried the same day and **NOT working yet**:

- `X25-TST-LOAD` ran; `PACT0` and `PACT1` (priority 50) were left active, waiting on their input
  devices BAK03 and BAK04.
- Profile changed to DTE number `110006`, packet level loopback (the sample sessions use that number).
- Two terminals: `(X25-NETWORK)X25-PTEST`, process number 0 with `MODULE-ATTACH,,0` and
  `START-LISTEN,HELGE,,,,,,`; process number 1 with `MODULE-ATTACH,,0` and
  `CONNECT,2,,110006,A,HELGE`. Neither printed any "Received ..." line, and `MODULE-STATUS` kept
  "Channels in use: 0". Cause not found.
- The Operator Guide, section 7.3, says the Network Server `X25NS` must be stopped first
  (`STOP-NETWORK-SERVER X25NS,,,` in XMSG-COMMAND). I had left it running during this try; after
  stopping it the stuck test sessions did not recover, and the test was not repeated from a clean start.
- The sample sessions use `OUTPUT-FILE` and `INPUT-FILE` commands. `OUTPUT-FILE` asks for a file
  name with the default "terminal", so replies were meant for the terminal anyway.

Second try after a restart of the machine (Network Server not running, packet level log on):

- The load definitions and the stored profile (DTE `110006`, packet level loopback) survive a reboot
  on the disk, so only `DEFINE-HDLC-BUFFER`, `START-MODULE`, `CHANGE-PROFILE` (bare CR through the
  stored values), `OPEN-MODULE` and `CHANGE-LOG-STATUS` have to be repeated.
- `X25-PTEST` process 0 works: `MODULE-ATTACH,,0` returns to the `PTST:` prompt and a wrong command
  answers "Unknown command".
- `START-LISTEN,HELGE,,,,,,` again gives no answer and no prompt. `PACT0` then shows ACTIVE, I/O-WAIT
  on input device BAK03; `X25SUPV` is ACTIVE. `X25-PRINTLOG` (default log file `(RT)X25-PL-LL:LOGD`,
  which is the name the installer creates) shows only one STOP entry, so the listen request does not
  reach the packet level.
- Cause not found. What `PACT0` waits for on BAK03 is not documented anywhere in this repository.

Nothing here survives a reboot:
the buffers, profile and Network Server are runtime state, so repeat the steps after each boot.

## Install floppies (1.2 MB)

The files total 506 pages of 2 KB, which does not fit one 1.2 MB floppy (512 pages in all).
`make_floppies.py` builds two NDFS floppy images into `media/` from the master copy in `files/`:

| Image | Holds |
|---|---|
| `media/X25-DISK-1.IMG` | The option itself: 32 files (link, packet, supervisor code, network server, command, clear, diagnose and print-log programs, load and start mode files), 365 pages |
| `media/X25-DISK-2.IMG` | Test and reading material: 17 files (link and packet level test systems, demo programs, example listings) and PERFORM, 141 pages |

Both images pass `ndtool --fsck` (CLEAN) and every file was read back and compared with the manifest
while building. Users on the floppies are `X25-NETWORK` and `SYSTEM`, the same as on a real pack.
Rebuild with `python make_floppies.py` (needs `NDFS_REPO` and `NDTOOL`). Not yet tried: reading a
floppy from a booted SINTRAN with COPY-FILE.

## Starting X.25 at boot

`boot-example/X25-BOOT.MODE.txt` is the readable text of a mode file that starts the option the way
`X25-SYS-STRT:MODE` does (stop, buffers, profile, open), on HDLC 2 (logical units 1362 and 1363), DTE
number 110006, normal mode. In the test machine it is stored as `(SYSTEM)X25-BOOT:MODE` and is called
from `(SYSTEM)LOAD-MODE:BATC` right after the XMSG start file. Measured 2026-11-16 on a cold start: the
module comes up by itself and `MODULE-STATUS` shows "OPEN in progress" / "CONNECT in progress".

**XMSG must not have a link on the same HDLC controller.** The XMSG start file on that pack had
`START-LINK,1362,,,-1,,`; with it, XMSG sent a SABM (the link-connect request) with its system number
(`00 64`) attached about 60 times a second, and the X.25 option could not use the unit. The line was
removed from `(UTILITY)XMSG-STARTEX-L03:MODE` on the test pack.

## HDLC link trace, first result (2026-11-16)

RetroCore dials out (`device add HDLC 2 --connect=127.0.0.1:2362` in `RetroCore.ini`) to an `x25switch`
network-side trunk (`transport = hdlc-tcp`, `mode = dce`). Frames decoded in order from the capture:

- SINTRAN sends SABM with the P bit set, address 01, every 2 seconds (the profile's link timeout).
- The switch answers within a millisecond: UA (address 01), RR (address 03) and an I-frame (address 03)
  with a RESTART REQUEST packet.
- About 0.1 s later SINTRAN sends DM (address 03) and, 2 s after its SABM, the SABM again. It never sends
  anything else. The link level stays at "CONNECT in progress".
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
wrong. The `Module number (0):` prompt of X25-COMMAND waits for a CR.

## Second result: the HDLC card shifted every frame but the first by one byte (fixed)

The first log said `Rcvd Illegal address A,C=000020` for the switch's frames: `000020` is bytes 1-2 of
the I-frame, so the link program read each frame one byte too far in. The X.25 link sets the HDLC
card's receive displacement 1 ("bytes, first block in frame") to 1 and displacement 2 ("other blocks
in frame") to 0. RetroCore's HDLC card gave displacement 1 only to the buffer at list position 0, not
to every buffer that starts a frame, so every other frame landed one byte early. Fixed in RetroCore
(`DMAControlBlocks.cs`, with `HDLCDisplacementTests`) and in nd100x
(`src/devices/hdlc/dma_control_blocks.c`, with `tests/test_hdlc_displacement.c`). XMSG never showed it
because XMSG sets both displacements to the same value. Only RECEIVER START picks displacement 1 for
the first buffer; RECEIVER CONTINUE does not (the HDLC manual's command descriptions).

After the fix the log decodes every frame correctly: `Rcvd UA P/F= 1`, `Rcvd RR`, `Rcvd I-frame
N(S)=0 N(R)=0` with the RESTART REQUEST.

## Fourth result: the received byte count was one too high, and the link comes up (2026-11-16)

When the HDLC card closes a received block it writes "the number of bytes received into the byte
count" (HDLC manual, receiver list handling). That count does NOT include the displacement: SINTRAN's
own HDLC driver adds it back itself, `A:=LIINT.LBYTC+DISP1=:T % RECEIVED MESSAGE SIZE`
(`SINTRAN/NPL-SOURCE/NPL/MP-P2-HDLC-DRIV.NPL`, address 104615, and the same line in the version J
source). RetroCore and nd100x both wrote the count WITH the displacement, so with displacement 1 = 1
every received frame looked one byte longer than it was. Fixed in both, same files and tests as above.

With both receive fixes, the switch's port as DTE, and the switch dialling RetroCore (the switch's new
`tcp = dial` setting, see below), the link came up for the first time. Decoded from the capture of
port 2362:

| from | frame | meaning |
|---|---|---|
| SINTRAN | `01 43` | DISC |
| switch | `03 0F` | DM |
| SINTRAN | `01 2F` | SABM |
| switch | `03 63` | UA - link set up |
| switch | `01 01`, `01 00 10 00 FB 00 00` | RR, then I-frame with the X.25 RESTART REQUEST |
| SINTRAN | `03 21` | RR, acknowledges it |
| SINTRAN | `01 20 10 00 FF` | I-frame with the X.25 RESTART CONFIRMATION |

What then broke it was the switch (RetroIO's LAPB engine), and both faults are fixed with tests:

- its own SABM, refused by the DM, stayed marked as "waiting for a UA", so 3 s after the link came up
  T1 sent it again without resetting the switch's counters;
- the switch's next poll then carried N(R)=1 into a link SINTRAN had just reset, and SINTRAN answered
  FRMR `03 97 31 00 08` (reason Z, invalid N(R)).

X.25 2.4.4.1 and 2.4.5.11.1 say a station never sends its SABM again into a link that is set up; with
crossing SABMs it enters information transfer on the UA or when T1 runs out. The switch also reported
"data transfer" upward before its own SABM was answered, which is why it sent the Restart early.

### The right pairing: SINTRAN is the DTE, the switch port is the DCE

ND's own guide says which to use. COSMOS X.25 Option Operator's Guide ND-30.034.01, section 5.6
"Communication Mode" ([Operations/Cosmos](../../../../Operations/Cosmos/ND-30.034.01%20COSMOS%20X.25%20Option%20Operator's%20Guide.md)):
DTE "must be used if the connection is to a public network"; DCE "can be used in point to point
connection when the other computer is a DTE"; symmetric "must be used for loopback modes. The link
level commands have the same address". The switch plays the network, so SINTRAN is a DTE and the
switch port a DCE (`mode = dce`). No modem is needed: a modem is a DCE only at the electrical level
(the cable), and is invisible to the link protocol; the DCE that LAPB talks about is the network's
port, which is what the switch is.

The boot file `(SYSTEM)X25-BOOT:MODE` on the test pack sets "symmetric", which is a loopback setting.
Against a standard peer that broke the 30 s keepalive: SINTRAN answered a poll with `03 31`, which a
DTE reads as a DCE command; the switch answered it, SINTRAN took that as an unasked-for F=1 response
and reset the link. (Profile `DCE` against a switch DTE also worked, but it is the roles backwards.)

Measured 2026-11-17 07:35, SINTRAN `DTE`, switch `mode = dce`, `tcp = dial`, port 2362:

| From | Frame | Meaning (X.25 2.4.2: A=03 DCE commands / DTE responses, B=01 the other way) |
|---|---|---|
| SINTRAN | `01 2F` | SABM, DTE command |
| switch | `01 63` | UA, DCE response |
| switch | `03 00` + `10 00 FB` | RESTART INDICATION, DCE command |
| SINTRAN | `03 21`, `01 20` + `10 00 FF` | RR response, RESTART CONFIRMATION as a DTE command |
| switch / SINTRAN | `03 31` / `03 31` | keepalive poll and its answer, every 30 s, no reset |

`OPEN-MODULE` answered "OPEN-MODULE ok" at once; with the other pairings it answered "No answer from
the remote link level".

To set it by hand: `(X25-NETWORK)X25-COMMAND`, `CLOSE-MODULE`, `CHANGE-PROFILE` (Enter keeps each
value; answer `DTE` at "Communication mode"), `OPEN-MODULE`.

### The test pack's X.25 address is not a valid X.121 address

The profile on the test pack gives SINTRAN the DTE number `110006`, network type `Pss`. An X.121
international address starts with a 4-digit network code (DNIC) whose first digit is 2 to 7; a leading
1 is not used. A PAD call to `110006` through the RetroIO PAD (2026-11-17) was refused by the PAD
itself, "Invalid address format", before any packet left it (`X121.IsValidAddress`, the zone-digit
check) - the PAD is right. The fix chosen: give SINTRAN a PSS address, network code 2342 (the real PSS
DNIC) plus a local number, `234200000006`, and set the switch's `dnic` and route to 2342.

### PAD test set-up

- Switch: the SINTRAN line as `[port.0]` (`type = trunk`, `transport = hdlc-tcp`, `mode = dce`,
  `tcp = dial`, port 2362), and an access port for PADs, `[port.1]` (`transport = xot`, `mode = dce`,
  `127.0.0.1:1998`). A `dnic` route sends calls for 2342 out of port 0.
- PAD: RetroX25 `x25pad -x 127.0.0.1:1998 --telnet-port 2323`; telnet to port 2323 gives an X.28 `PAD>`
  prompt, `CALL <address>` places the call.
- The switch port's channels must be SINTRAN's: the profile says VC two-way `1024,1031`, so the port has
  `lci_base = 1024`, `lci_count = 8`. With the default (channels from 1) the INCOMING CALL arrived on
  channel 1 and SINTRAN neither accepted nor cleared it - it only acknowledged the frame.
- The PAD makes one XOT connection per telnet session and does not dial it again: after a switch restart,
  open a new telnet session or every call is cleared at once (`CLR NP C:13`).
- After a switch restart SINTRAN may still call its link "Connected" while the new switch, a DCE, waits for
  a SABM. `CLOSE-MODULE` / `OPEN-MODULE` sets it up again.

### PAD call result, 2026-11-17: the call reaches SINTRAN and SINTRAN clears it

`CALL 234200000006` from the PAD, decoded on port 2362:

| Time | From | Frame | Meaning |
|---|---|---|---|
| 07:53:14.117 | switch | `03 22` + `14 00 0B 5C 234200000006 10000 ...` | INCOMING CALL, channel 1024, X.29 call user data `01 00 00 00` |
| 07:53:14.234 | SINTRAN | `01 42` + `14 00 13 00 00` | CLEAR REQUEST, channel 1024, cause 0, diagnostic 0 |
| 07:53:14.236 | switch | `14 00 17` | CLEAR CONFIRMATION |

The PAD shows `CLR DTE C:0 D:0`. The X.25 path works end to end; SINTRAN refuses the call itself.

Why, by ND's own product sheets (verified): a PAD terminal login needs a separate product, **COSMOS
X.29 SERVER, ND 10578** ([sheet](../../../Product-Info/ND-10578-A1-EN.md)) - an RT program that takes
incoming X.29 calls and passes each to a TAD through XMSG. It requires ND 10374 COSMOS Basic Module and
ND 10573 (this option). The X.25 Option itself has no X.29 server: its Operator's Guide mentions only
the X.25 Network Server X25NS, which carries XMSG between ND systems, not terminals.

UNVERIFIED: that the missing X.29 Server is the reason for this particular clear. SINTRAN gives cause 0
and diagnostic 0, which names no reason; it is the explanation that fits, not a measured one.

Searched 2026-11-17: the 366 readable NDFS images under the local ND image archive hold no X.29 Server.
The only X.29 files found are `(SYSTEM)COS-X29-PAD-B02:ADDR` and `(SYSTEM)KBS-X29-PAD-A00:ADDR`, which
belong to the X.29 PAD product (ND 10405, the calling side), not the server.

### The switch's port and the TCP direction

On an `hdlc-tcp` port the X.25 role (`mode = dte` or `dce`) used to decide which end opens the TCP
connection too (DCE listened, DTE dialled). The TCP connection is only the emulated cable, so this is
now a separate setting: `tcp = listen` or `tcp = dial` (not written = as before). The test setup
here: switch port `mode = dte`, `tcp = dial`, `host = 127.0.0.1`, `port = 2362`; RetroCore
`device add HDLC 2 --listen=2362`.

### Things that cost time

- **Attaching the DAP debugger to RetroCore stops the machine** in its console debugger, like Ctrl-E.
  SINTRAN looks hung; `cont` in the RetroCore console resumes it. Recorded as a RetroCore bug.
- **nd100x in WSL cannot dial 127.0.0.1 on Windows** (that is WSL's own loopback). Windows CAN reach
  ports nd100x listens on, so let nd100x listen and the switch dial. This disk, set up for RetroCore,
  gave no login on nd100x (its terminals are numbered 39-50, the disk's are 5-10); not looked into.

## Third result: a correct UA does not move the link state (written before the fourth result)

The byte-count fault of the fourth result fits this (a 2-byte UA arrived as 3 bytes), but this exact
DTE-profile case was not run again after the fix, so that is not proved.

In DTE mode (profile answer `DT`) the log shows, every 2 seconds:

- `Sent SABM` (A,C=000477, P=1; or 000457, P=0 after a DISC)
- `Rcvd UA P/F= 1` (A,C=000563), then `Rcvd RR` and `Rcvd I-frame`
- the third word of the control block's second row goes 0 to 1 when the SABM is sent, stays 1 after
  the UA, and the next SABM follows at the timeout. The link stays "CONNECT in progress".

So the frame arrives and is decoded, and the state machine still does not take it. The cause is not
known.

What the code of X25-LINK-C00 shows (read 2026-11-16, octal addresses in the loaded image; a reading,
not yet proved on the running machine):

- 006147-006243: a received frame's address (high byte of the A,C word) is compared with the word at
  B-112. If equal, the frame is sorted as a command (I, RR/RNR/REJ, SABM 057, DISC 103, 017).
- 006244-006331: otherwise it is compared with B-110. If equal, it is sorted as a response
  (RR/RNR/REJ, UA 143, FRMR 207, DM 017). Anything else goes to a bad-frame counter.
- 005130-005175: those words are set from the mode in B-167: mode 1 sets B-112 = 1 and B-110 = 3,
  mode 2 the other way round, mode 3 B-112 = 1 and B-110 = 3, mode 4 zero. B-167 comes from the
  profile, and 3 is used when the profile word is 0 (003664-003673).
- 004171-004176 builds an outgoing RR with the address from B-110, which suggests one address per
  frame kind for both directions. If so, in mode 1 a UA from the network must carry 03, while X.25
  says the network answers with 01. NOT VERIFIED: SINTRAN's own log decoder reads the same frames in
  the standard way in DTE mode, which does not fit this reading.

Measured on the wire, both with the switch answering in the X.25 way (UA with address 01):

| Profile mode | SINTRAN sends | Link comes up |
|---|---|---|
| DTE | SABM and DISC with 01, DM with 03 | no |
| DCE | SABM and DISC with 03 | no |

The switch answers SABM with UA 01 in both cases, also when SINTRAN's SABM carries 03. It also answers
a SABM with P=0 by a UA with F=1. Both are switch faults (in X.25 the F bit equals the P bit, and a
DCE should not take a SABM with address 03 as a command).

The boot file `(SYSTEM)X25-BOOT:MODE` sets the communication mode back to symmetric on every boot.
In symmetric mode the log shows `Illegal communication mode. Value = 259` and calls every frame
"Unrecognized A,C", so test in DTE mode until that is understood.

## Things to know before testing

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
