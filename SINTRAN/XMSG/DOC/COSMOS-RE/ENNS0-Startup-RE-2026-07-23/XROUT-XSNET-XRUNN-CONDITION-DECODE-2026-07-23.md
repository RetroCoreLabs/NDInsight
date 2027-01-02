# XROUT: when it answers "Unknown name" (XRUNN = 2), and how names get into its table

Disassembly of SINTRAN's **XROUT** (`xmsg-L-binaries/XMSG-XROUT-L03.BPUN`), version L03. Addresses are for L03.

`[V]` = decoded bytes, source or manual; `[I]` = inferred.

**In short:**

- `[V]` **XSNET (service 85) never answers XRUNN=2.** Its handler `RSNET` @ **0o13753** has an error jump table
  (0o14364-0o14407) with the status codes **6, 10, 16, 17, 18, 27, 31, 33, 36, 39**.
- `[V]` **XRUNN=2 means that the name is not in the name table.** It comes from the services that look up a name
  through **CHNAM @ 0o20161**, such as `getMagic` (**RSGMG** @0o6200, XSGMG=71) and get-info-about-name
  (**RSGIN** @0o6231, XSGIN=82).
- `[V]` Names get into the table only through **YNNAM @ 0o17710**, called by `XSCRS` (create service, 80),
  `XSNAM` (give name to port, 66) and `XSDRN` (define remote name, 73). All three need a **local system number**
  first; without it they answer **XRNLS=27** "No local system number defined".
- So `START-NETWORK-SERVER ENNS0` ends with "Unknown name" when no port has the name **`*XM-ENNS0`**. The
  server on the Ethernet card gives its own port that name with `XSNAM`
  ([ennS0-exchange/README.md](../ennS0-exchange/README.md)). `DEFINE-REMOTE-NAME` puts in the names of other
  *systems*: `DEF-REMOTE,,D100 100` adds the name `D100` and does not help here.

---

## 1. The BPUN file format

`tools/bpun_load.py` reads the ND-100 absolute binary format, **ND-06.014.2A section 4.2.5.1** ("Binary Format
Load"):

```
A B C ! E F G H I
  A = arbitrary text (here a paper-tape octal bootstrap, high-bit CR = 0x8D)
  C = octal number just before '!'  = program start address
  ! = 0x21 start-of-binary marker
  E = block load address (2 bytes, MSB first)
  F = word count           (2 bytes, MSB first; E,F,H not counted)
  G = F data words         (2 bytes each, MSB first)
  H = checksum = 16-bit arithmetic sum of the G words
  I = action byte (0 => start at C ; nonzero => return to operator)
```

Applied to the two XMSG segment images (both checksums **VERIFIED OK**):

| file | load base | words | span | checksum |
|---|---|---|---|---|
| `XMSG-XROUT-L03.BPUN`  | **0o000000** | 39943 | 0o000000-0o116006 | calc=file=0o000540 OK |
| `XMSG-KERNEL-L03.BPUN` | **0o120000** | 23551 | 0o120000-0o175776 | calc=file=0o005520 OK |

`[V]` XROUT and the XMSG kernel are linked into **one logical address space**: XROUT at 0, the kernel at
0o120000. That is why XROUT's pointer cells hold kernel addresses (0o120605 CFMSK, 0o131104 YPFND, 0o132617
ZRALL, ...). Names come from `XMSG-SYMBOL-L03.SYMB` (NAME=octal, high-bit ASCII); the `RS*` symbols are the entry
addresses of the services.

---

## 2. The table of services [V]

The service-code -> handler table is at **0o2323 (run 1) + 0o2334 (run 2)**,
indexed as **`RSTAB[0o2223 + service_code]`** (verified against three known
slots: XSCRS=80@0o2343, XSGIN=82@0o2345, XSDLO=83@0o2346, XSNET=85@0o2350).
Relevant entries:

```
0o2343 -> 0o5463  RSCRS  (XSCRS=80  create service)
0o2345 -> 0o6231  RSGIN  (XSGIN=82  get info about name)
0o2346 -> 0o11357 RSDLO  (XSDLO=83  define local system)
0o2350 -> 0o13753 RSNET  (XSNET=85  start/stop gateway)   <== the "start" call
0o2334 -> 0o5620  RSDRN  (XSDRN=73  define remote name)
     RSGMG=0o6200 (XSGMG=71 getMagic), RSNAM=0o5433 (XSNAM=66 give name)
```

---

## 3. XSNET (RSNET) does not answer XRUNN=2 [V]

`RSNET` @0o13753 processing spine (frame register B; the request/letter is
reached via `-115,B`/`-118,B`), resolved call targets in brackets:

```
0o14050  LDD  =0o14012          ; A,D = server-name descriptor from the letter
0o14051  JPL  [CHMAG 0o20204]   ; check the caller's MAGIC number in the request
0o14054  JMP  [-> 0o14370]      ; magic bad  -> SAA 39
0o14055  JPL  [RCHEK 0o20036]   ; request check (calls kernel YPFND 0o131104)
0o14056  JMP  [-> 0o14370]      ; check fail -> SAA 39
0o14060  JPL  [QNFND 0o15141]   ; search the net-server/friend table (50-word entries)
0o14062  JMP  [-> 0o14374]      ; not found -> SAA 16
 ...
0o14126  JPL  [QNSIN 0o14430]   ; success path: Name-Server INSERT (net-server table)
```

Its complete error jump-table (each `SAA n; JPL XRPLY`), decoded byte-for-byte:

```
0o14364 SAA 6  -> XRPLY   XRMMP  Missing mandatory parameter
0o14366 SAA 18 -> XRPLY   XRNXD  Not enough resources (XD/XF/XM) for start-link/netserver
0o14370 SAA 39 -> XRPLY   XRSNR  This server is not running
0o14372 SAA 27 -> XRPLY   XRNLS  No local system number defined
0o14374 SAA 16 -> XRPLY   XRILN  Illegal/Reserved LUN for link
0o14376 SAA 17 -> XRPLY   XRNXL  No more Link Descriptors (XL-blocks)
0o14400 SAA 36 -> XRPLY   XRRFU  Routing table full
0o14402 SAA 10 -> XRPLY   XRPRV  Caller not privileged
0o14404 SAA 31 -> QCRAS   XRNSE  Not a service port
0o14406 SAA 33 -> QCRAS   XRUKS  Unknown remote system name or number
```

`[V]` **There is no `SAA 2` anywhere on the RSNET path.** XSNET cannot return
XRUNN. The two `SAT 2` instructions in RSNET (0o14171, 0o14752) are index/arg
loads (`T:=2`), not status codes. RCHEK (0o20036) and CHMAG (0o20204) were also
fully disassembled - neither emits `SAA 2` (RCHEK exits via the dispatcher
fall-through `FDPLX`; CHMAG is a compare loop ending in `EXIT`).

Note the co-requisite already visible here: XSNET itself returns **XRNLS=27**
(0o14372) if no local system number is defined, and **XRSNR=39** (0o14370) if
the server/magic check fails.

---

## 4. Where XRUNN=2 comes from [V]

### 4a. getMagic (RSGMG, XSGMG=71)

`RSGMG` @0o6200, byte-verified:

```
0o6200 RSGMG  JPL  [RCPRV 0o20074]   ; check privileged
0o6201        JPL  [CHNAM 0o20161]   ; look up the NAME in the XROUT name table
0o6202        STX  -95,B             ; X = name-entry ptr (0 if not found)
0o6203        JXZ  =>0o6220          ; name NOT FOUND -> error path
0o6204        JPL  [RCHEK 0o20036]
0o6205        JMP  =>0o6220
0o6206        JPL  [QBINC 0o17451]   ; found: build reply carrying the magic number
 ...
0o6217        JPL  [XLPLY 0o2454]    ; success (letter reply)
0o6220 SAA 2                         ; <== XRUNN = 2  (Unknown name)
0o6221 JPL  [XRPLY 0o2452]           ; error reply
```

`getMagic(name)` = XSGMG=71 "Get magic number from name". If `name` is not in
the CHNAM name table, `X==0` -> `SAA 2` -> XRUNN=2. This IS the "Unknown name"
condition, and it is exactly the getMagic handshake flagged in the older

### 4b. get-info-about-name (RSGIN, XSGIN=82) - same shape

`RSGIN` @0o6231:

```
0o6231 RSGIN  JPL  [CHNAM 0o20161]   ; look up name
0o6233        JXZ  =>0o6257          ; not found ->
 ...
0o6257 SAA 2                         ; XRUNN=2
0o6260 JPL  [XRPLY 0o2452]
```

### 4c. The lookup routine CHNAM (0o20161)
`CHNAM` is the single kernel primitive that searches the XROUT **name table**
and returns `X` = entry pointer or `X=0` on miss. Cells that call it:
`0o5737` (RSNAM area), `0o6223` (RSGMG), `0o6261` (RSGIN), `0o112575` (kernel).
Every XRUNN=2 in XROUT is a CHNAM miss immediately followed by `SAA 2; JPL XRPLY`.

---

## 5. What populates the name table (Task 3 cont.) - VERIFIED

Names enter the CHNAM table **only** through the kernel inserter **YNNAM
@0o17710**. Callers (all byte-verified to `JPL [YNNAM]`):

| service | code | handler | inserts name? | local-sys gate |
|---|---|---|---|---|
| XSNAM "give name to this port" | 66 | RSNAM @0o5433 | YES (0o5445) | XRNLS=27 @0o5452 |
| XSCRS "create service"          | 80 | RSCRS @0o5463 | YES (0o5507) | XRNLS=27 @0o5534 |
| XSDRN "define remote name"      | 73 | RSDRN @0o5620 | YES (0o5673) | XRNLS=27 @0o5706 |

`[V]` So **before any name can be created, a local system number must be defined**
(XSDLO=83 = DEFINE-LOCAL-SYSTEM); otherwise the create returns XRNLS=27.

`[V]` DEFINE-REMOTE-NAME (RSDRN) also has its own `SAA 2` @0o5716, after a second CHNAM at 0o5712. It needs
privilege (XRPRV=10), a valid system number (XRISY=11) and a local system number (XRNLS=27).

---

## 5. Addresses (XROUT and kernel together; L03, octal)

| item | addr / value |
|---|---|
| XROUT load base / span | 0o0 / 0o0-0o116006 (checksum OK) |
| KERNEL load base / span | 0o120000 / 0o120000-0o175776 (checksum OK) |
| dispatch table index | `RSTAB[0o2223 + service_code]` (runs at 0o2323, 0o2334) |
| RSNET (XSNET=85) | **0o13753** - error set {6,10,16,17,18,27,31,33,36,39}, NO `SAA 2` |
| RSNET error jump table | 0o14364-0o14407 |
| RSNET calls | CHMAG 0o20204, RCHEK 0o20036, QNFND 0o15141, QNSIN 0o14430 |
| RSGMG (getMagic XSGMG=71) | **0o6200**; `JPL CHNAM;JXZ;...SAA 2`@**0o6220**->XRPLY |
| RSGIN (get-info XSGIN=82) | 0o6231; `SAA 2`@0o6257->XRPLY |
| CHNAM (name-table lookup) | **0o20161** (X=entry or 0) |
| YNNAM (name-table insert) | **0o17710** |
| RSNAM/RSCRS/RSDRN (insert via YNNAM) | 0o5433 / 0o5463 / 0o5620 |
| local-system gate XRNLS=27 | RSNAM 0o5452, RSCRS 0o5534, RSDRN 0o5706, RSNET 0o14372 |
| XRPLY / XLPLY (reply routines) | 0o2452 / 0o2454 |
| XRUNN | 2 |

`tools/bpun_load.py` loads a BPUN file, checks its checksum, and returns the words with the load base.
