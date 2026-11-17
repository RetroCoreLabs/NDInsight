# KBS-PAD-GATE A00 - an X.29 PAD for calling out from SINTRAN

An X.29 PAD program: a user at a SINTRAN terminal calls a remote host over X.25 and works on it
as if the terminal were connected there. It calls OUT. It does not let a PAD user log in to
SINTRAN; that needs the COSMOS X.29 Server (ND 10578), which has not been found on any image.

Read out of the Tor disk (`tor-disk.img`, volume PACK-ONE, 848 files, machine D104). The same
pack is also on `scsi-k.img`, `test.IMG`, `scsi-1.img` and `MacDisk.img`; every file below has the
same checksum on all of them.

## What is here

| Folder | Content |
|---|---|
| `files/` | the files exactly as on the pack, parity bits and all, by SINTRAN user |
| `readable/` | the text files with the parity bit stripped and CR turned into a line break |
| `manifest.json` | access bits, size, holes and MD5 of each file, and which ones were installed on the test machine |

| File | What it is |
|---|---|
| `(UTILITY)KBS-PAD-GATE-A00:PROG` | the PAD program, 106052 bytes |
| `(SYSTEM)KBS-X29-PAD-A00:ADDR` | address book: the company's other ND machines (X1XX, X701 ...) |
| `(SYSTEM)COS-X29-PAD-B02:ADDR` | address book: outside databases on the Swedish public network (Telebox, Borsen ...) |
| `(SYSTEM)XCL001FD:CONF` | the office menu; item `extdb: kbs-pad` ("external databases") starts the PAD |
| `(SYSTEM)INSTALL:MODE` | the site's install job: dumps `KBS-PAD-GATE` as a reentrant program |
| `(SUPERVISOR)HENT-MODE:MODE` | cold-start job; runs `DUMP-REENTRANT` and `LOAD-SUBSYS` |
| `(SUPERVISOR)DUMP-REENTRANT:MODE` | `@DUMP-PROG-REENT KBS-PAD-GATE (UTILITY)KBS-PAD-GATE:PROG` |
| `(SUPERVISOR)LOAD-SUBSYS:MODE`, `LOAD-MODE:MODE` | the rest of the boot ladder, for reference |

The address file format, one host per line: `name,,profile,DTE address,facilities,call user data,`,
then a `+` line and the default profile name(s).

## How it reaches X.25

The program does not drive a line itself. It talks through XMSG to the name **`*X25GATE`** (and,
if accounting is on, to an accounting server `*X29ACC`). These names are seen in the program's
own text. `*X25GATE` is the name the COSMOS X.25 Option defines for its network server (see
[../COSMOS-X25-OPTION-C00/](../COSMOS-X25-OPTION-C00/README.md) and the operator's guide
ND-30.034.01 section 4.4.1).

On D104 the X.25 line was on another machine. Neither boot file loads X.25 there, and the pack's
XMSG routing text holds `DEFINE-REMOTE,,*X25GATE 19293` (Lund regional office) and
`*X25GAT3` ... `*X25GATD` for other offices. So D104 used a neighbour's X.25 over Ethernet.

The program's help text says accounting can be switched off ("Use internal accounting or not").
UNVERIFIED: whether the program runs at all with accounting off and no `*X29ACC`.

Commands seen in the program: `CONNECT-TO`, `DISCONNECT`, `DEFINE-HOST-ENTRY`,
`CHANGE-HOST-ENTRY`, `DEFINE-PROFILE-ENTRY`, `CHANGE-PROFILE-ENTRY`, `CHANGE-CHARACTERS`,
`SET-TIMEOUT-VALUES`, `CHANGE-X25-MODE`, `BPUN-DUMP`.

## Installing on a SINTRAN K test machine

1. Copy `files/UTILITY/KBS-PAD-GATE-A00.PROG` to `(UTILITY)KBS-PAD-GATE-A00:PROG` and the two
   `:ADDR` files to user SYSTEM, byte-exact (no parity change).
2. `@DUMP-PROG-REENT KBS-PAD-GATE (UTILITY)KBS-PAD-GATE-A00:PROG` as SYSTEM.
3. The COSMOS X.25 Option must be running with its network server started and `*X25GATE`
   defined (see the option's README).

User SYSTEM on the test pack already had 256 files, the limit for one object block; it needed a
second block (`@GIVE-OBJECT-BLOCKS SYSTEM,2`) before the address files would fit.

## Test result, 2026-11-17: calling out works

Test machine: SINTRAN K (system 100) under RetroCore, COSMOS X.25 Option C00 on HDLC 2 as DTE
234200000006, cabled to the RetroX25 switch (network code 2342, port in DCE mode). After a cold
boot the start-up job brought X.25 up (packet level Active, link level Connected). Then, by hand:

```
@FIX X25NS
@XMSG-COMMAND
X-C:DEFINE-REMOTE-NAME,,*X25GATE,100
X-C:START-NETWORK-SERVER X25NS,,,Y,,
X-C:EXIT
@DUMP-PROGRAM-REENTRANT KBS-PAD-GATE (UTILITY)KBS-PAD-GATE-A00:PROG
@KBS-PAD-GATE
COSMOS BYGG-PAD Program Version B02Prel June 27, 1990
Special issue to test FUNCTION-KEY Filter.
X29-PAD:CONNECT-TO 23420000
Entering data transfer mode...
Type <CTRL P><i> to return to PAD command (local) mode.
The X.25 connection is established.
Switch-Sintran (DNIC 2342) - X.25 Switch Management
Username:
X29-PAD:DISCONNECT
Received: 63 character(s) in 1 packets ( 1 segments )
Sent: 0 character(s) in 0 packets ( 0 segments )
The X.25 connection is cleared.
```

The same day `(SYSTEM)X25-BOOT:MODE` on the test machine got the network server steps at its
end (`@FIX X25NS`, then in XMSG-COMMAND `DEFINE-REMOTE-NAME,,*X25GATE,100` and
`START-NETWORK-SERVER X25NS,,,Y,,`). After a cold boot with that file, nothing typed by hand,
`@KBS-PAD-GATE` and `CONNECT-TO 23420000` reached the switch again. The reentrant program
`KBS-PAD-GATE` survives a reboot; dumping it again answers "NAME ALREADY USED ON REENTRANT
SUBSYSTEM".

### Calling our own X.25 services, 2026-11-17

Switch config for this: one extra port per service, prefix routes 23420001 and 23420002, and 2343
to an XOT trunk that dials the RetroX25 Desktop runtime on TCP 1997.

| Called | What it is | Result |
|---|---|---|
| 23420001 | RetroX25 `x25echo` (C#) | Works: greeting, "hello from sintran" echoed with CR LF, `exit` gives "Goodbye." and an X.29 invitation to clear, which the PAD handles ("PAD message: Disconnect received from remote host.") |
| 23420002 | x25emu `x25echo` (C, in WSL, attached to the switch over the WSL network) | Works: "hello c echo" comes back byte for byte; no greeting |
| 23430200 | built-in TAD service of the RetroX25 Desktop runtime (C#) | Works: banner, `TAD>`, `HELP`, echo with "Analysis: 22 chars, alphabetic", `QUIT` clears. Its X.29 SET (parameters 2=0, 3=0x7E, 4=1, 14=0, sent with the Q bit) is accepted |
| 23420003 | x25emu `x25tadsrv` (C, in WSL), written the same day as the C counterpart of the C# TAD service | Works: banner, `HELP`, echo with analysis, `LOREM 300` and `LOREM 1000` (numbered test lines; 78 KB, all 1000 lines arrived once and in order, checked from the switch's packet log), `QUIT` with its goodbye shown |

x25emu's own "TAD" (`src/tad`) is a terminal adapter that calls out, so it cannot be called; that
is why `x25tadsrv` was written.

Three more things the C service showed up:

- **SINTRAN's PAD loses the goodbye when the host clears at once.** The C# TAD says goodbye and
  clears straight away; the PAD counted the goodbye packets but did not print them, and printed
  them at the start of the NEXT call ("QUIT / Goodbye! / Connection will be cleared..." before
  anything was typed). `x25tadsrv` instead sends the X.29 invitation to clear and lets the PAD
  clear; then the goodbye shows and nothing is left over. The C# service is in RetroIO's
  `src/BUGS.md`.
- **The switch dropped an answer on another channel number on a listening XOT port** (fixed in
  RetroIO the same day, with a test). XOT identifies a call by its TCP connection, and the
  number in a packet "has no significance" (RFC 1613). x25emu's client answers every call on
  its own number; the switch accepted that only on a connection it had dialled itself, so a call
  to `x25tadsrv` once stayed hanging and the PAD said "No response from the X.25 module".
- **A burst of link resets** (76 in one second) right after the switch's line to SINTRAN
  connected, before it settled. Not explained yet.

Two faults showed up on the way, both in the switch, not in the services:

- **A cleared management call left its console session alive** (fixed in RetroX25 the same day,
  `ManagementHost.OnPortCallCleared`, with a test). SINTRAN cleared a console call on channel
  1031; the next call on channel 1031, to the TAD, was joined by the old console, which answered
  `HELP` with "Password:" and a typed line with "Login incorrect." inside the TAD session.
- **The first call after a switch start is cleared** (open, RetroIO `src/BUGS.md`). On link-up the
  switch sends RESTART INDICATION `10 00 FB 00 00`; SINTRAN's CALL REQUEST comes before its RESTART
  CONFIRMATION `10 00 FF`, the switch routes the call anyway, and SINTRAN clears it (cause 0,
  diagnostic 0; the PAD shows "Cause 0, Diagnostic 255") right after the confirmation. Seen on four
  first calls; a second try always works. Which side breaks the X.25 restart rules is not yet read.

23420000 is the switch's own management address; it answered with its login text. So a SINTRAN
user can reach an outside X.29 host through this program. No accounting server was defined and
the call was not refused for it. The program's banner calls itself "COSMOS BYGG-PAD B02Prel", not
A00 as the file name says.
