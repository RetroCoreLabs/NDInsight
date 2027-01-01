# SINTRAN remote logins: the details behind 7PASS, the telnet mailbox and its buffer sizes

A login from another machine comes in two ways: `CONNECT-TO` over XMSG uses a TAD, handed out by TADADM
([TADADM-CARVE.md](TADADM-CARVE.md)); telnet over TCP/IP uses an MTAD terminal, fed through a mailbox in shared memory
([../Network/COSMOS-XMSG-VS-TCPIP-ON-ETHERNET.md](../Network/COSMOS-XMSG-VS-TCPIP-ON-ETHERNET.md) item 10). This page holds
the small facts about both that took a closer look, and what is still not known. "Measured" means seen on a running SINTRAN
on the RetroCore emulator.

## U1 - The 7PASS value is SYSTEM's password word

A full connect request (7CORQ) must carry a 7PASS value equal to word 0 of SINTRAN's SINADD array. That word is filled by
START-TADADM: it reads the user entry of user SYSTEM (MON 44B) and stores word 9 of it, the password word. With no
password on SYSTEM the value is 0. The code, the addresses and the measurement are in
[TADADM-CARVE.md](TADADM-CARVE.md) section 4a.

- START-TADADM is for user SYSTEM only. Another user gets `PROTECTED COMMAND`.
- SINADD word 0 read 0000 on two SINTRAN K systems whose SYSTEM user has no password.
- In the M build of TADADM the linking routine is at 112733B, not 112742B as in K, so the K addresses of the variables do not
  apply there.
- `BADM=110001` in `0.SIN-GEN.NPL` is only a generation symbol; no NPL code in this repository jumps to it. 5BADM appears in
  CLEALLSEGS / XRELES only.

## U2 - Refusal code 5

Code 5 is given when the TAD asked for is in use and the check at 0x99BB refuses ([TADADM-CARVE.md](TADADM-CARVE.md), section 5a2).
Not known: the names, in version K, of the fields that check reads (-10B of the partner datafield, then 5 or 50B of
the TAD's own).

## U3 - Mailbox word 4 (MBFLG)

Bit 2 of MBFLG is 5REMC, remote connection (from the symbol tables). The card always writes 5 in this word.

## U4 - Mailbox words 15 to 55

Word numbers are octal. SINTRAN clears words 15, 25, 35, 45 and 55 at connect and in MTMBINI
(`MP-P2-TERM-DRIV.NPL` lines 2081, 2099; MTRSMB, line 2096, clears 0, 1 and 15..55) and never reads them. MTSTART (lines 2151-2202)
writes only MBREQ and MBRES. Word 15 is named MBSID; what it means is not known. On two live telnet sessions 15, 25 and 35 were 0;
45 and 55 are inside the input buffer.

The rest, read in the card's program (`TCP-SER-B0-D02.BIN`, 68000 code) and measured on two sessions:

| Word | Content | Who writes it |
|---|---|---|
| 2 | 1 = request: connect | card, 0x1c87c |
| 4 | MBFLG = 5 | card; constant set at 0x1b938 |
| 23 | MBPID, card process id (5) | card, 0x1c4ce, from word 0x7bbf4 |
| 24-25 | MBEVE, card event (2 and 0): 2 to the power of the long at 0x7bc0c (17 for the measured 00020000 hex), so a one-bit event mask | card, 0x1c4ce, through the integer-power routine 0x2ba7e |
| 27 | 1, a constant set at 0x1b8ca, only after routine 0x1de08 returned 0 | card; meaning not known |
| 30-31 | client IP address | card |
| 32-33 | client TCP port as a 32-bit value; word 32 is the high half, always 0, because the port is a 16-bit word zero-extended with `andi #0xffff` | card |

The names MBPID and MBEVE are in the L07 FILSYS symbol table. SINTRAN's MTKPIOC (`MP-P2-TERM-DRIV.NPL` line 3257) reads them to kick the card back.

The card's connect routine 0x1c87c..0x1c8be takes a pointer to a record in (0x14,A6) and copies it into the mailbox (A1): the
record's long at +4 to word 4 (low half), its word at +8 to word 27 (byte 0x2e), its long at +0xa to words 30-31 and its long
at +0xe to words 32-33. Then it calls 0x1c4ce, the kick. Its only caller is 0x1b938, which builds the record at (0x26,A6): +0 = mailbox pointer from
the table at 0x7ba2e, +4 = long constant 5, +8 = word constant 1, +0xa = long at (A1+0x16)+4, +0xe = word at (A1+0x16)+2. That block
looks like a socket address (port at +2, address at +4); that name is a guess.

Not known: what word 27 means. SINTRAN does not read it. No plain `move.w`, `tst.w` or `cmp.w` on (0x2e,An) was found in the
card's telnet code 0x1a000..0x1d000, but other ways of addressing it were not searched, so this does not prove that it is never read.

## U5 - The telnet buffer sizes

Each mailbox has a 64-byte input buffer at word 40B and a 384-byte output buffer at word 100B; mailboxes are 400 octal words apart
in one page. SINTRAN takes the numbers from four resident variables. MTMBINI loads each one and stores it in MBIBU/MBINM/MBOBU/MBOUM; the
byte movers compare a BYTE index against MTIMAX/MTOMAX and wrap to 0, so the maxima count bytes (`s3vs-4.symb` lines
46870-46882, 47505-47532).

| Variable | Value (octal), measured on SINTRAN M | Meaning |
|---|---|---|
| MTIBSTA | 40 | input buffer start, word |
| MTIMAX | 100 | input buffer size, bytes (64) |
| MTOBSTA | 100 | output buffer start, word |
| MTOMAX | 600 | output buffer size, bytes (384) |

Addresses of the four: K03 106023-106026, L07 4732-4735, M06 4733-4736 (0x9DB-0x9DE).

Nothing writes these at run time: no NPL source stores to them, and they already held the values right after a restart, before SINTRAN printed
anything. They are stored in the saved SINTRAN image. On the M pack the bytes `00 20 00 40 00 40 01 80` are in two places, both inside
`(SYSTEM)SEGFIL0:DATA`: byte 0x203B6 (page 64, the copy that is loaded) and byte 0x20FBB6 (page 1055) of the disc. So each machine has what its own
SEGFIL0 holds, set when the system was generated.

Not known: whether every M system has the same numbers. In the saved K image the four words (106023-106026) are 0.
