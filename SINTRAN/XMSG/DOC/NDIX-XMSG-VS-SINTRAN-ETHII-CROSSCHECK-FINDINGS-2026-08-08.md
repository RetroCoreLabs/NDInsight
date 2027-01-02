# NDIX's use of XMSG beside that of ND's Ethernet II card

NDIX, a Unix for the ND-500 (Release C, 1988), and ND's Ethernet II card both use the XMSG of the ND-100 from outside. This page puts
the two side by side. Sources: `if_et.c`, `if_access.h` and `xmsg.h` in the NDIX-C kernel source (`kernel/MASTER/if/`, not in this
repository); `Installation/Communication/Ethernet/RE/PIOCOS/LOC-XMSG-CLIENT.md`; `MP-P2-PIOC-DRIV.NPL`;
`SINTRAN/XMSG/nd-files/XMSG-VALUES-M.SYMB`. Tags: [V] verified, [I] inferred, [U] unknown.

## 1. The same kind of client [V]

Both are **remote clients of the XMSG in the SINTRAN kernel**. Neither can issue `MON 200` itself, so both hand the kernel a function and
the four ND-100 registers, and get the registers written back:

| | NDIX (ND-500, 1988) | Ethernet II card (68K LOC-XMSG) |
|---|---|---|
| Transport | fecall generic dev 7, two rings @0x30000000/0x800 | MBOXH activation queue @ card DRAM 0x4C2 |
| Request unit | `xmsg_cmd {seq, subdev, func, T/A/D/X, magno}` (20 B) | 6-word param block: func(T), A, D, X, uaddr |
| Func encoding | low byte = function, options OR-ed high (`XFMASK 0xff`) | same (`0x800D` = XFRCV+wake, `0x040C` = XFSND+route) |
| Doorbell in | KICK, only on empty→non-empty | SCIP INT12 (0xEF0080/0xEF0180) |
| Doorbell out | interrupt per response | `PWCR.BNDC` → MFP GPIP-I6 → 0x250E |
| Reply | response packet echoing seq/subdev/func | registers written back IN PLACE, `NXFNC` bit1 |
| Outstanding | 1 receive + 1 non-receive per subdevice | one element in flight (classic bring-up) |
| Recovery on loss | NONE — hangs forever | NONE — same |

The function numbers agree where both sides define them (octal in NDIX, decimal in the symbol file): XFGET 2, XFREL 3, XFRHD 4, XFWHD 5,
XFREA 6, XFWRI 7, XFMST 9, XFOPN 10, XFSND 12, XFRCV 13, XFRTN 31, XFRRH 32, XFRRE 41. The card's own `XMPF*` routines cover nearly the
same list. [V]

## 2. Functions 45 and 48 differ [V for both sides; why is open]

| Code | NDIX `xmsg.h` (1988) | `XMSG-VALUES-M.SYMB` |
|---|---|---|
| 45 (055) | `XETHER` "special Ethernet call" — every packet NDIX transmits | `XFSFM` "send message via specified link/netserver (privileged, COSROUT only)" |
| 48 (060) | `XFRREN` "receive and read, don't wait" — NDIX's standing receive | `X5FUN` **END MARKER** — the M-era function table ends at 47 |

45 is probably the same function under two names [I]: "send via a specified netserver" is what XETHER does (A = buffer word address, X =
length, D = own port, plus the interface's magic number). The kernel's code for T=45 was not read.

48: **an XMSG kernel of version L or M has no function 48** (the L files have the same end marker). NDIX re-arms its receive with
`XFRREN|XFWAK|XFRMR` (48) after every packet. Such a kernel would answer `XEILF` (invalid function), and since NDIX has no recovery, its
receive would then be dead. So NDIX needs a kernel whose function table has 48. Which version that is, is not known.

NDIX also shows an option bit, `XFRMR 0x1000` on XFRRE/XFRREN = "release after read". On XFSND the same bit is XFBNC (bounce): the meaning
depends on the function. [V]

## 3. The magic number [V]

`if_et.c` etinit calls `XFMST(A=-1)` (current message) after the attach, stores `es_magno = A<<16 | D`, and later reaches the interface
directly with `XFSND(A = magno>>16, D = magno & 0xffff)`. So A is the system and D the port word, as in
`MAGNO = system<<16 | port<<7 | random`.

## 4. The server NDIX talks to is not in the two firmware images

NDIX sends its attach letter (XSLET to `*ENUM<unit>`) to "a separate process running in the Ethernet Controller" (the 1985 manual). The
string `ENUM` is not in either of the 512 KB images `encos-ser-all-banks-68k.bin` and `tcp-ser-all-banks-b05-68k.bin`. [V]

The TCP/IP firmware has a media-access server, but for its own use:

- `MACMDPORTH` @0x6D2E (vendor name from the embedded symbol table) is the MEDIA-ACCESS command
  port handler. Its client is **AIP — the card's OWN on-card IP stack**, not a remote XMSG peer.
- Its dispatch table `tbl_maCommandDispatch` @0x24A86 (maxindex 0x1A = 26) uses a **6-bit opcode**
  `(RB[0] >> 2) & 0x3F`. Only EVEN opcodes are populated (0,2,4,6,8,10,12,14,22,24,26); every odd
  index and every unassigned even index goes to the default error handler 0x727C. **This is the
  live confirmation of the RB rule the NDIX side stated: request types are even, response =
  request+1, reply written in place.**

- Its opcodes run from 0 to 26, so NDIX's EXMTY message types 128..132 (data, attach, status, detach, defineMulti, from `if_access.h`)
  cannot come here.

The TCP/IP firmware connects AIP to the media access on the card and does not offer that service over XMSG. The `*ENUM<unit>` server
belongs to another product, Ethernet Basic Software (210582A) [I]; its firmware is not in this repository.

### 4b. Opcode 12 adds a multicast address [V]

Read at 0x7096-0x715E, with the routines 0x5522 (search) and 0x5486 (allocate). The argument is a 6-byte Ethernet address at RB+0x08:

1. `arg[0] & 1` must be 1: the Ethernet **I/G (group) bit**. Another address is refused with status -18.

2. Search the active list at 0x24A08 (worker 0x5522, a 6-byte compare down a linked list). Already
   present → −18.
3. Allocate a node from the free pool 0x24A04 and append it to 0x24A08 (worker 0x5486, `#REMV` from
   free list + `#APPD` to active list). Pool empty → −20.
4. Require an active user — `ACTIVEMAUS` (0x2493E) or `ACTIVEDIXU` (0x24942) nonzero — else −16.
5. Copy the 6 MAC bytes into node+4.

6. If `LNMAIOACTI` (0x24860) is set, STOPMA (0x5C6E) + STARTMA (0x5C46) give the LANCE its new multicast filter.
7. Reply OK; response type request+1 = **13** (`andi #0x3FF / ori #0x3400` at 0x7152).

This is NDIX's "defineMulti". **Opcode 14 at 0x7162 removes a multicast address** (same 6-byte key, search with 0x5522, then delete). The
firmware has the text "set DIX mode", and by its place in the list of texts one would give that name to opcode 12. DIX or 802.3 is chosen
by the mode word at 0x1888A, not by a media-access command.

## 5. Nothing times out [V for NDIX and the card]

NDIX keeps one outstanding `XFRREN` and re-arms it in the completion interrupt. If the command ring is full it tries again after 40 ms.
Buffers go back with the XFRMR bit. There is no watchdog: one lost completion stops the receive for ever. The card works in the same way.

> **Completions and doorbells are assumed exactly-once. Consumers drain to empty. Producers are
> re-armed by the consumer's own completion path. NOTHING times out.**

An emulator of the card or the bus must therefore never lose an interrupt (SCIP), a mailbox completion or a kick, in any order of
events. SINTRAN's driver re-arms the card in the same way, with the post-buffer command (opcode 0x12).

## 6. An answer belongs to its function, not to its turn [V]

NDIX (`xg.c`, `etintr`) gives a completion to its waiter by the **`func` field of the response**, with two slots per subdevice: one for the
receive (XFRRE/XFRREN) and one for the rest (XETHER, XFMST, ...). A response whose function does not match leaves the flags wrong and the
subdevice hangs for ever. A program that answers such a client has to keep receives and other calls apart; the order of arrival is not
enough.
