# A patch for the TCP option parser in TCP-SER-D02

The option parser at 0x16CBA in `TCP-SER-B0-D02.BIN` reports every TCP option kind above 2 as
an error. That gives these TCPP lines on the console for every connection from Windows:

```
047301B: TCPP0-TCP      Invalid argument
         Information: 047303B:  Operation not supported on socket
```

The analysis is in [TCP-OPTION-PARSER.md](TCP-OPTION-PARSER.md). This page gives a 2-byte patch that
ends the option walk quietly when the kind is above 2: no report, no error. Kinds above 2 are NOT parsed
or skipped. FAULT 1 (index one byte too far after MSS) and FAULT 2 (NOP does not move the index) stay
as they are.

The patch goes into the SINTRAN segment after the firmware has been loaded. The `:BPUN` files and
`TCP-IP-LO-D02:MODE` are not changed, so their checksums stay valid, and going back is just not running
the patch.

**Result, seen on the RetroCore emulator with ND's own firmware:** with the patch in, the lines are no
longer printed. Running `TCP-IP-LO-D02:MODE` without the patch brings them back.

## How to apply it

1. Load the firmware: `@MODE (TCP-IP)TCP-IP-LO-D02:MODE,,`.
2. Apply the patch (see "The patch file" below). Word `133412` must read `022156` before the change; any
   other old word means the loaded firmware is not the one this patch was made for.
3. Start TCP with `TCP-START-D02:MODE`.

The patch has to be applied again after every run of `TCP-IP-LO-D02:MODE`, because that file loads bank 0
from the `:BPUN` again.

To do it at every boot, put [TCP-OPTFIX-D02.MODE](TCP-OPTFIX-D02.MODE) on the pack as
`(TCP-IP)TCP-OPTFIX-D02:MODE` (parity is decided per file - read
[../COPYING-FILES-TO-SINTRAN.md](../COPYING-FILES-TO-SINTRAN.md) first; wrong parity gives
`ILL. CHARACTER` and the patch does nothing). In `HENT-MODE:MODE`, add
`@MODE (TCP-IP)TCP-OPTFIX-D02:MODE,,` on the line straight after
`@MODE (TCP-IP)TCP-IP-LO-D02:MODE,,`. Its output must show `133412/ 022156 60050`.

## The patch

One instruction, 2 bytes, at the start of the unknown-kind report:

```
address  old bytes  old instruction           new bytes  new instruction
016E14   24 6E      movea.l $14(a6),a2 (1st   60 28      bra.b $16E3E
                    half of the instruction)
```

0x16E3E is the code the old path already ran after the report:

```
016E3E  42 6E 00 26   clr.w $26(a6)     bytes left = 0
016E42  60 00 FE 96   bra.w $16CDA      loop test: bytes left <= 0 -> leave at $16E46
016E46  movea.l (sp)+,a6 ; movea.l (sp)+,a2 ; jmp 2(a2)     normal return
```

So a kind above 2 now does exactly what it did before, minus the report: the walk stops and
the routine returns normally. Only the console line goes away.

**Branch distance:** `bra.b` is `60` plus an 8-bit distance counted from
the address after the instruction: 0x16E3E - 0x16E16 = `$28`. Calculated by hand, not run through an
assembler.

**What is left behind:** bytes 0x16E16-0x16E3D (the rest of the old report block) are
never reached any more. They stay in the image unchanged.

## The patch file: TCP-OPTFIX-D02:MODE

[TCP-OPTFIX-D02.MODE](TCP-OPTFIX-D02.MODE). The part that does the work:

```
@LOOK-AT SEGMENT TCPS0B0
133412/60050
.
```

### Where the numbers come from

| Value | Meaning | How it was found |
|---|---|---|
| `TCPS0B0` | the segment that holds bank 0 of the firmware | `TCP-IP-LO-D02:MODE`: `NEW-SEGMENT TCPS0B0` then `READ-BI (TCP-IP)TCP-SER-B0-D02:BPUN` |
| bank 0 | 68000 addresses 0x00000-0x1FFFF | the image `TCP-SER-B0-D02.BIN` is the four bank payloads in order: each `:BPUN` payload (from file offset 0x44, 131072 bytes) was compared with the image, all four equal |
| `133412` | segment word address, octal | 68000 byte address 0x16E14 / 2 = 0xB70A = 46858 = 133412B. The 68000 and the ND-100 are both big-endian, so byte 0x16E14 is the high byte of word 0xB70A |
| `022156` | the old word | bytes `24 6E` = 0x246E = 9326 = 022156B. Read at 0x16E14 of the `:BPUN` payload and of the image |
| `60050` | the new word | bytes `60 28` = 0x6028 = 24616 = 060050B |

That segment word 0 holds payload byte 0 comes from the D02 segment recovery, which found
each bank's 128 KB payload as a page-aligned copy in `SEGFIL0:DATA` and checked it against
the `:BPUN` checksum (see `SINTRAN/XMSG/DOC/COSMOS-RE/TCPIP-D02-SEGMENT-RECOVERY-2026-07-30.md`).
The segment NUMBER differs between loads (145 in one listing, 146 in another), so the patch
uses the segment NAME.

### Why LOOK-AT SEGMENT and not DMAC

ND's own install files patch a loaded firmware bank segment this way. The B05 loader,
`TCP-IP-LO-1-B05.MODE`, does it after its `READ-BI` lines:

```
@LOOK-AT SEGMENT TCPS1B1
150615/0
0
0
.
```

and its listing (`TCP-IP-LO-1-B05.LIST`) shows the reply:

```
@LOOK-AT SEGMENT TCPS1B1
READY:
150615/ 000000 0
 000000 0
 000000 0
 000000 .
-END
```

So `address/value` shows the old word and writes the new one, the next line is the next
word, and `.` ends without changing the word it is at. Addresses and values are octal
(`TCP-IP-LO-D02:MODE` writes -4 as `177774`). The D02 loader carries the same form
commented out, for segment `FTPS0`. ND's note with those settings says the controller must
be restarted before a change has effect, which fits: the patch goes in after the load and
before `TCP-START-D02:MODE`.

In the TCP files, DMAC is used only by `DEFINE-TCPP-D02:MODE` and `DEFINE-FTPRT-D02:MODE`,
to patch resident SINTRAN (`)RESSM`, `)CLOAD S3PATCH`). How DMAC would address a named
segment is not known here, so it is not used.

## Is the change safe?

Read from the image. It is loaded at address 0, so the file offset equals the address.

- **Nothing else uses the replaced bytes.** There is one way into 0x16E14: the
  `bne.b` at 0x16E0C (kind is not 1, after the kind-2 test at 0x16D0A sent it there).
  Nothing references 0x16E36 or 0x16E3C. 0x16E3E was reached only by falling through from
  the report call, and 0x16E42 from 0x16E04 and 0x16E12; both stay as they are.
- **No pointer into the block.** The whole image was searched for `00 01 6E ??` (a 32-bit
  pointer into 0x16Exx). Three hits, none of them a pointer: 0x3896 is inside
  `cmpi.w #1,d0 ; bgt`, 0x1626F inside `beq.w`, 0x1EF9F inside `bra.w`.
- **Limit of that check:** a jump through a computed address would not show up. Nothing in the
  routine suggests one, but it is not proven.
- **No registers or frame fields change** compared with the old path, other than the ones
  the report call used to set (`$50`-`$5A`, only arguments for 0xA83C). The kind-2 error
  path at 0x16DD6 sets its own, so a SYN with a broken MSS length (below 4) is still reported.
- **What is not changed:** FAULT 1 and FAULT 2 stay. After MSS the walk still reads one
  byte too far; if that byte is above 2 the walk now stops quietly, exactly where it
  stopped before. Windows and Linux connections behave as in the analysis, apart from
  the missing line.

## Not known

- The patch was applied by hand; `TCP-OPTFIX-D02:MODE` itself has not been run as a file.
- The 13 SYN layouts of the analysis, a broken MSS length, and long FTP transfers have not been measured
  with the patch in.
- Which program copies the segments to the controller has not been read. That the copy
  happens at `TCP-START-D02:MODE` (after `PO-STOP-D02 0`) comes from the order of the ND
  files and ND's restart note, not from the code.
- The report routine at 0xA83C has not been read. Whether anything depends on it being called
  for an unknown kind is not known.
- Whether real ND hardware prints the same line. The same image should behave the same,
  but nobody has measured it.
