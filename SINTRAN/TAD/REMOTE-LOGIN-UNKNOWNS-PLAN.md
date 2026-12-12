# Plan: the open questions about SINTRAN remote logins

**Next:** (U1 DONE 2026-12-09: 7PASS = SYSTEM's password hash, measured); U4 - who reads word 27 (=1, constant from card 0x1b8ca); U5 DONE 2026-12-09 (stored in SEGFIL0, measured). (U3 solved 2026-12-07: MBFLG bit 2 = 5REMC remote connection, from the symbol tables.)

Outstanding work only; delete an item when it is answered and written into RetroIO, the docs and the
skill file (`xmsg-decode/remote-login-paths.md`). What is already known: [TADADM-CARVE.md](TADADM-CARVE.md)
and [../Network/COSMOS-XMSG-VS-TCPIP-ON-ETHERNET.md](../Network/COSMOS-XMSG-VS-TCPIP-ON-ETHERNET.md) item 10.

## U1 - What SINADD word 0 is (the 7PASS value; 0 on D102)

**SOLVED in Ghidra 2026-12-09 (K images, read in the code):** the caller of TADADM's link entry 110001 is
commoncode routine 015770 (0x1BF8, "CallTadadmLink"), reached from S3COM 115141 (0x9A61), the routine
behind the TADADM / START-TADADM / STOP-TADADM commands (their error texts: "TADADM IS NOT INCLUDED IN
THIS SYSTEM", "NO MORE XT-BLOCKS (TASK BLOCKS) AVAILABLE", "TADADM ALREADY IN USE", "TADADM NOT
LOADED"). It reserves resource 0x093C (MON 122B), and when its X argument is 1 it does MON 44B RUSER
(GetUserEntry) into a buffer at 0xB24A and stores **word 9 of the user entry - the PASSWORD hash (bytes
18-19, user-entry.md)** in 0x1BEB = SINADD word 0. Then it enters segment 36B (S3TAD, TADADM at
110000) and calls 110001 with T = 0x1BEB. So **7PASS = the password hash of a user; 0 = no password**
(D102 and D100 hold 0). The earlier "no hit is a call" was WRONG: the call is JPL I through a pointer
word (0x1C1A in commoncode, 0x827E-in-Ghidra in S3COM), which a direct-reference scan cannot see.
READ 2026-12-09: the routine has three entries just after the last error text - 0x9A5C SAA 1,
0x9A5E SAA 2, 0x9A60 SAA 3, all going to 0x9A61. S3COM's command table (4 words per entry: name
pointer, 0, routine, flags) at 0x4D94.. gives TADADM -> 0x9A60 (A = 3, flags 0), START-TADADM ->
0x9A5C (A = 1, flags 2), STOP-TADADM -> 0x9A5E (A = 2, flags 2), SET-REMOTE-MODE -> 0x9A83. The
layout is read from the neighbours (DEFAULT-SUBSYSTEM-ENABLE/-DISABLE -> 0x759D/0x759F, an adjacent
pair like these); flags 2 = "SYSTEM only" is a GUESS that fits the manual's rule for START-TADADM.
VALIDATED 2026-12-09: the next entry, SET-REMOTE-MODE -> 0x9A83, is SAA 1 then MON 316B
SetRemoteAccess (1 = remote access ON, per the MON 316B contract); with the other layout that
routine would belong to SET-LOCAL-MODE, which contradicts it. So the layout holds and
**START-TADADM** is the command that reads the user entry and fills 7PASS.
Still OPEN: WHICH user (the name at 0xB305 is empty in the saved image).
MEASURED 2026-12-09 (private D100 copy, SYSTEM logged in on terminal 5): a DAP breakpoint at 0x1C02 (the MON 44B RUSER call) hit
on START-TADADM with A = 0xB24A (the buffer), X = 0xB305, L = 0x9A6F, T = 1. D-space 0xB305 then held `SYSTEM'`
(the name ends in an apostrophe). So the routine looks up user SYSTEM, and 7PASS = SYSTEM's password hash.
Still OPEN: is that name always SYSTEM, or is it the name of the user who typed the command? Only SYSTEM can run
START-TADADM, so this test cannot tell the two apart.
MEASURED 2026-12-09 (fresh private copy, breakpoint at 0x1C02 again): logged in as RONNY (no password),
START-TADADM answered `PROTECTED COMMAND` and the breakpoint was NOT hit. So the command is SYSTEM-only, which
also VALIDATES the earlier guess that flag 2 in S3COM's command table means "SYSTEM only". Since only SYSTEM can
reach the lookup, **7PASS is always SYSTEM's password hash. U1 is DONE.** (Who writes the name at 0xB305 is not
read, and it does not change this answer.)
MEASURED 2026-12-09 on a private D100 copy (SINTRAN K), after SYSTEM typed START-TADADM (no reply,
back to @), DAP read with PIL 3's instruction page table (checked: 0x1C16.. reads B24A B305 0B8B 1BEB
9001, as in the carve): 0x1BE9 (saved L) = 0x9A6F = the return address after S3COM's JPL at 0x9A6E -
so START-TADADM DID run this routine; 0x1BEB (SINADD word 0) = 0x0000, the rest of the list as in the
carve. The RUSER buffer 0xB24A reads FFFF and 0xB305 does not hold a name in that address space, so
MON 44B's buffer and name live in another page table (the caller's); which user is still OPEN.
SYSTEM on this pack has no password, which fits 0 but does not prove it is SYSTEM's entry.

What we know: TADADM's link entry (0x9001 -> 0x95E2) gets a pointer to SINTRAN's SINADD array in T and
copies word 0 to 0x910C. The name SINADD is in neither NPL source set; the only hit in the SINTRAN image
is TADADM's own error text.

Steps:
1. Done 2026-12-07: the whole array is read and looked up - table in TADADM-CARVE.md. It is a list of
   SINTRAN entry points (OFRND, LOGPH, SLV1x, four unnamed); word 0 = 0 has no name.
2. READ 2026-12-08 in s3vs-4.symb line 1126: TADADM runs as the RT program TADAD ("TAD ADMINISTRATOR
   RT-DESCRIPTION"), start address 110000 on segment 5BADM, priority 40. `BADM=110001` in 0.SIN-GEN is
   only a generation symbol; no NPL code jumps to it, and 5BADM appears only in CLEALLSEGS / XRELES
   (marking the segment OK / not OK). So nothing in the source we have hands TADADM a SINADD pointer;
   who sets T before TADADM's link entry is still OPEN (perhaps code in the missing XMSG part).
   READ in Ghidra: 110000 = JMP I -> 0x9782 (RT start, opens with XMSG calls); 110001 = JMP I ->
   0x95E2 (the link entry that copies SINADD). So 110001 is a second entry for a CALLER, separate from
   the RT start. Next: search the carved K image (SEGFIL0) for a JPL/JMP to 110001 on segment 5BADM.
   Searched 2026-12-08: the word 110001 occurs in the K carve only at commoncode 016032 and S3COM
   (base 30000) offsets 56032 / 65174, and S3OPCSV the same two; the neighbours look like instruction
   sequences, so these are most likely the instruction 110001, not an address - NOT proof either way
   until disassembled. Caller still OPEN. Note: as an instruction 110001 is FMU *+1 (opcode 110000 =
   FMU, displacement 1), so a word of that value is not by itself a call to TADADM; a caller would
   need a JPL I through a word holding 110001, with segment 5BADM mapped.
   Raw neighbours (octal words, hit marked *): commoncode 016026.. = 000327 125324 131112 131405 005613
   015753 *110001 011133 050133; S3COM offset 56026.. = 173777 044011 171036 135005 135005 124006
   *110001 132066 016036 000002; S3COM offset 65170.. = 124004 044012 124002 044011 135743 125742
   *110001 004474. In the second, 124006 (JMP *+6) jumps over the hit, so it sits in a block of data
   words - a candidate address table. Next: open S3COM in Ghidra at base 30000 and read who uses it.
   Searched 2026-12-08: no word in S3COM equals 106026..106034 or 115174 (the hit addresses at base
   30000), so nothing points at these blocks by absolute address. A relative reference is still
   possible - NOT proof either way.
   Decoded by hand 2026-12-08 (ND-100 opcodes: STA = 054000, LDA = 044000, mode bits 0 = P-relative):
   at 106015 054015 = STA *+15 -> 106032, and at 106023 054007 = STA *+7 -> 106032. So 106032 is a
   VARIABLE that this code writes; 110001 is only the value the carve caught there. This S3COM hit is
   NOT a pointer to TADADM. Left: the hit at S3COM 115174 and commoncode 016032 (decode the same way).
   S3COM 115174, decoded 2026-12-08: the only P-relative memory reference to it from 115074..115213 is
   115144 044030 = LDA *+30, which loads the word into A as a constant. What the code does with A next
   is NOT read yet (it could be an address handed on, or just a number). Indirect JMP/JPL references
   were not part of that scan.
   Followed 2026-12-08: the next word, 115145 = 131020, is JAZ *+20 (jump to 115165 if A is zero;
   ND-100 conditional jump group 130000, JAZ = 131000). So the word at 115174 is TESTED for zero - it
   is used as a value or flag, not jumped through. Words: 115140.. = 170403 146141 135741 004600
   *044030 131020 146106 153200 142006 124016.
   Commoncode 016032, scanned 2026-12-08 (resident/SINTRAN-DATA_commoncode.bin, base 0): no P-relative
   load, store, JMP or JPL from 015632..016231 names it, and it sits inside a run of instruction
   words (016030.. = 005613 015753 *110001 011133 050133 124003), so it is most likely the instruction
   FMU *+1 itself - NOT proven. Result of all three hits: none is shown to be a call into TADADM.
   Who calls entry 110001 stays OPEN; next idea: look in the missing XMSG part, or set a DAP
   instruction breakpoint at 110001 on segment 5BADM during a CONNECT-TO (needs Ronny's OK - DAP
   pauses the machine).
   Old text: Find who calls TADADM's entry 110001 (`BADM=110001` in `0.SIN-GEN.NPL`): search the SINTRAN source and
   the carved image (`SEGFIL0.DATA`) for a jump to 110001. The caller builds T, so it shows SINADD.
3. Read the same word on the other machines. Tried 2026-12-07 on the TCP/IP machine (SINTRAN M): its
   TADADM is a DIFFERENT build - entry 110001 jumps to 112733, not 112742 as on K, and the words near
   K's pointer table (113106..113122) do not have K's layout. 110414 there holds 1, but it is NOT proven
   to be the same variable. Needs M's own TADADM read (its copy routine at 112733) before comparing.
   D100 (SINTRAN K, same TADADM build: entry -> 112742): 110414 = 0, as on D102. So both K machines
   need 7PASS = 0; the M machine's value waits for reading its build.

Needs: a free terminal on D102 and D100; no debugger. Step 2 may need Ghidra (ask before taking it).

## U2 - Refusal code 5: what the fields 0x99bb tests are

The code path is READ (TADADM-CARVE.md): code 5 = 0x99bb refused, on fields -10B and 5 or 50B of the
datafield that field 1 of the TAD datafield points to. RE-READ 2026-12-09 (TADADM-CARVE.md): partner
via word 12B, partner's -10B, then OWN field 5 or 50B, pass if low byte >= 3. Left: name those fields
for version K. Steps:
1. Read 0x99bb's fields live on D102 for a free TAD and an in-use TAD (`@LOOK-AT RESIDENT`), so the values
   show what they are. Leave terminal 8 on D102 alone (retrocore-term's test).
2. Or provoke it: a full 7CORQ for a TAD in use, on lane 2 (ask sintranx / nd-lang).

## U4 - Mailbox words 15, 25, 35, 45, 55 (MBSID and the next four)

What we know: SINTRAN only clears them, at connect and in MTMBINI (MP-P2-TERM-DRIV.NPL lines 2081,
2099); it never reads them. So they belong to the card.

Steps:
1. Done 2026-12-07: read on two live sessions (table in the network doc). 15, 25, 35 = 0; 45 and 55 are
   inside the input buffer. SOLVED: 30-31 = client IP address, 33 = client TCP port (measured).
   Still open: 23, 24, 27 (always 5, 2, 1) and 32 (always 0).
   READ in the card (0x1c87c): it writes request=1, MBFLG=5, word 27=1, address 30-31, port 32-33.
   Left: who writes words 23 and 24 (5 and 2). Not the card's connect code, not its memory set-up
   (0x1c6e2), not SINTRAN's MTMBINI. Not SINTRAN's MTSTART either (read 2026-12-07,
   MP-P2-TERM-DRIV.NPL lines 2151-2202: it writes only MBREQ and MBRES, one double store at EREQ).
   MTRSMB (line 2096) only clears 0, 1 and 15..55.
   NAMED 2026-12-07: word 23 = MBPID (card process id, 5), words 24-25 = MBEVE (card event, 2 and 0),
   in the L07 FILSYS symbol table. SINTRAN's MTKPIOC (line 3257) reads them to kick the card back.
   READ in the card: routine 0x1c4ce (puts a mailbox on the kick ring) stores word 0x7bbf4 into
   MBPID and the result of routine 0x2ba7e(2, long at 0x7bc0c) into MBEVE. 0x2ba7e is integer power, so MBEVE = 2 to the power of the long at 0x7bc0c
   (17 for the measured 00020000 hex): a one-bit event mask. U4 words 23-25 are DONE.
   Left in U4: word 27 (= 1, set by the card at connect) and word 32 (high half of the port).
   READ 2026-12-08 in Ghidra (TCP-SER-B0-D02.BIN, 0x1c87c..0x1c8be): the connect routine takes a
   pointer to a record in (0x14,A6) and copies it into the mailbox (A1): word 2 = 1 (request), word 4 =
   low half of the record's long at +4, word 27 octal (byte 0x2e) = the record's word at +8, words
   30-31 = the record's long at +0xa (client address), words 32-33 = the record's long at +0xe (client
   port as a 32-bit value, so word 32 is its high half - 0 for any port below 65536). Then it calls
   0x1c4ce (the kick). So the 5 in MBFLG and the 1 in word 27 come from the CALLER's record, not from
   constants in this routine.
   READ 2026-12-08: the only caller is 0x1b938. It builds the record at (0x26,A6): +0 = mailbox
   pointer from the table at 0x7ba2e, +4 = long constant 5 (so MBFLG = 5 is set HERE), +8 = word
   constant 1 (set at 0x1b8ca, only after routine 0x1de08 returned 0), +0xa = long at (A1+0x16)+4
   (client address), +0xe = the 16-bit word at (A1+0x16)+2, zero-extended with andi #0xffff (client
   port). The +0x16 block has the socket-address layout (port at +2, address at +4) - its NAME is a
   GUESS, NOT VALIDATED. DONE: word 32 is always 0 because the port is a 16-bit value zero-extended
   into a long. Word 27 = constant 1 written at connect; what it MEANS is still OPEN (nothing in
   SINTRAN reads it - see above; look for a card routine that reads byte 0x2e of a mailbox).
   Searched 2026-12-08 (byte scan of TCP-SER-B0-D02.BIN, file offset = address, checked at 0x1c8a4):
   in the telnet code 0x1a000..0x1d000 no move.w / tst.w / cmp.w reads (0x2e,An); in the whole image the
   only cmpi.w on (0x2e,..) is 0x14a24 on (0x2e,A6), a stack frame. So no plain read of word 27 was
   found. Other addressing forms (index, word moved as part of a long) were NOT covered - not proof.
   Word 27 may be written and never read (both SINTRAN and the card) - GUESS, NOT VALIDATED.
   Tried 2026-12-09: a wider scan of TCP-SER-B0-D02.BIN looked for any 68000 instruction whose source or move
   destination is (0x2E,An). It found 243 places, nearly all on A6 (stack frames). The control FAILED: the known writer
   at 0x1C8A4 was not among them, because an immediate operand sits between its opcode and the 0x002E. So a byte scan
   cannot settle this, and a scan that misses the known writer proves nothing either way. The way to settle it is a
   READ watch on the mailbox's word 27 in ND memory during a telnet login, since the card reaches it through the bus.
   That is blocked: on the TCP-M copy RetroCore's DAP answered "No valid data breakpoints could be set" for every
   address form tried. U4 word 27 stays OPEN until RetroCore's ND machine takes a data breakpoint.
2. Find in the card's program (as U3 step 2) what it writes there. MBSID suggests "session id" - a GUESS,
   NOT VALIDATED.

## U5 - Are the buffer sizes the same on every machine?

Measured on two sessions of the TCP/IP machine M: both input 64 bytes at word 40, output 384 bytes at
word 100; mailboxes 400 octal words apart in one page. Only one machine has TCP/IP, so "every machine"
can only be answered from the source.

Steps:
1. Find where the card or SINTRAN chooses these values (MTMBINI copies MTIBSTA/MTIMAX/MTOBSTA/MTOMAX;
   find who sets those).
   2026-12-07: no store to MTIBSTA/MTIMAX/MTOBSTA/MTOMAX exists in the NPL source we have (only reads in
   MTMBINI and the byte movers). They are resident variables: K03 106023-106026, L07 4732-4735,
   M06 4733-4736. `@LOOK-AT MEMORY` 4732-4737 on the TCP/IP machine (M) read all zero, which does NOT
   match the mailbox (input start 40), so either MEMORY is the wrong address space or this M build has
   other addresses - NOT a result. Next: read them with `@LOOK-AT PHYSICAL` after finding the
   resident page mapping, or carve the M image for the initial values.
   Tried 2026-12-07: words 4730-4737 of the carved `M-VSX-500/resident/SINTRAN-M-DATA_commoncode.bin`
   (read as word = offset/2) hold code-like values (046017, 070030, ...), so that file does not start at
   address 0 or is not this area - its load address must be found first. NOT a result.
   Checked: EXTRACTING-RESIDENT-CODE.md says that file IS at base 0, so 4733 there is common CODE, not
   these variables. They must live in another area (a data bank or a POF page), or this carve is not
   the M06 build the symbols came from. OPEN.
   Tried 2026-12-08: searched the whole M SEGFIL0 carve (inputs/m-segfil0-be.bin) for four words in a
   row 40, x, 100, y with x and y in a few plausible max values (64 bytes / 384 bytes in words or
   bytes): no match. The units of MTIMAX/MTOMAX are not known, so this search could miss them - NOT a
   result. Next: read MTMBINI's code in the carve to see how it uses them, which gives the units.
   READ 2026-12-08 in s3vs-4.symb (lines 46870-46882, 47505-47532): MTMBINI loads each with A:= (a
   memory load, so they are VARIABLES, not constants) and stores them into MBIBU/MBINM/MBOBU/MBOUM; the
   byte movers compare a BYTE index against MTIMAX/MTOMAX and wrap to 0, so the maxima are counted in
   BYTES (expected 100 and 600 octal for the measured 64 and 384). The pattern search above did include
   40,100,100,600 and found nothing. In the K carve (resident/SINTRAN-DATA_commoncode.bin, base 0)
   words 106023-106026 (K03's addresses) are all 0, like the M LOOK-AT read. So in the saved image they
   are 0 and something fills them at run time; nothing in our NPL source stores to them. Who fills them
   is OPEN - GUESS, NOT VALIDATED: the card, or code in the missing part. Next: read them on a running
   machine with @LOOK-AT on the right space, or set a DAP write breakpoint (needs Ronny's OK).
   Checked 2026-12-09 in Ghidra (M carve resident/SINTRAN-M-DATA_commoncode.bin, base 0): M06 symbols put
   MTIBS..MTOMA at 4733-4736 (0x9DB-0x9DE) and MTMBINI at 064553 (0x696B). In this carve 0x9DB is code
   and 0x696B is all zero words, so neither the variables nor MTMBINI are in this file: they live in
   another resident area (the terminal-driver / data part) that we have not carved. The eight 0x09DB
   words in the file are instructions (e.g. 0x7F0E = STA -25,B), not pointers. Next: carve the area that
   holds MTMBINI (find which bank/page 064553 sits in on M), or read the values live.

## Debugger steps

- U1 MEASURED 2026-12-09 on a private copy of D100 (SINTRAN K, own ports, Ethernet off; Ronny's OK): DAP
  breakpoint at 0x9001 (entry 110001), then CONNECT-TO D100 from the copy itself ("REMOTE AND LOCAL
  SYSTEMS ARE THE SAME", TAD 775): the connection was made and 0x9001 was NOT hit. Control: a breakpoint
  at 0x98b3 (TADADM's connect code, the SendHeaderToTadPeer call) WAS hit on the next CONNECT-TO, so
  breakpoints work there. So a local CONNECT-TO does not enter TADADM by 110001. Not tested: a CONNECT-TO
  from another machine over HDLC/Ethernet, or a START-TADADM command - the caller of 110001 stays OPEN.
- U5 MEASURED 2026-12-09 on a private copy of the TCP/IP machine (SINTRAN M, ND-Loopback segment, IP set to
  192.168.199.99 in the copy's own (SYSTEM)AIP-CONFIG/AIP-HOSTS; Ronny's OK). A telnet login to it worked. DAP read of
  D-space 0x9DB..0x9DE (M06 MTIBS..MTOMA = 4733..4736 octal) while running: **40, 100, 100, 600 octal** (0x20, 0x40,
  0x40, 0x180). These are:
   - input buffer start at word 40, input max 100 bytes (64);
   - output buffer start at word 100, output max 600 bytes (384).
  This matches the mailbox readings and confirms that the maxima count BYTES. In the saved image the same words are 0,
  RetroCore's DAP refused a data breakpoint on this machine ("No valid data breakpoints could be set", for virtual
  0x9DB and for physical).
  **ANSWERED 2026-12-09: nothing writes them at run time; they are stored on the disc.** After a restart of the copy
  the words already held 40/100/100/600 before SINTRAN printed anything. A byte search of the copy's WD0-TCP.IMG
  for `00 20 00 40 00 40 01 80` found exactly two places, both inside `(SYSTEM)SEGFIL0:DATA` (SINTRAN's saved image):
   - file byte 0x203B6 (file page 64);
   - file byte 0x20FBB6 (file page 1055).
  0x3B6 bytes into a page is word 0x1DB, the same offset as 0x9DB in the page at 0x800, so the first hit is the
  copy that is loaded there. So the sizes are fixed in the SINTRAN image (set when the system was generated). Each
  machine has whatever its own SEGFIL0 holds; whether every M build has the same numbers is not checked.
  The earlier statement "in the saved image they are 0" was read at K's addresses (K carve) and in an M carve that
  does not contain this area, so it did not apply to this pack. The earlier pattern search of inputs/m-segfil0-be.bin
  that found nothing is not explained here; that carve may come from a different pack (NOT VALIDATED).

## Order

U1 (cheap, machine only) -> U4 step 1 and U5 step 1 (one more telnet session, same visit) -> U3/U4 card
program reading -> U2 (needs another session's lane or Ghidra).
