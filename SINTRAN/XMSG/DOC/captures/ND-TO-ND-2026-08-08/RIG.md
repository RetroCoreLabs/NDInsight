# Two SINTRAN machines on one HDLC line: captures of D102 and D103

These captures show two SINTRAN III machines, D102 and D103 (RetroCore emulator), talking to each other over XMSG and COSMOS with no other
software in between. They are the reference for what a real client and a real server send. The line is TCP port 10370: D102 listens, D103
dials.

| File | Holds |
|---|---|
| `nd-to-nd.pcapng` | the file listing of section 2 |
| `nd-to-nd-scenarios.pcapng` | a file read with its close, two file creations with names of different length, two terminal sessions ended by the far side |
| `nd-to-nd-outofstep.pcapng` | a listing after XMSG was restarted on one side |
| `nd-to-nd-tad-ending.pcapng` | a terminal session ended by the client |
| `nd-to-nd-fa-ops.pcapng` | `RENAME-FILE` |
| `fa-edge-cases.pcapng`, `verify-conversation-word.pcapng` | not described here |

`fa_view.py`, `decode_hub.py` and `linkopen.py` print such captures.

## 1. The set-up

On **D102**:

```
X-C:  DEF-REMOTE,,D103 103          note the SPACE before the number
X-C:  START-LINK,1360,,,-1,,        LU is OCTAL, -1 = retry forever
@     MODE (PACK-ONE:COSMOS-BASIC)COS-START-E04:MODE,,
@     SET-AVAILABLE                 in the same session: the mode file ends with SET-UNAVAILABLE
```

and on **D103**:

```
X-C:  DEF-REMOTE,,D102 102          "Another port already has this name": the name was still there, no harm
X-C:  START-LINK,1360,,,-1,,
```

`COS-START-E04:MODE` starts the file server. Without it a remote listing answers `REMOTE FILE SERVER IS NOT AVAILABLE`, although the link is
up. It reports `Server 1 started.     No of FACs attached: 30`.

If `X-COMM` answers "XMSG is either not generated, not loaded or not started", XMSG is started with `START-XMSG` in `@SINTRAN` ("OK: XMSG
started.").

```
No  Addr. State Sysid Rcv Xmit  Lun Timeout  Soft-stat-hard TXData/Retry/RXBad
 1 152164  Run   103 40RR 40RR 1360  10/Off       0       0          0/0/0
```

## 2. A listing

`LI-FI D102(SYSTEM).,,` typed on D103:

```
FILE 0 : D102.(PACK-ONE:SYSTEM)SINTRAN:DATA;1
FILE 1 : D102.(PACK-ONE:SYSTEM)MACM-AREA:DATA;1
...
FILE 9 : D102.(PACK-ONE:SYSTEM)PAPERTAPE-READER:;1
```

On the wire, the connect exchange starts at Flags 1 `0000`:

```
103 -> 102  2113 000E 0066 0067 0000 0022 DDEF   2100 86E4 0066 0000 0067 044C 0022
            1B41 0012 FF0A "*FA-SERVER" FE04 "D102" 07E2 0000 0002 6400 A200 FF00
102 -> 103  2113 0003 0067 0066 0000 0001 DE1B   the acknowledgement
102 -> 103  2113 000E 0067 0066 0000 0022 DDEF   ... 1B02 0012 FF0A "*FA-SERVER" FE04 "D102" ...
103 -> 102  ... F1 0001 ...                       the next exchange
```

The letter has `1B41`, and the answer with the same text has `1B02`: the service byte is different in a letter and in its return.

## 3. Names of files on another system

In `COPY-FILE` a new remote file is quoted, with the system in front of the quotes. `CREATE-FILE` and `RENAME-FILE` take the name without
quotes:

```
COPY-FILE D102(SYSTEM)."NDNEW1:TXT",NDTEST1:OUT    accepted, creates the file
CREATE-FILE D102(SYSTEM).NDNEW9:TXT,10             accepted
CREATE-FILE D102(SYSTEM)."NDNEW1:TXT",10           ILLEGAL CHARACTER IN PARAMETER
CREATE-FILE "D102(SYSTEM).NDNEW1:TXT",10           UNKNOWN REMOTE SYSTEM NAME
RENAME-FILE D102(SYSTEM).NDNEW1:TXT,NDREN1:TXT     accepted
```

The captures have creations with a short and a long name (`NDNEW1:TXT`, `NDLONGERNAME12:DATA`), which tells a field from padding.

## 4. The sequence number (Flags 1)

`nd-to-nd-outofstep.pcapng`: both sides were at `0x0134` when XMSG on D102 was stopped and started. D102's count began again at zero. The
listing typed on D103 afterwards worked.

The two directions count separately:

```
D103 -> D102   F1 = 000F  0010  0011  0012  0013 ...
D102 -> D103   F1 = 001B  001C  001D  001E  001F ...
```

The connect, from the same capture:

```
103 -> 102  2113 000E 0066 0067 0015 0022 DDDA   the *FA-SERVER letter      F1 = 0015
102 -> 103  2113 0003 0067 0066 0015 0001 DE06   the acknowledgement        F1 = 0015  ECHOES
102 -> 103  2113 000E 0067 0066 0020 0008 DDE9   the CONNECTION CONFIRM     F1 = 0020  ITS OWN
            ... 07D2 0002 0004 6400
103 -> 102  2113 0003 0066 0067 0020 0001 DDFB   the acknowledgement        F1 = 0020  ECHOES
```

**An acknowledgement repeats the sender's number. A frame that a system originates carries its own count**, also when it is an answer: the
confirmation has `0x0020`, the letter `0x0015`.

Here both counters began again, because stopping XMSG took the link down at both ends. A node that restarts its own count while the other
side goes on counting has its frames thrown away as old. See [../TRIO-SEQUENCE-2026-08-11/FINDINGS.md](../TRIO-SEQUENCE-2026-08-11/FINDINGS.md).

## 5. The end of a file conversation

From the `COPY-FILE` read in `nd-to-nd-scenarios.pcapng`:

```
103 -> 102  2113 000E 0066 0067 0103 000A DD04   2100 8284 0066 05CD 0067 044C 000A
            0782 0040 000C 8000 0000                      the finished message
102 -> 103  2113 000E 0067 0066 0103 0008 DD06   2100 8284 0067 044C 0066 05CD 0008
            07C0 000C 0040 0000                           the close, 8-byte body
```

The close is **`07C0 <w2> <w1> 0000`**: an 8-byte body with the two words of the release the other way round, since each side puts its own
conversation number first. See [../../CARVE-FA-SEAT-LEAK-2026-08-18.md](../../CARVE-FA-SEAT-LEAK-2026-08-18.md).

## 6. CONNECT-TO: the local character, and how a session is ended

`CONNECT-TO` with no system name gives a `C-T:` prompt. Its own `HELP`:

```
The ASCII character : 0 octal, will terminate your connection if
typed twice within 3 seconds.After you log out, the remote connection
can be terminated by typing this character once.

          HELP  <COMMAND: >
          LIST-SYSTEMS  <SYSTEM-NAME: >
          CONNECT-TO  <SYSTEM NAME: >
          LIST-LOCAL-CHARACTER
          LIST-TIMEOUT-VALUES
          EXIT
          SERVICE-PROGRAM
```

`SERVICE-PROGRAM` gives `CT-SERV:` and more commands:

```
          CHANGE-LOCAL-CHARACTER  <ASCII VALUE: >
(SYSTEM): RECONNECT-TAD  <TAD LOGICAL UNIT NO: >  <SYSTEM-NAME: >
(SYSTEM): SET-TIMEOUT-VALUES  <NOT LOGGED IN: >  <NOT ACTIVE: >
(RT):     CHANGE-CONNECT-TYPE  <DESIRED TAD TYPE: >
(RT):     TIMEOUT-OFF / TIMEOUT-ON
          INITIALIZE-SCRIPT  <SCRIPT-FILE: >
          DUMP-PROGRAM  <PROG-FILE: >
          RESTART-PROGRAM
```

**The value is octal.** After `CHANGE-LOCAL-CHARACTER 30`, `LIST-LOCAL-CHARACTER` answers `OCTAL VALUE OF LOCAL CHARACTER: 30`, and the next
connection prints `LOCAL CHARACTER IS : 30 (ascii value)`. It is 30 octal = 0x18, in spite of "(ascii value)".

**The two characters must arrive one by one.** Two NULs in one TCP packet did nothing; two NULs in separate packets ended the session. A
telnet connection also uses NUL as padding after CR, so a program between the user and the machine can lose it.

What the user sees:

```
-- DISCONNECTED FROM: D102 --
Returning to: D103 , as user: SYSTEM
```

There is no `-- CONNECTION TIMEOUT --` and no `--EXIT--`, and the remote user was still logged in. When the far side ends the session (a
remote `LOGOUT` or the idle time-out), the time-out text comes first.

On the link, the last data frame and the frame that ends the session:

```
data     2113 000E 0066 0067 000A 0108 DCFF   2100 9694 0066 05C7 0067 044C 0108   0000 0002 1800
ending   2113 000E 0066 0067 000B 0008 DDFE   2100 8294 0066 05C7 0067 044C 0008   0000 0002 0900
```

The body is a length, `0002`, and a TAD message with no data: `18 00` is DUMM (`0x18`), `09 00` is DCON (`0x09`), disconnect. So the client ends
with a DCON, in a control frame: frame flags `82` and Flags 2 `0008`, where data has `96` and `0108`.

## 7. RENAME-FILE is operation 0x000C with sub-function 0x009A

`nd-to-nd-fa-ops.pcapng`, `RENAME-FILE D102(SYSTEM).NDNEW1:TXT,NDREN1:TXT`. A listing afterwards has the same file number with the new name:

```
FILE 46 : D102.(PACK-ONE:SYSTEM)NDREN1:TXT;1        same file number, new name
```

Operation codes in the whole capture:

```
6 x 0x000C     4 x 0x0002     2 x 0x0003
```

The rename:

```
07F0 0004 81 00 D761   92 000C   92 0002   F2 0001   92 009A   F2 0002
     8C 80 59  B0 3C  "NDNEW1:TXT" 27 00.. 00        the existing entry, 0x3C = 60 bytes
     86CF ...  B0 19  "NDREN1:TXT" 27 27 00 27 ...   the new name, 0x19 = 25 bytes
```

`0x000C` is thus a family of operations on file *entries*, and the fourth tagged word chooses which:

| sub-function | action |
|---|---|
| `0x0078` | next FILE entry (the walk) - and a NAMED lookup reuses it, with the name in the body |
| `0x00A4` | the DIRECTORY entry |
| `0x008C` | the USER entry |
| **`0x009A`** | **change a file entry - what RENAME-FILE sends** |

The operation word, the sub-function word, and that the old and the new name go in one request, are measured. What the fields inside the two
`B0` records (60 and 25 bytes) mean is concluded from their shape. `0x04 Change-file-entry-id` is in the list of command names read from
the program ([FA-COMMAND-NAMES-READ-FROM-BINARY-2026-08-06.md](../../FA-COMMAND-NAMES-READ-FROM-BINARY-2026-08-06.md)), but `RENAME-FILE` does
not send it.
