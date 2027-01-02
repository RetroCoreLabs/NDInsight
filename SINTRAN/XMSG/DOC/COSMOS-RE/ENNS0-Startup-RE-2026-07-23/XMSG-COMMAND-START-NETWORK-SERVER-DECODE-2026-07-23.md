# The START-NETWORK-SERVER command: its code, its message to XROUT, its parameters

Disassembly of the handler of `START-NETWORK-SERVER` in SINTRAN's **XMSG-COMMAND** program.

`[V]` = bytes read, disassembled, or quoted from a manual; `[I]` = inferred.

Main file: `xmsg-L-binaries/XMSG-COMMAND.PROG`, version **M** (banner "XMSG command program (210373M)").
Compared with `xmsg-L-binaries/XMSG-COMMAND-L03.PROG`.

**In short:**
- `[V]` The handler is at **word address 0o50722** (version M). It asks for the server `*XM-ENNS0`, prints
  **"Server not yet started - will try to start him now (wait 10 sec!)"** if there is none, and uses the
  XROUT service **XSNET = 85** (start/stop network server).
- `[V]` It does **not** create the name: no `XSCRS` or `XSNAM` is on its path. The name is made by the server on
  the card when it starts ([ennS0-exchange/README.md](../ennS0-exchange/README.md)).
- `[V]` "Unknown name (of server or system)" is XROUT's status 2, `XRUNN`.
- `[V]` If the program is not privileged, another text is printed:
  "*- ERROR: XMSG not started. (XFPRV status not 1) -*".

---

## 1. The :PROG file

Header (layout from `SINTRAN/File-Formats/prog-fileformat.md`: 7 big-endian words at file offset 0, bank-1
image at file offset **0x200**):

| word | field | M value | L03 value |
|---|---|---|---|
| 0 | start addr | 0 | 0 |
| 1 | restart addr | 1 | 1 |
| 2 | bank1 first | 0 | 0 |
| 3 | bank1 last | 0o125223 | 0o125275 |
| 4 | bank2 first | 0o177777 (none) | 0o177777 (none) |
| 5 | bank2 last | 0 | 0 |
| 6 | data-bank-copy | 0 | 0 |

Both are **one-bank** images loaded at address 0. The mapping is therefore

```
memory word address A  <->  file byte offset  0x200 + 2*A
```

**`[V]` Note on the M file:** `XMSG-COMMAND.PROG` is 111103 bytes (odd). The bank-1 image ends at file offset
0x15728; what follows, including a *second* copy of the XROUT/XMSG error texts ("Unknown name..." at file
0x18906), is **beyond bank1_last and is not loaded**. All addresses here are in the loaded part; the text the
program uses is at **0o113352**, file 0x12fd4. The L03 file is a plain 44-page one-bank image.

`tools/prog_load.py` reads such a file into a word array.

---

## 2. Where the handler is

### 2a. Command table @ 0o22334
The command names are one block of text with apostrophes (0x27) between them, starting at **file 0x4f74 /
word 0o23272** ("List-Ports'List-Tasks'...'Start-Network-Server'..."). `0x00` bytes fill up to a word.

The dispatch table is at **mem 0o22334** (referenced by the four command-scanner
sites 0o21756 / 0o22334 / 0o22736 / 0o22776). It is an array of
**(name_ptr, handler_ptr) word pairs**, one per command:

```
0o22334: 023272 033224   ; List-Ports
0o22336: 023300 033253   ; List-Tasks
...
name_ptr 024066 -> handler 050722   ; Start-Network-Server   <===
name_ptr 024101 -> handler 050672   ; Stop-Network-Server
name_ptr 024113 -> handler 051054   ; Define-Network-Connection
name_ptr 023501 -> handler 046343   ; Define-Remote-Name
name_ptr 023467 -> handler 046201   ; Define-Local-System
```

`[V]` name_ptr **0o24066** decodes to the ASCII "Start-Network-Server" (file
0x0526c), so its handler is **mem 0o50722**.

### 2b. Operator strings (all VERIFIED, loaded bank-1 copy)
| string | mem addr |
|---|---|
| "Start-Network-Server" (command name) | 0o24066 |
| "Server not yet started - will try to start him now (wait 10 sec!)" | 0o50617 |
| "Error in communicating with XROUT." | 0o27510 |
| "Unknown name (of server or system)" | 0o113352 |

---

## 3. What the handler does

### 3a. Handler @0o50722
The code calls shared library routines through a pool of pointers and constants at **0o51024-0o51052** (the
disassembler shows that pool as instructions; they are not). Targets include 0o54026, 0o70752, 0o70760,
0o62534, and the two `MON 104` print calls at 0o50744 / 0o50746 that give the "Server not yet started..."
text.

### 3b. The XROUT services

All XMSG monitor calls in XMSG-COMMAND funnel through **three** `MON 200B`
sites; the shared library wrapper is at **0o72314** (M) / 0o72366 (L03):

```
0o72312  LDF *-55   ; XMSG function word
0o72313  LDX *-53   ; parameter-block pointer
0o72314  MON 200    ; <== the one XMSG call site used by all XF* operations
```

The network-server helper that feeds this wrapper loads the XROUT service code
**85 = XSNET**:

```
0o72544  LDA -86,B          ; branch on "start vs stop" selector
0o72545  JAZ =072565
0o72546  SAA 85             ; <== XSNET  "Start/stop gateway (network server)"
```

There is also a per-service constant table (each cell referenced by its helper):
`XSGMG=0o107` @0o77323, `XSCRS=0o120` @0o77433, `XSGIN=0o122` @0o77453,
`XSDLO=0o123` @0o77463 (Define-Local-System), `XSLEK=0o124` @0o77473,
`XSNET=0o125` @0o77503. `[V]` The same structure is in L03 (MON 200 @0o72366, `SAA 85` @0o72620).

### 3c. The first message it sends
28 bytes, seen in a trace of MON 200B, big-endian words:

```
0154 0018 FF09 2A58 4D2D 454E 4E53 3000 FD05 454E 4E53 3000 0A02 0001
                FF 09  *  X  M  -  E  N  N  S  0        <- server name *XM-ENNS0 (9 chars)
                          FD 05  E  N  N  S  0          <- ENNS0 (5 chars, RT/friendly)
                                              0A02 0001 <- trailing integer params
```
The service byte is `54` = 84, **XSLEK**: send a letter to the named server and kick it. `FF09` is string
parameter 1, `FD05` string parameter 3, `0A02 0001` integer parameter 10 = 1. Sent with
`XFGET(2) -> XFWRI(7) -> XFSND(12)` from port 4 to **port 0**, XROUT. Only when the server has answered with
its magic number does the program send **XSNET** with that number
([ENNS0-DEF-NETWORK-CONN-MESSAGE-SEMANTICS-2026-08-10.md](../ENNS0-DEF-NETWORK-CONN-MESSAGE-SEMANTICS-2026-08-10.md)).

Which test in XROUT gives status 2:
[XROUT-XSNET-XRUNN-CONDITION-DECODE-2026-07-23.md](XROUT-XSNET-XRUNN-CONDITION-DECODE-2026-07-23.md).

---

## 4. The start sequence in ND's own manual

`[V]` ND-210580 page 6, the warm-start file:
```
@ABORT ENNS0
@RT ENNS0
@HOLD 0,0 / @HOLD 5,2
@(UTILITY)XMSG-COMMAND
SET-PRIVILEGED
'  All mapping between COSMOS names and System numbers defined in
'  the XMSG-STARTUP file. (DEFINE-REMOTE-NAME COMMANDS)
START-NETWORK-SERVER ENNS0,,,N
DEF-NETWORK-CONN <remote> ENNS0,,0,0,0,0    (x N)
LIST-NETWORK-SERVERS,,
```

`DEFINE-REMOTE-NAME` maps the names of other systems to their numbers. It does not create `*XM-ENNS0`.
`DEF-NETWORK-CONN` comes after the start and ties a remote system to the server.

---

## 5. Addresses (version M unless noted)

| item | addr / value |
|---|---|
| command dispatch table (name_ptr,handler_ptr pairs) | 0o22334 |
| Start-Network-Server name_ptr -> handler | 0o24066 -> **0o50722** |
| "Server not yet started - will try to start him now" | 0o50617 |
| shared XMSG-library MON 200B wrapper | **0o72314** (L03: 0o72366) |
| `SAA 85` (XSNET service load) | **0o72546** (L03: 0o72620) |
| XROUT service constant cells | XSGMG@0o77323 XSCRS@0o77433 XSGIN@0o77453 XSDLO@0o77463 XSLEK@0o77473 XSNET@0o77503 |
| "Unknown name (of server or system)" (loaded copy) | 0o113352 |
| service codes (decimal, from XMSG-VALUES-L.SYMB) | XSNAM=66 XSGMG=71 XSCRS=80 XSGIN=82 XSDLO=83 XSLEK=84 **XSNET=85** ; XRUNN=2 |

---

## 6. The command parameters and the "Wide Area Network (Y/N)?" question

The full command is **START-NETWORK-SERVER** (`start-net-server` is the
abbreviation). It takes **four** parameters, documented in the COSMOS Ethernet
Option installation description **ND-210580B p.4**
(`Installation\Installation-Description\ND-210580-02-EN.md`):

```
X-C:START-NETWORK-SERVER
Server name?               ENNS0
Server system name?        => default: local system
Window size?               => number of receive buffers (default 5, max 6 on the
                              old 108630 board)
Wide Area Network(Y/N)? N  => Local Area Network
```

`[V]` The last answer says whether the server serves a **wide-area network** (public data network, X.21/X.25)
or a **local area network**. It has nothing to do with loading or restarting the firmware.

`[V]` The COSMOS X.25 Operator's Guide **ND-30.034.01 p.84** confirms the same
four-parameter list, and notes that for the X.25/X.21 servers the default is
**Y** - those servers run over the public data network, e.g.
`START-NETWORK-SERVER,X21NS,,,Y`.

### What the answer changes
`[V]` It marks the server's link as a **wide-area gateway**:
- The XMSG symbol table has **`XL5WA = 14` (% Wide area gateway, i.e. costs money)**.
- The **XSNSI** service reports "Network type: 0 = local area, 1 = wide area".
- XROUT treats WAN destinations differently: e.g. the Send-Letter variant
  restricted to the local network fails for WAN-only systems, and **LIST-ROUTES**
  shows "WAN - using Wide Area Network (PDN)".

`[I]` That the **`Y` answer is what sets `XL5WA`** is the one inferred step; the
rest is quoted from the manuals/symbols.

### For ENNS0 the answer is N
`[V]` Every ND source gives `N` for ENNS0: **`START-NETWORK-SERVER ENNS0,,,N`** - ND-210580-02 p.6 and the
**SINTRAN III System Supervisor ND-30.003.007**.

With `Y` ENNS0 also starts (seen on the RetroCore emulator), but everything reached through it is then marked
as wide area, "costs money".
