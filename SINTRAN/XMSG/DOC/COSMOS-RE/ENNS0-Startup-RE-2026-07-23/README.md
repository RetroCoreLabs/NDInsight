# ENNS0: the start of the COSMOS Ethernet server

Disassembly of the parts that take part in the start of the COSMOS network server ENNS0 on the ND Ethernet II
card (PCB 3094 / ND-110063): the program ENNS0 on the ND-100, the card's 68000 firmware, SINTRAN's PIOC driver,
the command program XMSG-COMMAND, and XROUT. The firmware itself is described in
`Installation/Communication/Ethernet/x/stripped/docs/`.

`[V]` = decoded bytes, read source or manual; `[I]` = inferred.

## How the start goes

1. `@RT ENNS0`, or the kick of step 2. ENNS0 tests that XMSG runs, loads the firmware and starts the card through MON 255B (PIOCM). The
   kernel resets the card, waits up to 3 seconds for the key PRKEY in the card's memory, and gives the start
   command. ENNS0 then waits on logical unit 2240B; that is its normal state.
2. `START-NETWORK-SERVER ENNS0,,,N` in XMSG-COMMAND sends XROUT a letter for `*XM-ENNS0` with XSLEK (84), "send letter
   and kick if unavailable". If there is no server yet, ENNS0 is started and the command says "Server not yet
   started - will try to start him now (wait 10 sec!)".
3. The server on the card gives its port the name `*XM-ENNS0` (XSNAM, 66).
4. The command program gets the server's magic number and sends XSNET (85). XROUT now has the network server.
5. `DEFINE-NETWORK-CONNECTION` for each remote system.

"Unknown name (of server or system)" means that step 3 has not been done, or that the port has been closed
again. Steps 2-5 message by message: [ennS0-exchange/README.md](../ennS0-exchange/README.md) and
[ENNS0-DEF-NETWORK-CONN-MESSAGE-SEMANTICS-2026-08-10.md](../ENNS0-DEF-NETWORK-CONN-MESSAGE-SEMANTICS-2026-08-10.md).

## The pages

| Page | What it tells |
|---|---|
| [ENNS0-POLL-FINDINGS.md](ENNS0-POLL-FINDINGS.md) | ENNS0 has no IOX/IOXT; all access to the card is through MON 255B |
| [ENNS0-PIOCM-START-FINDINGS-2026-07-23.md](ENNS0-PIOCM-START-FINDINGS-2026-07-23.md) | MON 255B and the start sequence PISTA: reset, wait for PRKEY, start command |
| [ENNS0-POSU-XROUT-ERROR-GATE-2026-07-23.md](ENNS0-POSU-XROUT-ERROR-GATE-2026-07-23.md) | the steps of the start and the error messages |
| [ANNOTATED-ENNS0-DISASSEMBLY-2026-07-23.md](ANNOTATED-ENNS0-DISASSEMBLY-2026-07-23.md) | the start-up code with comments |
| [ROOT-CAUSE-ENNS0-HANGS-INPUT-WAIT-LU2240B-2026-07-23.md](ROOT-CAUSE-ENNS0-HANGS-INPUT-WAIT-LU2240B-2026-07-23.md) | what ENNS0 looks like while it waits |
| [ENNS0-LU2240B-DEVICE-PIN-2026-07-23.md](ENNS0-LU2240B-DEVICE-PIN-2026-07-23.md) | logical unit 2240B and its datafield |
| [ENNS0-LU2240B-INPUT-PATH-FIX-2026-07-23.md](ENNS0-LU2240B-INPUT-PATH-FIX-2026-07-23.md) | how "input" from the card reaches the ND-100 |
| [FIRMWARE-SUPERKICK-TRIGGER-WHY-NO-INT12-2026-07-23.md](FIRMWARE-SUPERKICK-TRIGGER-WHY-NO-INT12-2026-07-23.md) | the superkick ring, both sides |
| [FIRST-SUPERKICK-BRIDGE-DECODE-2026-07-23.md](FIRST-SUPERKICK-BRIDGE-DECODE-2026-07-23.md) | the firmware's scheduler and the start handler |
| [MAKE-RUNNABLE-TRIGGER-AND-FIX-2026-07-23.md](MAKE-RUNNABLE-TRIGGER-AND-FIX-2026-07-23.md) | every kick between the ND-100 and the card |
| [ENNS0-XROUT-UNKNOWN-NAME-ROOTCAUSE-2026-07-23.md](ENNS0-XROUT-UNKNOWN-NAME-ROOTCAUSE-2026-07-23.md) | the message trace of a start that ends in "Unknown name" |
| [XMSG-COMMAND-START-NETWORK-SERVER-DECODE-2026-07-23.md](XMSG-COMMAND-START-NETWORK-SERVER-DECODE-2026-07-23.md) | the command's code and its parameters |
| [XROUT-XSNET-XRUNN-CONDITION-DECODE-2026-07-23.md](XROUT-XSNET-XRUNN-CONDITION-DECODE-2026-07-23.md) | XROUT: name table, services, status codes |
| [XMSG-XROUT-CARVE-LOCATE-AND-RECIPE-2026-07-23.md](XMSG-XROUT-CARVE-LOCATE-AND-RECIPE-2026-07-23.md) | the XMSG program files and how to read them |

Two facts from the firmware documents that belong here: the firmware writes PRKEY from exactly one
instruction, 0x1CF4, in its reset entry; and the start handler at 0x1B00 picks the subfunction through the
table at 0x512, where subfunction 5 goes to 0x1C48 and answers MON_CODE = +1. MON_CODE has a sign: +1 = OK,
-2/-4/-5 = errors. PARAM = 0x1E (30) in the answer is a constant, the vector number. REQUEST = 0 gives -5,
"no request pending", and is harmless.

## Files in xmsg-L-binaries

23 XMSG files from a SINTRAN L disk. The ones used here:

- `XMSG-COMMAND.PROG` (111103 B), version **M** (210373M).
- `XMSG-COMMAND-L03.PROG` (90112 B), version L03.
- `XMSG-XROUT-L03.BPUN` (80450 B), XROUT; `XMSG-KERNEL-L03.BPUN`, the XMSG kernel.
- `XMSG-SYMBOL-L03.SYMB`, `XMSG-VALUES-L.SYMB`, `XMSG-SYS-DEF-L.SYMB`, `XMSG-SYSTABS-L03.SYMB`,
  `XMSG-POFTABS-L03.SYMB`, `XMSG-PL-VALUES-L.INCL` = symbol/constant tables.

## Tools

Small Python programs for these files:

- `brf_link.py` - BRF loader and linker: a `.brf` object becomes a flat ND-100 image and a symbol table. All
  174 units of encos-err-i-b01.brf link with correct checksums. Symbol names are packed six-bit characters:
  `ascii = c|0o100 if c<0o40 else c` (0 = space), **not** `c + 0o40`.
- `m68kdis.py` - small MC68000 disassembler.
- `prog_load.py`, `progtool.py` - read a `:PROG` file, find texts and references.
- `bpun_load.py` - reads a `:BPUN` file.
- helpers: `find_callers.py`/`callers.py` (callers), `csval.py` (checksum), `scan.py`/`scanprog.py`,
  `census*.py`, `dumpstrings.py`, `dumpwords.py`, `resolve.py`, `symdump.py`.

`python brf_link.py <path-to>.brf` lists the symbols with their addresses. An ND-100 disassembler is not in
this folder; the helpers that print instructions need one. PLANC puts data words between the instructions, so
a plain disassembler shows some data as code.

Inputs: `Installation/Communication/Ethernet/x/encos-err-i-b01.brf` (MAIN @031655) and
`Installation/Communication/Ethernet/x/stripped/encos-ser-all-banks-68k.bin`.

## See also

- [ENNS0-XROUT-GETMAGIC-FINDINGS-2026-07-07.md](../../ENNS0-XROUT-GETMAGIC-FINDINGS-2026-07-07.md)
- `Installation/Installation-Description/ND-210580-02-EN.md` - ND's installation and operator document for the
  COSMOS Ethernet option (ENCOS-INJ, the start sequence on page 6, LIST-NETWORK-SERVERS).
- `SINTRAN/NPL-SOURCE/NPL/RP-P2-PIOC.NPL` - the kernel's PIOCM (MON 255B) driver.
