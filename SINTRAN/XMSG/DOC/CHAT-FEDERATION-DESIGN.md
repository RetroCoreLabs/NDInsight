# How a CHAT-LOBBY room spans several machines

NDCHAT runs one chat server, `CHATSV`, on every ND-100. People on different machines share a room: a message reaches everyone in
the room, and a third machine joins in through the one in the middle. This page tells how the servers are linked, and which rules of
XMSG made it so. It runs on three machines (D100, D102 and D103, all emulated ND-100s with SINTRAN III). What is marked *measured*
was seen on them; the rest is a design choice.

## The parts

A client only talks to the `CHAT-LOBBY` of its **own** machine. The servers link to each other like telephone trunks.

**Trunks are set up by operator command, not by a config file.** The program `CHAT-MON` tells the server `TRUNK D102` while it runs.
The mode file that starts the machine's other services gives the commands again at boot. `CHAT-MON` is an ordinary program, not
reentrant and not RT; it reaches the server over XMSG, on a command port separate from `CHAT-LOBBY`.

**The server is an RT program with a front end**, the same split as SINTRAN's file server: `FSART` is the RT program and
`FS-ADMINISTRATOR` its front end, which reaches it over XMSG like any other client.

**The trunks follow whatever XMSG can reach**, a mesh or a chain. Some machines are direct neighbours over HDLC or Ethernet; others
are only reachable through a third machine.

## Constraints

**1. Trunks need their own NORMAL named port.**
`CHAT-LOBBY` is a connection port (`XMPOPCN`) with a free-connection counter. XROUT decrements that
counter for every letter it forwards there, so a trunk connecting to it would spend one of the room's
seats - and while the seat leak is unfixed, spend it permanently. Open a second port, `CHAT-TRUNK`,
with `XMPOPNM`: a normal named port has no counter at all. Seats then limit *local users*, which is
what they are for.

**2. There is no service discovery. At all.**
`XMPFLMP` returns information about "its own open ports and its own messages" - the task's own, not
the machine's and not the network's. `LIST-NAMES` is an X-COMM **operator** command, not an API. So a
program cannot ask XMSG who else is out there, and the peer list must be supplied by a human or a
mode file. This is why the operator-command option is not merely a preference; the alternatives all
smuggle the same list in somewhere.

**3. Loop prevention is required from the first trunked message.**
With a mesh or a chain, a message can come back to a server that has already seen it. Every trunked message carries the **origin
system** and a **hop count**, as XMSG's own header does. Without it a three-machine loop reflects for ever.

**A HOP COUNT ALONE IS NOT ENOUGH, and the difference matters.** It stops a message travelling for
ever. It does NOT stop the same message ARRIVING TWICE by two different routes - and in a mesh that
is the common case, not the rare one. Telling one line arriving twice from two different lines needs
a NAME for the line, and that name has to be stamped by the machine it was typed on: a relay cannot
assign it, because a machine with two neighbours would stamp a different number for each copy and a
node further out would see two names for one line. That is what kind 53 carries, and it is why the
origin stamps and every relay passes the number on untouched.

**4. Names must be system-qualified.**
The same user name on D100 and on D102 is two different people. The room's "is this name taken" test and everything shown on screen
need the qualified form. The 16-byte name field does not hold `name@system` for long names.

**5. New message kinds change a fixed wire format.**
The Windows end and the PLANC end share no code: the bytes are the only agreement. Every new kind has to change at both ends at the
same time, and each direction has to be tested. In one fault, `/nick`, the client put the new name in one field and the server read
another, and both sides silently did nothing. The layout is in [protocols/chat-wire.json](protocols/chat-wire.json).

**6. Each trunked pair needs `DEF-REMOTE` and `DEFINE-FRIEND-SYSTEM`, both ways.**
They are given by hand, per machine. A missing friend entry reports as `XRUNN` or `XRNRO`, which reads as "unknown server".

## Trunk life: who is the client, and what happens when a machine is away

**Neither side is the client.** XMSG named ports pass messages; they are not streams. There is nothing to hold open and nothing that
"drops" when a machine goes away. Both servers open `CHAT-TRUNK` with `XMPOPNM`; each one is a server when a letter arrives and a
client when it sends one.

**A trunk is a belief that a peer is reachable**, refreshed all the time:

```
peer table, per server:
    system        D102
    state         Up | Down | Unknown
    last heard    when a letter from it last arrived
    retry at      when to send the next HELLO while it is not Up
```

**Coming up, and coming back.** `TRUNK D102` adds a row and sends `HELLO`. Anything arriving from a
peer marks it Up and stamps last-heard - including its own unsolicited `HELLO`, so whichever machine
boots second brings the trunk up without the first having to notice. A machine that has been off for
a day needs no operator attention when it returns: its own mode file re-issues its `TRUNK` commands,
it says `HELLO`, and both sides mark each other Up.

**Detecting an absent peer, cheaply.** XMSG tells it in two ways, and the first is free:

 - the letter comes straight back undeliverable - `XMTRE`, or XROUT answering `XRUNN` for a system it
   cannot reach. Immediate, no waiting.
 - nothing arrives for longer than the keepalive period.

**Waiting longer between tries.** A machine that is switched off is not asked every few seconds for a week. The wait doubles from 15
to 300 seconds; the limit is on the wait, not on the number of tries. *Measured*: a trunk that aged out comes back on its own.

**Re-sync on EVERY transition to Up, not just the first.** A peer that comes back has almost
certainly restarted, so everything remembered about its users is stale. Treat Up as "start again":
drop its members, ask for its room and user lists afresh. This is the strongest argument for soft
state over explicit leave - a machine that dies never sends a goodbye, and a half-open link can lie
for a long time.

**Going Down must clean up the view.** When a peer is declared Down, its members are removed locally
so nobody is shown chatting from a machine that is not there, and a direct message to one of them
fails honestly instead of vanishing.

**No cost in seats.** `CHAT-TRUNK` is a normal named port with no free-connection counter, so retries and keep-alive letters cost
the peer nothing.

## A server with two ports cannot block on both (phase A)

The server has a lobby port and a command port. ND-60.134.2, section 4.3.2.10: `XFRCV` receives on **one specified port**:

```
T:=XFRCV (BONE XFWTF/ XFWAK); A:=PORTNO; *MON 2XMSG
```

There is **no receive-on-any-port form**. A server that blocks on the lobby port with `XFWTF` never sees a command: it does not
fail and logs nothing. The manual gives `XFWAK` (bit 14, `0x4000`) for this:

> If no message is waiting, then if `XFWTF` is set, the task is suspended until the next message
> arrives, otherwise a zero status is returned and, if `XFWAK` is set, the next transmission to that
> port will lead to a 'wake up' (RT - MON 100) of the receiver task. **This 'wake up' option can be
> enabled on more than one port at a time.**

And, from the same paragraph:

> When the 'wake up' is done, **the message is not received**, and so the receive must be repeated.

The wake-up is a doorbell, not a delivery. A loop that takes being woken for having received something loses every message it is
woken for.

`MON 100B` is `StartRTProgram` (`Developer/MON/calls/100B_StartRTProgram.yaml`), so the "wake up" means that the task is
**RT-started**, as `@RT CHATSER` starts it. The server can therefore end instead of waiting:

```
drain the lobby port   (non-blocking, XFWAK armed)
drain the command port (non-blocking, XFWAK armed)
if both were empty  ->  TERMINATE
```

Two things follow:

 1. **`XFWTF` must not be used.** A task blocked in `XFRCV` is active, and RT-starting an active program does not queue a second run,
    so a wake-up that comes during the block is lost.
 2. **The state has to survive the end of the program.** Module-level PLANC data lives in the program's data segment, and an RT
    program's segment stays loaded between runs: the member table, the port numbers and the magic numbers survive. The stack does
    not: `INISTACK` runs at every start. So `XMPOPCN`, `XMPOPNM` and `XMPFP2M` must be guarded by a flag in module data, or the
    second start tries to open again a name it already holds, and fails.

*Measured*: `LIST-RT-DESCRIPTION CHATSER` on D100 shows `ACTIVE / I/O-WAIT`, segment **2513B**, priority `75B`. The RT program holds
no terminal. SINTRAN clears the name `CHAT-LOBBY` by itself when the task ends.

## What goes over a trunk

| Kind | What it is |
|---|---|
| 12 `Map` | a room message (not an operator one): any member may ask how the machines are linked. The client sends it with empty text, the server answers with readable text. It changes nothing; `TRUNK` and `UNTRUNK` stay in `CHAT-MON` |
| 51 | a message over a direct trunk |
| 52 | the same with origin and hop count, for relaying. A separate kind, not extra fields on 51, so a server that does not know it ignores it and its direct trunks go on working |
| 53 | the same with the line number that the origin machine stamped |

The full layouts are in [protocols/chat-wire.json](protocols/chat-wire.json).

## Relay through a third machine (phase D)

*Measured*, with trunks D100-D102 and D100-D103 and none between D102 and D103, so D100 is in the middle:

| | |
|---|---|
| D102's trunks | `100 up` - no trunk to D103 at all |
| Typed on D103 | `HOP THREE FROM D103` |
| Seen on D102 | `SYSTEM@D103: HOP THREE FROM D103` |
| D100, the middle | `relay 2` |
| D102, an end | `relay 0` |

The speaker shows as **`SYSTEM@D103`, not `@D100`**: that is the carried origin. A receiver that names the speaker after the system
the letter arrived from shows a relayed user on the wrong machine.

An end machine leaves out the peer it heard from, so it has nobody left to send to and its count stays 0. A count above 0 on an end
machine means that the machines are not linked the way somebody thinks.

Before D100 relayed, the same set-up gave: D103 to D100 delivered, D100 to D103 delivered, D100 to D102 delivered, D103 to D102
nothing.

## The same line by two ways (phase E)

The server remembers the last 64 `(origin, line number)` pairs; a repeat is neither shown nor passed on, and `STATUS` counts it as
`dupe`. *Measured*, with the three machines linked in a triangle: after one line typed on D103, `STATUS` on D102 went from
`relay 0 dupe 0` to `relay 1 dupe 1`, and the line was shown once. In a chain `dupe` stays 0, since there is only one way between any
two machines.

Two limits:

 - A line older than the 64-entry window counts as new again. A repeat arrives within a hop or two of the original, so it is well
   inside the window.
 - Lines of kinds 51 and 52 carry no number and always count as new. A number given on arrival would be worse than useless: a second
   relay would give another number to the same line.

## Not decided

 - Whether a trunk carries one room or all rooms.
 - Who owns the seat limit of a room that spans machines. Each machine limits its own local users, so the size of a room is the sum of
   the machines, not 16.
