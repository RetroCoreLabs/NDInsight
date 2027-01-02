# How an XMSG server answers a letter: which port, which calls

Where a server sends its answer to a letter, and which calls it uses, with the manual places. The example is
`*XM-ENNS0`, the server on the ND Ethernet II card. Manual line numbers are those of
`Reference-Manuals/ND-60.164.3 EN COSMOS Programmer Guide.md`.

---

## 1. The answer goes to the magic number that XFMST gives

**It goes there and nowhere else, and it is sent from the server's own port (the port parameter of `XFSND`).** No port
number is compared, stored or known beforehand.

One start of the real card firmware:

```
XFRRE  A=0x0005                 the card's own port = 5
XFMST  A=0xE385 D=0x0271        the sender's magic number, 0064 0271
XFSND  A=0x0064 D=0x0271 X=0x0005
                                to what XFMST gave; from port 5, its own
```

The sender's port 4 is just `0x0271 >> 7`. In another start the sender was `0x006402AF` (port 5) and the card's own port 6.
Port numbers follow the order in which ports are opened
([XMSG-SERVER-NAMES-AND-LETTERS.md](XMSG-SERVER-NAMES-AND-LETTERS.md) section 4).

From the manual:

- `XFMST` "allows a task to extract the **sender's** magic number" (section 3.2.17, line 10438).
- The whole letter mechanism exists precisely so the server learns the caller from `XFMST`:
  "The first task can then use the XFMST function ... to extract the MAGNO of the second task. Hence
  a direct dialogue can begin" (same manual, line 10194), and XROUT forwards with the sender
  information preserved (appendix B section 3.4; summarised in
  [XMSG-SERVER-NAMES-AND-LETTERS.md](XMSG-SERVER-NAMES-AND-LETTERS.md) section 2).
- "XROUT will never give you somebody else's magic number" (section 1.3). The letter is the only
  channel by which you learn the requester, and `XFMST` is the only call that reads it out.
`XFSND` with `MAGNO = -1` (section 3.2.17 note (a), line 10464) means "back to the port from which it was last sent". That
is a property of the buffer, not of the sender of the letter.

---

## 2. The calls

`XFRTN` (section 3.2.12, line 10269) returns the buffer "to **the port from which it was last sent**" and writes `DATAX0` over
its first two bytes. It is not how a letter is answered: the real card never uses it, and with an emulated card it
stopped XMSG with error 23B
([XMSG-XSLET-ACCEPT-VS-XRNRO-2026-07-28.md](XMSG-XSLET-ACCEPT-VS-XRNRO-2026-07-28.md) section 2).

The sequence, the same for the letter at START-NETWORK-SERVER (0x18 = 24 bytes, ending `0A02 0001`) and the one at
DEFINE-NETWORK-CONNECTION (0x24 = 36 bytes, ending `0A02 0002`):

```
XFRRE (own port, D = 4 bytes to read, X = user buffer)   receive the letter
XFMST (A = handle from XFRRE's D)                         -> sender's magic number, NBYTES, type
XFWRI  ...                                                write the answer
XFSND  A/D = the magic number from XFMST, X = own port    send it
XFRRE  (as before)                                        wait for the next
```

The answer uses the received buffer again: `XFMST` makes it the task's current message, `XFWRI` writes over it, and `XFSND`
gives it away. The card does XFMST to XFSND in `XFSMC` (function 0x24 = 36).

`XFRRE` reads only 4 bytes here. By section 3.2.15 (line 10390) the position in the message is then 4 and the message is not
counted as read in full, so an `XFWRI` without a displacement would add at byte 4. The first `XFWRI` must give displacement
0; -1 (0xFFFF) means "add at the end". [Inferred from the manual.]

## 3. What the answer contains: two forms have been reported

- `01 02 0000  02 02 000A` (two integer parameters, 0 and 10): the answer `*TADADM` gives, seen 35 times
  ([XMSG-XSLET-ACCEPT-VS-XRNRO-2026-07-28.md](XMSG-XSLET-ACCEPT-VS-XRNRO-2026-07-28.md) section 3). An early decode of the
  card's `XFSMC` gave this form for `*XM-ENNS0` too.
- The full recording shows what the sender reads back from `*XM-ENNS0`: `0100` with the letter's own parameters for the
  first letter, and `0400 ... parameter 17 = own system number` for the second. With the short form
  DEFINE-NETWORK-CONNECTION ended in "Unknown name"
  ([ETHII-HLE-CONTROLLER-SCENARIOS-2026-08-11.md](COSMOS-RE/ETHII-HLE-CONTROLLER-SCENARIOS-2026-08-11.md) section 4).

The manual describes only what goes into XSLET, not the answer.

## 4. XROUT's own messages on a server's port

A server's port also gets XROUT's answers: each registration is a buffer written with `XFWRI` and sent with `XFSND` and
option `XFROU` from the port being named, and the answer is the same buffer with the service byte replaced by a status
([XMSG-XROUT-BUFFER-FORM-CAPTURED-2026-07-26.md](XMSG-XROUT-BUFFER-FORM-CAPTURED-2026-07-26.md) sections 1 and 3).

A name goes away by `XSCNM`, when the port is closed, and "Name clearing is also done automatically by XROUT when it notices
that a port has been closed" (appendix B section 3.9, line 11000). The manual does not say how XROUT notices.

To look at the messages on a port without receiving them:

- `XFLMP` (section 3.2.16, line 10410): "get information about its **own** open ports and its **own** messages", one at a
  time, with identifier and size.
- `XFMST` with the message's handle: sender's magic number, length and **type**. `XMTRE` = "returned message (sent as secure,
  but could not be delivered)", with the reason as a negative error code in X (section 3.2.13, line 10339). `XMROU` = last
  sent by XROUT. Note that `XFMST` with a handle other than -1 makes that message the task's **current** one.
