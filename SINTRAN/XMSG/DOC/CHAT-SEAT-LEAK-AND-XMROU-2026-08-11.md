# Free connections and the message type XMROU: what a server on XMSG must do

A server that limits how many clients it takes does not do the counting itself. XROUT does, and it counts before the server has seen the
message. This page tells what follows from that, for any server on XMSG. The examples are from a chat server written in
PLANC.

## XROUT takes the seat

XROUT holds a count of free connections for a port. It forwards a letter only while the count is above zero, and lowers it by one for each
letter it forwards. COSMOS's file server uses this for its 30 connections.

**So the seat is taken when the letter is forwarded, whatever the letter says.** A server that gives the seat back only when it refuses a
client loses one for good on every other letter it does not keep:

- a letter with something else in it, from somebody who never joined;
- a letter that cannot be read at all.

Nothing goes wrong at the time and no error is reported. The server holds one client less, for as long as it runs. Later XROUT turns clients
away from a server that has room.

**The seat belongs to the arrival of the letter, not to what is in it.** The place to settle it is the loop that receives: if the message
came by way of XROUT, and the sender did not become a new client through it, the seat goes back. In PLANC that is
`xmpinfc(0, myPort, 1, 0)`, which adds one free connection. A client that sends a second letter takes a second seat, and keeps only one.

## XMROU: how a server knows

`XFRCV` gives the type of the message in the T register. A letter that XROUT forwarded has type **`XMROU` = 2**, "Routed message (Via
XROUT)". An ordinary message has `XMTNO`, a high-priority one `XMTHI`.

The type is not a field on the link, so no capture shows it. ND's own servers do: both sample servers in the COSMOS Programmer Guide
(ND-60.164.3) wait for the forwarded letter and refuse everything else:

```
PLANC     IF MSGTYPE >< XMROU THEN
              OUTPUT(1, 'A', 'WRONG MESSAGE TYPE ')

FORTRAN   IF (MSGTYPE .NE. XMROU) THEN
              WRITE(1,*)'WRONG MESSAGE TYPE'
```

Each then reads the **client's** magic number from the message, with `XMFMFST` / `XMPFMST`, and answers the client directly. So the sender of
a forwarded letter is the client and not XROUT; the type alone tells that XROUT was in between. This is what the option `XFFWD` (forward
without changing the sender) does.

`XMROU` has that name in a PLANC program too, from the files `XMP:IMPT` and `XMP:DEFS`.

Three kinds of message together - ordinary, routed and returned - give the worked example of the manual X-MESSAGE 210373L, section 6.3:
A=7, D=2, X=1.

**XFHIP and XFRRO are the same bit.** A kernel that sets the type from the options has to look at `XFFWD` first, or a forwarded letter with
remote route looks like one of high priority.

## Three more traps, seen in the PLANC programs

PLANC does not check the bounds of an array.

1. **A typed line longer than its array.** `typed(0:79)` without a test on the length writes the 81st character into the variables behind
   it.
2. **Sending before the answer has come.** The welcome message gives the client the server's address. A line sent before that goes to
   whatever is in the variable.
3. **A length from the other machine.** The length of a name is one byte, so it can say 255. Copied into `memberName(1:8, 1:16)` without a
   test, it writes over the other names and past the array. The server has to test that the name fits, and that the fields lie inside the
   message that came. A refusal should not repeat the name, as the name is the part that cannot be trusted.
