# ENNS0 and the "getMagic" texts: what the ENCOS dump and monitor programs contain

The texts `" XROUT   ID  "`, `" subfunction getMagic"`, `defDTE` and `clrDTE` in the COSMOS Ethernet programs look like
the code that talks to XROUT. They are not: they are labels of a **trace printer**. This page says which program
contains what, and which XROUT services the labels stand for. The messages that ENNS0, the card and XROUT really
exchange are decoded in [COSMOS-RE/ennS0-exchange/](COSMOS-RE/ennS0-exchange/README.md).

- The labels (also `MONTR   ID`, `XGATE   ID`, `MESG`) are in all three ND-100 images: `ENCOSE0-DUMP.BPUN` at
  ram:227a/2281, `encos-mon-ii` at ram:2424/242b, and `encos-mon-i`. VERIFIED.
- `getMagic` stands for the XROUT service **`XSGMG` = 71**, "Get magic from name", privileged (`XMSG-API.md` section
  6.4, `xmsg-constants.json`). `defDTE`/`clrDTE` define and clear the DTE address of a remote system.
- The card's 68000 firmware (`encos-ser-all-banks-68k.bin`) has no text `XROUT` or `magic`. VERIFIED. It does call
  XMSG, through the ND-100's driver.

---

## 1. What the images are

| Image | Processor | What it is |
|---|---|---|
| `ENCOSE0-DUMP.BPUN` | ND-100 | dump of the loaded ENNS0/ENCOS segment: start texts (`ENNS0-POSU`, `Check if RTCOMMON is in interface memory`, the MON PIOC error texts) and the trace printer |
| `encos-mon-ii-b01.prog` | ND-100 | ETHERNET COSMOS SERVER trace and dump program for Ethernet II, with the same printer |
| `encos-mon-i-b01.prog` | ND-100 | the same for Ethernet I |
| `encos-ser-all-banks-68k.bin` | 68000 | the card's firmware |

---

## 2. The trace printer (VERIFIED structure)

`ENCOSE0-DUMP.BPUN`, function entry `RADD SL,DX` @ ram:1fd9 (PLANC thunk), body
around ram:20e0-216c, string-descriptor table ram:216d-217a. It walks a trace
record (pointer in a local, typically `-0x7a,B`) and, per record, prints a header
label then formats fields. The record's high-byte selector fields choose the label:

- Record-type labels (one block per type): `MESG` (ram:2213 area), `XGATE ID`
  (ram:2247), `XROUT ID` (ram:227a), `MONTR ID` (ram:22be).
- Under `XROUT ID`, the subfunction labels printed are
  `subfunction getMagic` (ram:2281), `defDTE` (ram:2298 block), `clrDTE`, and
  `**SUBFUNCTION UNKNOWN** value` (ram:2294) for the default case.
- The formatter also prints `**TYPE UNKNOWN** value`, `status OK`,
  `**STATUS BAD** value` - i.e. each record carries a type, a subfunction, and a
  status word, all displayed.

A sibling formatter for the Network-PDU trace records is at ram:230a (string table
@ ram:2386, pointing into the `2498` NPDU string block: `in/from ND/out/to ND`,
`DT nr`, `AK nr credit`, `DR by user reason`, `!!! UNKNOWN NPDU TYPE !!!`).
The number that each label stands for was not read out of the compares; the numbers in section 3 come from ND's own
constants.

---

## 3. The services (from the XMSG constants, version M)

| Trace label | XROUT service | Code | Meaning |
|---|---|---|---|
| getMagic | `XSGMG` | 71 | Get magic number from a name (privileged) |
| (registration) | `XSNAM` | 66 | Give a name to this port |
| (registration) | `XSCRS` | 80 | Create service (name + number of service points) |
| (start server) | `XSNET` | 85 | Start/stop network server (privileged) |
| defDTE/clrDTE | (network-server DTE bind/unbind subfunctions) | - | X.25/Ethernet address mapping for a remote system |

Supporting XMSG function codes (`T` on `MON 200B`): `XFP2M`=23 port->magic,
`XFM2P`=22 magic->{system,port}, `XFSND`=12 send to remote port, `XFRCV`=13 receive.
Failure code: **`XEIMA` = -19**, "Invalid magic number"; on the wire subtype `0x07` with Flags2 `0xFFED`
([XMSG-PROTOCOL.md](XMSG-PROTOCOL.md), subtype 0x07). "Unknown name (of server or system)" is the XROUT status `XRUNN`
= 2 (`XMSG-API.md` section 6.6).

A magic number is 32 bits, `system << 16 | port << 7 | random`, with a 9-bit port counted from 1 and a 7-bit random part
that stops old references from being used again
([XMSG-MAGIC-NUMBER-LAYOUT-CARVED-2026-07-26.md](XMSG-MAGIC-NUMBER-LAYOUT-CARVED-2026-07-26.md)).

---

## 4. The only XMSG calls in ENNS0

`ENCOSE0-DUMP.BPUN` has exactly **two** XMSG calls (`MON 200B`, 0xD680): at ram:3127 and ram:312a, both in one routine at
ram:30cd-3163.

- `SAT 0x0; MON 200B` = **XFDUM**, then `SAT 0x1; MON 200B` = **XFDCT**, disconnect from the message system. The value
  that comes back is made into digits with an `RDIV` loop (`DAT_ram_03f0`).
- Its only caller is at ram:3276 (call at ram:3292, indirect `JPL I *0x32cd`, whose word holds 0x30cd), which builds
  texts.
- There is no `XFRCV`, `XFOPN`, `XFSND` or `XFWRI`.

The number of a monitor call is part of the instruction, so the count is exact, unless a `MON` is built in a register and
run with `EXR`; no sign of that was seen.

So the ND-100 program does not register the server with XROUT. The card's firmware does that, through the driver's calls
(XSNAM, 66), and the command program starts the server with `XSNET` (85). All this happens inside the ND-100 through
XMSG; it is not seen on HDLC or Ethernet.
