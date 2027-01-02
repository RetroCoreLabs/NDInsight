# Copying files to and from a SINTRAN machine from a node in software: what was measured

A node in software (19999) read and wrote files on D100 (SINTRAN, on the RetroCore emulator) over the COSMOS Ethernet, as a client of its file
server. The steps of a transfer are in [FA-READ-WRITE-WIRE-PROTOCOL-2026-08-04.md](FA-READ-WRITE-WIRE-PROTOCOL-2026-08-04.md).

## The result

A text file of 20400 bytes was written to D100, stored by SINTRAN and read back. The SHA-256 of both copies is the same:

```
original bigpush.txt      D523BDDC33C913F5E7C1CCDAA92B78DC2A329987BEA61EC4058B34758D5AEBDA
pulled  pulled-verify.txt D523BDDC33C913F5E7C1CCDAA92B78DC2A329987BEA61EC4058B34758D5AEBDA
```

The data went in ten blocks, each as four datagrams sent without waiting; D100 accepted them all.

## The sequence number decides

Before that, the same transfer was refused. Everything was accepted up to the data, and then D100 answered with network errors:

```
node 100 rejected our frame at Flags1 0x0017 with XENSE  FFDE
node 100 rejected our frame at Flags1 0x0018 with XENSE  FFDE
```

`XENSE` (-34, `0xFFDE`) means here that the sender's number (Flags 1) was ahead of what D100 expected. The number in the error frame is that of
the refused datagram, not D100's own count.

What cured it was a reachability request (Flags 1 `0xFFFF`) **together with** setting the sender's own count to `0x0000`. So D100, over
Ethernet, begins its expectation again when it gets a reachability request. D103, over HDLC, did not in an earlier try. Why the two differ
is not known.

Two more things about the number:

- **A refused datagram must not use up a number.** A node that counts on after each `XENSE` gets further ahead every time.
- **One count for everything that goes to a machine.** The node was a client of D100 and a server for D100 at the same time; both have to take
  their numbers from the same counter. In a later run with both active the node was refused again, at `0x003F`. The cause was not found.

Restarting XMSG on D100 also brings the two back in step: D100 then sends a reachability request itself.

## Three things to know at the terminal

- `LIST-FILES D19999(SYSTEM)."",""` creates a file: the last `""` is the output file, and quotes mean "create". The next time the command
  answers `FILE ALREADY EXISTS`, without sending anything. Without the quotes, or answering the prompts, it is right.
- `FILE-ACCESS INTERNAL ERROR; CALL NOT VALID IN CURRENT STATE` can belong to one terminal. A listing from another terminal of the same machine
  worked.
- In a request on the wire the file name stands alone, without system and user.

## Not known

How a SINTRAN machine opens a conversation with a system that has not spoken to it since it started. Starting the Ethernet link alone made
D100 begin to talk in one case; in another it answered with a disconnect (frame kind `0x6F`) and stayed silent.
