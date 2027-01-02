# Bringing XMSG, COSMOS and the file server up: the order, and what goes wrong

Measured on D100, an emulated ND-100 with SINTRAN III, XMSG L03 and COSMOS Basic E04. After a restart of XMSG the services have to come
back in a fixed order, and several of the error texts point at the wrong thing.

## The file server needs TAD, and says so obscurely

`FS-ADMINISTRATOR` -> `SELECT-FSA` -> `START-SERVER 1,,,,` answers:

```
Terminal access not running or unknown port name
```

That is not about a port name. **TAD is not running.** The bring-up order is fixed:

1. stop XMSG        `SIN` -> `STOP-X` -> `EXIT`
2. start XMSG       `SIN` -> `START-X` -> `EXIT`
3. **TAD**          `START-TAD`, `TADA`, `SET-AVAIL`
4. XMSG config      `X-COMM` -> `DEF-REMOTE,,<name> <number>` per system, `START-LINK,1362,,,-1,,`,
                    `ENABLE-ROUTE-THROUGH`, `EXIT`
5. COSMOS           `MODE (PACK-ONE:COSMOS-BASIC)COS-START-E04:MODE,,` then `SET-AVAILABLE`
6. friends          `X-COMM` -> `DEFINE-FRIEND-SYSTEM <number>` per system, `EXIT`
7. file server      `ABORT FSART`, `RT FSART`, then `FS-ADMINISTRATOR` -> `SELECT-FSA,,,,` ->
                    `START-SERVER 1,,,,` -> expect `No of FACs attached: 30`

Without step 3, step 7 cannot work, however often it is tried. COSMOS's own start MODE starts the FSA itself and fails in the same way
for the same reason, which looks as though COSMOS is broken.

**Friends go after COSMOS** - it wipes them - and `DEF-REMOTE` clears the friend flag of the system
it names, so 6 must follow both 4 and 5.

`START-SERVER` on a machine without TAD prints `--- please wait ---`, then the error, and then the terminal line takes no more input,
ESC included.

## The COSMOS start MODE ends with SET-UNAVAILABLE

`(PACK-ONE:COSMOS-BASIC)COS-START-E04:MODE` finishes with `@SET-UNAVAILABLE`. After it, every terminal answers `SYSTEM UNAVAILABLE`
instead of `ENTER`, also for SYSTEM. Transfers, XMSG and the file server all go on working.

Give `@SET-AVAILABLE` at once after the mode file, from the line that is logged in. A remote batch job does not help: its `@ENTER` is a
login like any other, and its output file came back blank.

## ESC does not reach a program that waits in XMPFRCV

A task that waits in `xmpfrcv` with `XFWTF` is suspended inside the monitor call. ESC sets the break and nothing happens, not on the
first press and not on ten. The break works when a message arrives and the call returns. So a server on a terminal line is stopped by
ESC **and** a message to its port, and it holds that line for as long as nobody can reach it. An RT program has no terminal to hold.

## SINTRAN logs an idle terminal out, with its programs

```
IF NO ACTIVITY ON THE TERMINAL, YOU WILL BE LOGGED OUT IN 1 MINUTE
 *** ABORTED BY SYSTEM ***
 05.38.15     18 AUGUST   1998
--EXIT--
```

This needs no operator. A program that runs on that line goes with it.

## Waking a system entry that is dead: LIST-NAMES for the remote system

After a restart of XMSG the link can be up and the other system still out of reach:

```
X-C: LIST-LINKS     1 152164  Run 19999 ... 0/0/15      <- link is UP, but RXBad is climbing
X-C: LIST-SYSTEMS   19999   State 0 ... Send-receive 0 0 <- the SYSTEM is dead
```

The link being `Run` says only that LAPB is up. The system entry is the relationship between the two XMSGs, and `State 0` means that
there is none. A file transfer then fails: its connect letters are not answered.

Two things keep it so:

- **The other side goes on counting where it was.** A restart of XMSG sets its counters to zero. A node that opens with the old number
  (`Flags1 0x09A8` in the measured case) has every frame thrown away. It has to start again, for this one peer.
- **The entry only wakes when the restarted machine speaks first.** However often the other side began, `State` stayed `0`. A node that
  announced its own restart was refused with `XRDDF` (3), `XDTYP=0x0017`, `XDSCR=0xFFFD`, also right after a full XMSG restart.

This wakes it, without a file transfer:

```
@X-COMM
X-C: LIST-NAMES
XROUT system? 19999          <- the REMOTE number, not blank
```

D100 must ask node 19999 for its name list, so it is the one that begins:

```
[RX] 100->19999 sub=ReachabilityRequest proto=144 f1=0xFFFF
[RX] 100->19999 sub=Data proto=143 ... 040F 0100 0145 0004 01020000   <- the XROUT name query
```

The next push worked at once, 64767 bytes. The entry is woken by the exchange, not by its success: node 19999 did not answer the query
properly.

A file copy from the other system does the same:

```
@COPY-FILE "WOKE:TXT",D19999(SYSTEM)."WAKE:TXT"
```

```
19999   State 4 ... Send-receive 18 18 ... Hops 0/1
```

But that needs a working file access client on D100. In one case it did not work:

```
@COPY-FILE "WOKE:TXT",D19999(SYSTEM)."WAKE:TXT"
""WAKE:TXT""
FILE-ACCESS PROTOCOL ERROR; CONNECTION ABORTED          <- first attempt
FILE-ACCESS INTERNAL ERROR; CALL NOT VALID IN CURRENT STATE   <- every attempt after
```

The server saw no FA frame at all, only SABM, UA and RR. `LIST-SYSTEMS` showed `19999 State 0`, sequence `0 0`, access `*----F`. The
`ABORT FSART` / `RT FSART` of the COSMOS start MODE restarts the file *server*; this is the *client*, and a new run of the MODE file did
not clear it. What does is not known.

## XMSG has no time limit

One instance of XMSG ran for 12.5 hours, with a chat, two PLANC compiles, an RT-LOADER run, the install of a reentrant subsystem and
several file transfers, and still answered `LIST-UTILIZATION` and `LIST-NAMES`. The names registered the evening before were still
there, and names do not survive a restart of XMSG.

When XMSG on this machine stopped, it was with a fatal error, each time the same:

```
ERROR 46 IN DUMMY AT 34360; XMSG FATAL ERROR - INTERNAL ERROR OR INCONSISTENCY
XMSG ERROR CODE:      27; PHYSICAL ADDRESS:  141204
ERROR 53 IN XROUT AT  21661; USER ERROR   SUBERROR: 36
```

In three cases a program that talked to D100 over the link was killed without sending DISC, and XMSG was found dead a few minutes
later. Other stops followed a finished file transfer. Code 27 is octal, `XXHER`, an error from the HDLC interface, raised where XMSG
takes a link down: see [captures/XMSG-CRASH-2026-08-22/](captures/XMSG-CRASH-2026-08-22/README.md). A node that ends should send DISC.

## LIST-UTILIZATION: the normal values, and what runs out first

A freshly started XMSG, nothing else running:

```
Free space in Kernel...:  4273 words.
Task table:  3 in use    Port table:  4    Message table: 1    Name table: 1    System table: 1
everything else: 0
```

`Free space in Kernel` does not show a leak. It stayed at 4273 through the whole start of COSMOS.

**Data transmit blocks run out first; there are ten of them.** After 20 chat users joined at once:

```
                         Limit  Max used  In use
Message table..........:   256        34        4
Receive Frame table....:    20         5        5
Transmit Frame table...:    25        16        0
Data transmit blocks...:    10       10*        0     <- the asterisk means it hit the LIMIT
Control transmit blocks:    15         6        0
```

The asterisk means that the table reached its limit. The error `XMXEMFL`, "message space full", from `XMPFGET` in a server under load
may be the same event; that has not been shown.

## What state the machine is in, in one command

```
@X-COMM
X-C: LIST-NAMES
```

 - only `*XM-FIDO`               XMSG is up, COSMOS has not run
 - `D100.` and the `*XROUT` set  COSMOS has run
 - `*FA-SERVER` with free seats  the file server is up and transfers will work
 - `*FA-SERVER` missing          step 7 has not run, or TAD was missing when it did

A transfer to a machine without `*FA-SERVER` gets no answer to its connect letters, although the LAPB link comes up without a fault.
