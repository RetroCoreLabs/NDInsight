# ND 211185 COSMOS TCP/IP Gateway B05 - what is in the 68000 firmware

This is a description of the program that runs on the Ethernet card when the ND-100 uses COSMOS TCP/IP Gateway B05.

- Image: `tcp-ser-all-banks-b05-68k.bin` (raw binary, big-endian 68000, base 0x00000000, length 0x80000). Where it comes from:
  [README-tcp-ser-b05-image.md](../../../../Installation/Communication/Ethernet/x/stripped/README-tcp-ser-b05-image.md)
- The COSMOS (ENCOS) firmware for the same card is `encos-ser-all-banks-68k.bin`, in the same folder.

**VERIFIED** means read in the bytes or the disassembly. **INFERRED** means concluded from them.

---

## 1. Symbol table

**VERIFIED.** The image holds the symbol table of ND's linker. 32 bytes per record:

| Offset | Size | Meaning |
|---|---|---|
| +0x00 | 4 | self/next pointer, increments by 0x20 |
| +0x04 | 1 | name length (1..12) |
| +0x05 | 1 | flag byte |
| +0x06 | 1 | kind: 0x02 = defined, 0xFF = marker/undefined |
| +0x07 | 1 | segment: 0x10 = CODE, 0x16 = DRAM/data, 0x11 = other |
| +0x08 | 4 | address, big-endian |
| +0x0C | 4 | zero |
| +0x10 | 12 | name, not NUL-terminated |

The address is at +0x08, 4 bytes later than in the ENCOS firmware.

Extent:

- `0x7C3A0` - `0x7FBA0`: 448 records, contiguous, 32-byte stride
- `0x7FBA0` - `0x7FBA8`: 8 stray bytes (`43 45 B0 01 83 5B 0A 00`); the records go on, 32-byte aligned, at 0x7FBA8. Why they are
  there is not known
- `0x7FBA8` - `0x7FD88`: 15 further records

**Total: 463 records.**

| Segment | Kind | Count |
|---|---|---|
| CODE (0x10) | defined | 317 |
| DRAM (0x16) | defined | 134 |
| DRAM (0x16) | marker | 5 |
| OTHER (0x11) | marker | 4 |
| CODE (0x10) | marker | 3 |

316 distinct CODE addresses (one address carries two names).

Some of them:

`PIOC_NUMBE` DRAM 0x64C, `ND100_CPU` DRAM 0x64E, `REALTIME` DRAM 0xFC2,
`BUFFER_STA` DRAM 0x12F4 (marker), `BUFFER_END` DRAM 0x1A00 (marker),
`END_PIOCOS` CODE 0x4660 (marker), `INTPROTECT` CODE 0x47F4, `STARTIO` CODE 0x4814,
`INITLANCE` CODE 0x4884, `STARTMA` CODE 0x5C46, `STOPMA` CODE 0x5C6E,
`RCVCOMPLET` CODE 0x602E, `XMTRINGAPP` CODE 0x6600, `INTLANCE` CODE 0x8198,
`LNMAINIT` CODE 0x7FBC, `AIPINIT` CODE 0xC942, `SENDARP` CODE 0xCF0E,
`ARPINPUT` CODE 0xD290, `TCPINCKSUM` CODE 0xF856, `TCPIPSEND` CODE 0xF8CE,
`INITTCPCB` CODE 0xFA48, `TCPINPUT` CODE 0x10AC8, `TCPPROCESS` CODE 0x13A82.

`BUFFER_STA`, `BUFFER_END` and `END_PIOCOS` are **marker** records (kind 0xFF), not defined symbols.

---

## 2. One address space: an address is an offset in the image

**VERIFIED.** The four 128 KB parts of the image are EPROM sizes, not separate programs. Every CODE symbol lies in **one contiguous
linked address space**, from `0x000047F4` (`INTPROTECT`) to `0x0002287A` (`MON2`). 267 of the symbols are below 0x20000, 50 in
0x20000-0x2287A, and none at or above 0x40000.

The addresses are **direct file offsets**. The prologue of an ND PLANC routine, `2F 0E 2C 56 2D 4F 00 08`, is at the address that the
symbol table names:

```
0x04814  STARTIO   2f 0e 2c 56 2d 4f 00 08 45 ee 00 14 2c 8a ...
0x0C942  AIPINIT   2f 0e 2c 56 2d 4f 00 08 45 ee 00 38 2c 8a ...
0x10AC8  TCPINPUT  2f 0e 2c 56 2d 4f 00 08 45 ee 00 70 2c 8a ...
```

AIP is at ~0xBA7C-0xEB00 and TCP at ~0xF38E-0x1BCxx.

The DRAM symbols are in the same address space. Of the 134 defined ones, none falls inside the code: 3 are below it (0x64C, 0x64E,
0xFC2), 74 in 0x22882-0x40000, and 57 at 0x40000 and above. The code reaches them at these numbers:

- `lea (0x24A86).l,A2` at 0x6D82 reaches the MA command jump table, whose 27 entries are all
  valid code pointers and whose length matches the bound byte at 0x24A84.
- `lea (0x3C4FE).l,A1` at 0xC764 reaches the 6-byte address that `AIPINIT` writes.
- `lea (0x3A372).l,A0` at 0xC718 reaches the RB free-list head.
- The low symbol `PIOC_NUMBE` 0x64C sits immediately below **0x650**, the
  pointer to the current process that the TRAP #2 dispatcher uses.

Some of them are zero in the image (`RCVRING` 0x24000, `POCSINTERN` 0x78CEC, the argument buffer at 0x3C4FE): they are filled while
the program runs.

**INFERRED:** 0x2287A-0x7C3A0 is data and read-only tables. Seen in that range: the port-name table at 0x24A5C, the AIP texts at
0x3CCB8-0x3D400, the message pool at 0x26EB4. Most of 0x40000-0x7C3A0 has not been looked at.

---

## 3. Interrupt vector table

**VERIFIED.** 0x00000-0x003FF is a fully filled 68000 vector table. The unused vectors point into a row of 2-byte stubs (0x1F24,
0x1F26, 0x1F28 ...), one each, so the stub tells which vector fired.

| Vector | Address | Value | Meaning |
|---|---|---|---|
| 0 | 0x000 | 0x000005C8 | initial SSP |
| 1 | 0x004 | 0x00001CFE | **initial PC - the firmware entry point** |
| 2 | 0x008 | 0x0000211C | bus error |
| 3 | 0x00C | 0x00002136 | address error |
| 4 | 0x010 | 0x00001F24 | illegal instruction (stub) |
| 5 | 0x014 | 0x00001F26 | divide by zero (stub) |
| 6 | 0x018 | 0x00001F28 | CHK (stub) |
| 7 | 0x01C | 0x00001F2A | TRAPV (stub) |
| 8 | 0x020 | 0x00001F2C | privilege violation (stub) |
| 9 | 0x024 | 0x00001E38 | trace - **real handler, not a stub** |
| 10 | 0x028 | 0x00001F30 | line-A (stub) |
| 11 | 0x02C | 0x00001F32 | line-F (stub) |
| 24 | 0x060 | 0x00001F4C | spurious (stub) |
| 25-29 | 0x064-0x074 | 0x1F4E..0x1F56 | autovector level 1-5 (stubs) |
| 30 | 0x078 | 0x00001B00 | **autovector level 6 - real handler** |
| 31 | 0x07C | 0x00001DD8 | **autovector level 7 - real handler** |
| 32 | 0x080 | 0x00003498 | TRAP #0 |
| 33 | 0x084 | 0x0000215C... (`00 00 21 60`) | TRAP #1 - fault reporter |
| **34** | **0x088** | **0x00003498** | **TRAP #2 - the PIOC-OS kernel entry** |
| 35 | 0x08C | 0x00002606 | TRAP #3 |
| 42 | 0x0A8 | 0x00001E00 | TRAP #10 - real handler |

TRAP #2 is the entry to PIOC-OS, the small operating system on the card. TRAP #0 points at the same dispatcher. See section 9.

---

## 4. The layers, and where their routines are

**PIOC-OS port and message layer**

| Name | Addr | What it does |
|---|---|---|
| `PORTCREATE` | 0x203C8 | create a port object |
| `PORTOPEN` | 0x2061A | open an existing port |
| `PORTCONNEC` | 0x206AC | connect to a named remote port |
| `PORTRECEIV` | 0x20702 | dequeue a message from a port |
| `PORTSEND` | 0x2081A | enqueue a message on a port (section 5) |
| `PONAREGIST` | 0x20ACC | register a port under a name |
| `PONALOOKUP` | 0x20C08 | look a port up by name |
| `POMSGETMES` | 0x20D2A | allocate a message buffer (section 5) |
| `POMSRELEAS` | 0x20DFA | release a message buffer back to the pool |
| `POMSREAD` / `POMSWRITE` | 0x20F9A / 0x2101E | read/write message buffer payload |
| `POWAITFORL` | 0x20316 | block waiting for a lock (event mask argument) |
| `POLKLOCK` / `POLKUNLOCK` | 0x1FFD8 / 0x200A2 | lock primitives |
| `PIOCOS` | 0x200BE | PIOC-OS module init |

**LANCE / media-access driver**

`INITLANCE` 0x4884, `STARTMA` 0x5C46, `STOPMA` 0x5C6E, `HARDWAREER` 0x5CC2,
`RCVRINGAPP` 0x5EE6, `RCVCOMPLET` 0x602E, `XMTRINGAPP` 0x6600, `XMTCOMPLET` 0x68A8,
`INTLANCE` 0x8198, `LNMAINIT` 0x7FBC, `WATCHDOGDE` 0x5E4C, `REINITRING` 0x5AB8.

The same names are in the ENCOS firmware, so its description of the LANCE rings and of the `LNMASTATIS` statistics should fit here too
(**INFERRED**).

**AIP - ARPA Internet Protocol layer**

`AIPINIT` 0xC942, `SENDARP` 0xCF0E, `ROUTE` 0xD154, `ARPINPUT` 0xD290, `SNPSEND` 0xD6EE,
`FRAGMENTAN` 0xD732, `LOCALDELIV` 0xD976, `NETSEND` 0xDAA0, `REASSEMBLY` 0xDC1A,
`REMOTEDELI` 0xDF46, `NETDELIVER` 0xE494, `SNPDELIVER` 0xBA7C, `SNPRESPONS` 0xBFCE.

**TCP**

`TCPINIT` 0x138EE, `TCPPROCESS` 0x13A82, `MAINLOOP` 0x134B0, `TCPINPUT` 0x10AC8,
`TCPINCKSUM` 0xF856, `TCPIPSEND` 0xF8CE, `INITTCPCB` 0xFA48, `TCPSNDTCP` 0x18F5E,
`TCPRCVTCP` 0x19F7E, `TCPRESPOND` 0x188C8, `TCPTIMERS` 0x1B7D8, `TCPCLOSE` 0x18F24,
`UDPINPUT` 0x13484, `UDPOUTPUT` 0x1346E, plus a complete TCP state-machine family
(`TCPLICLS`, `TCPSYCLS`, `TCPCLOPN`, `TCPCL2CLW`, `TCPCLRWT`, `TCPFW1SYR`, `TCPSSSYN`,
`TCPSSSND`, `TCPSSRCV`, `TCPCLNSY`, `TCPCLSYN`, `TCPCLACT`, `TCPCLERR`) and a
per-state network-receive family (`TCPSYSNETR`, `TCPCL1NETR`, `TCPCL2NETR`, `TCPFW1NETR`,
`TCPSYRNETR`, `TCPESNETR`, `TCPFW2NETR`, `TCPCWNETR`, `TCPRWNETR`).

**Socket-like layer and XMSG client**

- `SKP*` / `SKU*` (0x1BC9A-0x1E7xx):

  `SKPOPENPOR`, `SKPHOMEPOR`, `SKPGETMESS`, `SKPSEND`, `SKPRECEIVE`, `SKPREAD`,
  `SKPWRITE`, `SKPWAIT`, `SKPSCHEDUL`, `SKPCANCEL`, `SKPREMOTEA`, `SKUPROCESS`,
  `SKURECEIVE`, `SKUCONVERT`, `SKUXMSGMUL`.

- `XMSG*` / `XMP*` (0x1E19C-0x1FC26): **an XMSG client inside the card**.
  `XMSGWRITE`, `XMSGREAD`, `XMSGSEND`, then a family of four-letter XMSG primitives -
  `XMPOPNM`, `XMPROUT`, `XMPFOPN`, `XMPFCLS`, `XMPFGET`, `XMPFREL`, `XMPFREA`, `XMPFWRI`,
  `XMPFSND`, `XMPFRCV`, `XMPFRRE`, `XMPFPST`, `XMPFMST`, `XMPFSCM`, `XMPFPRV`, `XMPFDMM`,
  `XMPFALM`, `XMPFM2P`, `XMPCONF`, `XMPFGSM`, `XMPBINI`, `XMPBRDY`, `XMPBAST`, `XMPXETS`,
  `XMPXRTS`, `XMPBLENGTH`.

  `SKUXMSGMUL` joins the socket layer to XMSG. What the 18 primitives that ENCOS does not have do was not read (section 10).

**PLANC leaf runtime** (one copy only in this image, 0x21146-0x226E8): `PLANC_IMU` 0x22518,
`PLANC_IDV` 0x2255E, `PLANC_APPD` 0x22618, `PLANC_REMV` 0x22632, `PLANC_XRET` 0x226DA,
`#ERET` 0x226C8, `#PRERR` 0x226E8, plus `#NEW`, `#DISPOSE`, `#MOVE`, `#ENTR`, `#LEAV`.
Note this **differs from ENCOS**, which had three copies of the leaf runtime.
`MON0`/`MON1`/`MON2`/`MON64`/`MON65` at 0x22820-0x2287A close the image.

(`#` in front of a name is written here as `PLANC_` in some places.)

---

## 5. The port and message system

**VERIFIED** from `PORTSEND` (0x2081A) and `POMSGETMES` (0x20D2A).

### Port object layout

| Offset | Size | Field |
|---|---|---|
| +0x04 | word | **magic 0xAAAA**, validated on entry to every port operation |
| +0x06 | byte | spinlock, taken with `TAS` |
| +0x0A | byte | port type. **2 = bounded ring port**; other values = linked-list port |
| +0x12 | word | producer / write index (ring ports) |
| +0x14 | word | consumer / read index (ring ports) |
| +0x16 | 64 x long | the message-slot ring |

**Ring slot encoding:** each slot is one longword holding the message-buffer pointer with
**bit 31 as the occupied flag**. `btst #31` tests it, `bset #31` marks the slot full. The
index is advanced as `(idx + 1) AND 0x3F`, so the ring is exactly **64 entries**.

Lock contention calls `POWAITFORL` (0x20316) with mask `0x40000000` and then retries the
`TAS`, so this is a spin-with-blocking-wait, not a bare spinlock.

### Message buffer header - this is the "RB" candidate

| Offset | Size | Field |
|---|---|---|
| +0x00 | long | free-list link. Cleared on send; used as the `#REMV` link (D0 = 0) on allocate |
| +0x08 | long | reply-to / answer port |
| +0x0C | long | home (owner) port, stamped in at allocation time |
| +0x14 | word | buffer capacity |
| +0x18 | word | actual data length |

### PORTSEND parameters

PLANC-MC puts the first "further" parameter at +0x14 off A6:

| Slot | Type | Meaning |
|---|---|---|
| (0x14,A6) | long | reply-to port. If 0, defaults to the message's own home port |
| (0x18,A6) | long | destination selector. **0** -> use msg+0x0C (home port); **-1** -> use msg+0x08 (reply port); otherwise it is the destination port address itself |
| (0x1C,A6) | long | pointer to the message buffer |
| (0x20,A6) | word | data length; must be <= msg+0x14 or the call fails |

That 0 / -1 / explicit-address convention is the send-to-home / send-back-to-sender /
send-to-named-port idiom, and it is what makes request-response over these ports work
without the caller tracking who sent what.

### The message pool

The pool is at absolute address **0x00026EB4**. It has the same header as a port (magic 0xAAAA at +4, TAS lock at +6). At +0x12 it
holds the head of a **size-class list**:

| Offset | Field |
|---|---|
| +0x00 | next size class |
| +0x0E | buffer size this class provides (long) |
| +0x12 | head of this class's free list |

`POMSGETMES` walks the classes and takes the first whose size is **strictly greater** than
the requested size, pops a buffer with `#REMV`, zeroes buffer+0x00 and writes the caller's
home port into buffer+0x0C. The lock is released on every exit path including failure.

### Error code family

`0x49xx` is the PIOC-OS port-system error family. Confirmed values:

| Code | Meaning |
|---|---|
| 0x4953 | bad port or bad pool - magic word at +4 was not 0xAAAA |
| 0x4956 | no message buffer available in any size class |
| 0x495C | destination port ring full (slot bit 31 already set) |
| 0x495D | length argument exceeds the message buffer capacity |

### The AIP port names

**VERIFIED.** At file offset **0x24A5C** there is a concatenated fixed-length name table
with no separators:

```
ENMA  LNMASPcommand  LNMASPdata  LNLLSPcommand  LNLLSPdata
```

`ENMA` is the media-access service; the rest are the sub-process ports. The symbol table
independently carries `LNMASPCOMM`, `LNMASPDATA`, `LNLLSPCOMM` as DRAM symbols, which
confirms the slicing.

The AIP progress texts are at **0x3CCB8**:

```
Command port created.$Data port created.$Transmit port created.
LNMASPcommand$Connected to MA command port
LNMASPdata$Connected to MA data port
$AIP: collecting response RBs from transmit SP
$AIP: sending data RB no more responses.
$AIP: sending transmit RB no more responses.
$AIP: attaching to media-access
$AIP: FATAL PORT SYSTEM ERROR
$AIP: FATAL RB ERROR
$AIP: no more xmit messages
$AIP: AIPbad NUMBER of buffers in response RB
```

`$` is the PLANC text separator. What travels over the ports is called an "RB", a request block (section 8).

At 0x3CF58 are the media-access control texts, among them **`set DIX mode OK`**, `BAD value`, `MEDIA-ACCESS STOPPED` and
`MEDIA-ACCESS RESTARTING`.

---

## 6. How PLANC code looks in this image

**VERIFIED**, and as described in the [ghidra-planc README](../../../../tools/ghidra-planc/README.md):

- Prologue `2F 0E 2C 56 2D 4F 00 08 4? EE 00 NN 2C 8A` at every routine entry.
- Epilogue `2C 5F 24 5F 4E EA 00 02` - `jmp (2,A2)`, the **skip return**. It IS the return.
- `ON ROUTINEERROR` compiled as a `bra.b` over an inline handler placed between prologue
  and body. `AIPINIT` at 0xC942 does exactly this: `bra.b 0xC9A4` jumping over the handler
  at 0xC952.

- After a call there is an error slot. AIP uses a pair of 2-byte branches instead of `4E D5` (`jmp (A5)`):

```
  bsr.w   TARGET
  bra.b   L_err     ; 60 02 - the ERROR slot, taken only on error return
  bra.b   L_ok      ; 60 04 - the SUCCESS path (return lands here, at retaddr+2)
L_err:
  bsr.w   LocalErrorHandler
L_ok:
```

  The skip return lands on the *second* branch.

- `jmp (A5)` appears as the error unwind (e.g. at 0x20D72 inside `POMSGETMES`).

Of the 316 distinct CODE addresses, 299 begin with the PLANC prologue `2F0E 2C56 2D4F 0008`. The 17 others:

| Symbol | Addr | First bytes | What it is |
|---|---|---|---|
| `INTPROTECT` | 0x047F4 | `48e7 8000 4280` | hand-written; `movem.l D0,-(SP)` |
| `INTLANCE` | 0x08198 | `4e56 ffec 2e8e` | `link A6,#-0x14` - a **NATIVE** PLANC routine (A6/A7 coincide at entry, ND-820026.1 Figure 9). This is the LANCE ISR, and per the toolkit README a NATIVE entry is compiled PLANC, not hand-written assembler |
| `POMNPROCES` | 0x09BB2 | `204f 2c7c 0002 4c6c 4fee` | **process entry point** - `movea.l A7,A0 ; movea.l #imm,A6 ; lea (d,A6),A7`. Builds its own stack; no caller ever returns into it |
| `AUTO_START` | 0x09EA0 | `204f 2c7c 0002 63f4` | process entry point |
| `TCPPROCESS` | 0x13A82 | `204f 2c7c 0003 dcf8` | process entry point |
| `#IMU` `#INSE` `#APPD` `#REMV` `#INIT` `#ENTR` `#LEAV` `#ERET` `#XRET` `#PRERR` | 0x22518-0x226E8 | various | the hand-written PLANC leaf runtime, exactly as the toolkit README describes. **Do not apply `__planc` to these.** |
| `MON65` / `#QUIT` | 0x2283E / 0x22842 | `4eba ff82` / `7000 4e42` | monitor-call stubs - see section 9 |

---

## 8. The AIP request block

**VERIFIED**, except where marked.

`MACMDPORTH` serves the `LNMASPcommand` port. Its first act is:

```
move.l  (0x10,A0),(0x18,A6)    ; msg+0x10 -> the RB body pointer
```

So the RB is not the message; it hangs off the message at msg+0x10.

### RB header

| Offset | Size | Field |
|---|---|---|
| +0x00 | word | **TYPE in bits 15..10**; bits 9..0 preserved |
| +0x02 | word | **STATUS**, signed |
| +0x06 | long | (AIP side) free-list linkage pointer |
| +0x08 | - | **argument / result area**, command specific |

The opcode is taken out with:

```
move.b  (A1),D0b        ; RB[0], the high byte of the type word
lsr.w   #2,D0w
and.l   #0x3F,D0        ; opcode = (RB[0] >> 2) & 0x3F
```

and every handler ends by writing its reply type into the same word:

```
andi.w  #0x03FF,(A0)          ; keep the low 10 bits
ori.w   #(type << 10),(A0)
```

**Request types are even, and the response type is request + 1.** Every media-access handler's stamp is its table index + 1. The reply
is written into the same RB, in place. The 13 odd entries of the command table all point at the reject stub 0x727C.

### Status codes

| Value | Meaning |
|---|---|
| 0 | OK |
| -9 (0xFFF7) | the command does not fit the present state (see the table of tests below) |
| -10 (0xFFF6) | not attached |
| -16 (0xFFF0) | no active user |
| -17 (0xFFEF) | still in use |
| -18 (0xFFEE) | bad value - the argument was refused |
| -20 (0xFFEC) | no free entry in the multicast pool (command 12) |

The AIP texts for them are `OK`, `BAD - MEDIA-ACCESS STOPPED`, `MEDIA-ACCESS RESTARTING` and `BAD value`.

### The command set

The table is at **0x24A86**, 27 entries, with the highest index at **0x24A84 = 0x1A**. The bounds check is at 0x6D76.

| op | RB[0] | handler | reply type | command |
|---|---|---|---|---|
| 0 | 0x00 | 0x6D8E | 1 | attach |
| 2 | 0x08 | 0x6DF8 | 3 | statistics |
| 4 | 0x10 | 0x6E3C | 5 | change address |
| 6 | 0x18 | 0x6E8C | 7 | start |
| 8 | 0x20 | 0x6F46 | 9 | stop |
| 10 | 0x28 | 0x6FAC | 11 | activate group address |
| 12 | 0x30 | 0x7096 | 13 | **add multicast address** |
| 14 | 0x38 | 0x7162 | 15 | **remove multicast address** |
| 22 | 0x58 | 0x71EA | 23 | not known; reads a data descriptor (below) |
| 24 | 0x60 | 0x6FF2 | 25 | DIX detach (**INFERRED**) |
| 26 | 0x68 | 0x7050 | 27 | activate group address, for DIX users (**INFERRED**) |

Opcodes 16, 18, 20 and every odd opcode are not implemented here. AIP sends type 24 from 0xC5F6 and type 18 from 0xC500; type 18 must
then be served by another port.

The handlers, reply types and bounds are verified. The names of 0-10 are **INFERRED** from the order of the AIP texts at 0x3CCB8, which
name eight replies: attach, statistics, change address, start, stop, "acitvate group address" [sic], set DIX mode, DIX attach. The order
is not safe: by it, 12 would be "set DIX mode" and 14 "DIX attach", and their code does something else. For `change address`, `start`
and `stop` the tests the handlers make fit the names.

What each handler tests first:

| op | test | status if it fails |
|---|---|---|
| 0 | global 0x2487A, then `LNMAIOACTI` | -10 |
| 2 | `LNMAIOACTI` not zero, then attached | -9, then -10 |
| 4 | `LNMAIOACTI` zero: the address cannot be changed while running | -9 |
| 6 | `LNMAIOACTI` zero: fails if already started | -9 |
| 8 | `ACTIVEDIXU`, `ACTIVEMAUS` and `QACTIVELLU` all clear | -17 |
| 10 | `ACTIVEMAUS` | -16 |
| 12 | RB[8] bit 0 is 1 | -18 / -20 / -16 |
| 14 | RB[8] bit 0 is 1 | -18 |
| 24 | `ACTIVEMAUS` then `ACTIVEDIXU` | -17 |
| 26 | `ACTIVEDIXU` | -16 |

`ACTIVEMAUS` is at 0x2493E, `ACTIVEDIXU` at 0x24942 and `LNMAIOACTI` ("MA I/O active") at 0x24860. The code of 26 is that of 10 with
`ACTIVEDIXU` instead of `ACTIVEMAUS`.

### Commands 12 and 14: a multicast address

The argument is a 6-byte Ethernet address at RB+0x08. Bit 0 of its first byte must be 1. That is the group bit of an Ethernet address,
so only a multicast address is taken. AIP sends `FF FF FF FF FF FF`, the broadcast address: `AIPINIT` (0xC942) writes it at
0xC9E0-0xCA22, and the builder at **0xC6FE** copies it into the RB:

```
movea.l (0x18,A6),A0            ; A0 = the RB
andi.w  #0x03FF,(A0)
ori.w   #0x3000,(A0)            ; type 12 = add multicast address
lea     (0x3C4FE).l,A1          ; the 6-byte address
lea     (0x8,A0),A2             ; dest = RB+0x08
move.w  (A1)+,(A2)+             ; 2 bytes
move.l  (A1)+,(A2)+             ; 4 bytes  -> 6 bytes total
```

The handler looks the address up in a list, adds it, and if the media access is running calls `STOPMA` (0x5C6E) and `STARTMA` (0x5C46),
which gives the LANCE its new filter. The steps are in
[NDIX-XMSG-VS-SINTRAN-ETHII-CROSSCHECK-FINDINGS-2026-08-08.md](../NDIX-XMSG-VS-SINTRAN-ETHII-CROSSCHECK-FINDINGS-2026-08-08.md), section 4b.

### Command 22

```
0x71EA:  movea.l (0x18,A6),A1        ; RB
         lea     (0x0A,A1),A0        ; *** RB+0x0A, not RB+0x08 ***
         movea.l ...,A2
         move.w  (A2),D0w
         btst    #15,D0
         beq     ...
         move.w  (2,A2),D1w
         andi.l  #0x0000FFFF,D1
         add.l   A1,D1               ; RB base + 16-bit offset -> pointer
```

It reads a **descriptor at RB+0x0A** whose bit 15 is a valid flag and whose next word is a **16-bit offset from the start of the RB**.
So its argument does not begin at RB+0x08 as in the other commands. **INFERRED:** it carries data.

### The data ports

`MADATAPORT` (0x7298), `LLCMDPORTH` (0x75B8) and `LLDATAPORT` (0x7B78) were not read. Frame buffers are handed over there, so the layout
of an RB on a data port is not known.

---

## 9. TRAP #2: calls to PIOC-OS

**VERIFIED.** `D0` = function code, `A0` = argument block, `trap #2`. ND's own `MON1` stub at 0x22846:

```
lea    (0x14,A6),A0        ; A0 = argument block
move.w #1,D0w              ; D0 = function code
trap   #2
tst.w  D0 / beq +2 / jmp (A5)    ; nonzero D0 = error -> PLANC unwind
```

`MON0` (also named `#QUIT`) at 0x22842 is `moveq #0,D0 ; trap #2`. So the `MONn` symbols are calls to **PIOC-OS**, not SINTRAN monitor
calls.

The dispatcher is at 0x3498. `D0 == 0x09` goes to 0x25B0 and `D0 == 0x1B` to 0x25C4 before the table is used. It saves the registers with
`movem.l D0-D7/A0-A6,(0x30,A0)` in the descriptor of the current process, whose address is at **0x650** (saved D0 at +0x30, saved A0 at
+0x50). The kernel stack is `0x666 + 0x3FE`. The PLANC frame is made by `jsr 0x4456`; the 8 bytes at 0x34FE are its descriptor, not
code. Then `0 <= code <= 0x1A` is tested, and the table at **0x0C6A**, **27 entries**, is used.

**The numbers are those of ENCOS.** 0x0C68-0x0CE7 is identical in both images:

```
0c68  4f 31 00 00 2e 72 00 00  2d ec 00 00 2d 94 00 00
0c78  2e 98 00 00 30 46 00 00  30 f2 00 00 31 76 00 00
...
0cc8  1f 08 00 00 40 3a 00 00  33 48 00 00 31 50 00 00
```

The fixed addresses above are identical too. Both images hold the same PIOC-OS, so the function codes of ENCOS (0x00 resolve current
process ... 0x1A terminate) apply here.

---

## 10. The XMSG client on the card

`XMSGWRITE` 0x1E19C, `XMSGREAD` 0x1E220, `XMSGSEND` 0x1E2C8, `SKUXMSGMUL` 0x1DFC4, and 26 `XMP*` primitives at 0x1ED04-0x1FC26.

The eight primitives of ENCOS are all here: `XMPFOPN`, `XMPFGET`, `XMPFWRI`, `XMPFSND`, `XMPFRCV`, `XMPFREA`, `XMPFREL`, `XMPFRRE`. The
list of PIOC-OS modules at 0x05CC names **`LOC-XMSG`** (dated `APRIL 21, 1986`, string at 0x0634), the same module that ENCOS has.

This image adds 18 primitives beyond the ENCOS eight: `XMPOPNM`, `XMPROUT`, `XMPFCLS`,
`XMPFPST`, `XMPFMST`, `XMPFSCM`, `XMPFPRV`, `XMPFDMM`, `XMPFALM`, `XMPFM2P`, `XMPCONF`,
`XMPFGSM`, `XMPBINI`, `XMPBRDY`, `XMPBAST`, `XMPXETS`, `XMPXRTS`, `XMPBLENGTH`.

Their bodies were not read.

**There is no XMSG service name in the image.** `XM-`, `ENNS` and `*XM` have no hits. `XMSG` has 5, all in the list of modules and the
symbol table. ENCOS, on the other hand, registers `*XM-ENNS0`. This card uses another kind of name (section 12.6).

**Ten names occur twice in DRAM:** `POCSINTERN`, `FROMTCPTOA`, `FROMAIPTOT`, `MYAIPEVMAS`, `NOTAIPEVMA` at 0x78AFC.. and 0x78CEC..;
`TCPPORTNAM`, `MYPENDINGE`, `LOCKEDBYAL`, `LOCKIDLETI`, `TCPMBSTATU` at 0x7B91A.. and 0x7BB0A..; also `STATICSKST` at 0x78FCA and 0x791BA.
The distances inside each group are the same, as in two copies of one structure. What the two copies are is not known. The second
`TCPPORTNAM` (0x7BB0A) is referred to only by the symbol table, the first from three places in the code.

---

## 12. More about the code

### 12.2 Two frame layouts in one image

**VERIFIED.** The first parameter of a PLANC routine is at 0x12 in one part of the image and at 0x14 in the other. It depends on the
width of ERRCODE at +0x10:

| Pattern | Meaning | Sites | Address range |
|---|---|---|---|
| `move.w D0w,(0x10,A6)` (`3d400010`) | **16-bit** ERRCODE | 4 | **0x023E0 - 0x03516** |
| `move.l D0,(0x10,A6)` (`2d400010`) | **32-bit** ERRCODE | 49 | **0x07E9E - 0x2082E** |

- **PIOC-OS (~0x23E0-0x3516): ERRCODE is 16 bits, the first parameter is at `(0x12,A6)`.** For example the routine at `0x28E6`:

```
0x28E6:  jsr 0x4492 ; dc.l 0x1E        (frame allocator, skip 4, inline frame size)
0x28FC:  lea (0x12,A6),A0              <-- first parameter
0x2900:  movea.l (0x4,A6),A2
```

  The callers that write into `(0x4,A6)` put their first argument at +0x12: **0x27E8, 0x285E, 0x2ED2, 0x31E8** (offsets 0x12, 0x16, 0x1A,
  0x1E) and **0x32AA, 0x32EE**.
- **The rest (0x7E9E upward: LANCE driver, AIP, TCP, SKP, XMSG, the port library): ERRCODE is 32 bits, the first parameter is at
  `(0x14,A6)`.** `PORTSEND` (0x2081A) reads its four parameters at `(0x14,A6)`, `(0x18,A6)`, `(0x1C,A6)`, `(0x20,A6)`, and its handler at
  0x2082E does `move.l D0,(0x10,A6)`.

**Why (INFERRED):** ERRCODE is one PLANC *word*, and ND-60.117.5 Appendix C says that from version F of MC68000 PLANC a word is 4 bytes
where it was 2. PIOC-OS is from April 1986 and would have been compiled before that, the TCP/IP program after it.

To tell which layout a routine has, read its `ON ROUTINEERROR` prologue: `move.w` at (0x10,A6) means 0x12, `move.l` means 0x14.

### 12.3 Calls that do not return

Nine calls in the `SKP*` layer go to 0x1BCAE, 0x1BCF2, 0x1CEA8, 0x1D320 and 0x1DACE. These are `ON ROUTINEERROR` handlers inside a
routine, each with a `bra.b` in front that jumps over it. From `SKPINIT` (0x1BC9A):

```
0x1BCA8:  move.l D0,(0x34,A6)
0x1BCAC:  bra.b  0x1BCC8            ; jump OVER the handler
0x1BCAE:  move.l (SP)+,(0x6a,A6)    ; <-- HANDLER. Pops the return address into the frame
0x1BCB2:  move.l D0,(0x10,A6)       ; ERRCODE (32-bit -> this module uses 0x14 params)
0x1BCB6:  move.l (0x4a,A6),D0
0x1BCBA:  movea.l (SP)+,A6 ; movea.l (SP)+,A2 ; jmp (2,A2)    ; skip return
0x1BCC2:  movea.l (0x6a,A6),A0 ; jmp (A0)                     ; resume via stashed link
```

The first instruction takes the return address of the `bsr` off the stack. The end of the handler returns to the caller's caller, or goes
on through the stored link at 0x1BCC2, so the call never comes back to the instruction after it.

### 12.4 Three pieces of code behind a return

| Address | Preceded by | Bytes | Decoded |
|---|---|---|---|
| 0x0CF88 | epilogue at 0xCF80 | `20 6E 00 32 4E D0` | `movea.l (0x32,A6),A0 ; jmp (A0)` |
| 0x1C650 | epilogue at 0x1C648 | `20 6E 00 38 4E D0` | `movea.l (0x38,A6),A0 ; jmp (A0)` |
| 0x1C8B4 | epilogue at 0x1C8AC | `20 6E 00 50 4E D0` | `movea.l (0x50,A6),A0 ; jmp (A0)` |

They are the end of an `ON ROUTINEERROR` handler, reached only by a branch from inside it. They look like data, and are not.

### 12.6 The card's port name is `*TCP`

**VERIFIED.** At **0x7B90A** are four ASCII bytes, **`*TCP`** (`2A 54 43 50`), and at **0x7B90E** a 12-byte PLANC array descriptor for
them:

```
+0x00  long  virtualOrigo = 0x0007B90A
+0x04  long  lowerLimit   = 0
+0x08  long  upperLimit   = 3          -> 4 characters
```

`TCPNETINIT` (0x1422A) copies the descriptor into `TCPPORTNAM` at **0x1441A**:

```
lea     (0x0007B90E).l,A0
lea     (0x0007B91A).l,A1        ; TCPPORTNAM_A
move.l  (A0)+,(A1)+
move.l  (A0)+,(A1)+
move.l  (A0)+,(A1)+
```

It is read back at 0x11D4C-0x11D52. The descriptor is also used at 0x143C2.

Four characters is the width of a PIOC-OS port name (`RTC `, `FREE` and `PRO1` in the ENCOS firmware), so `*TCP` is a **PIOC-OS port
name, not an XMSG service name**.

PIOC-OS has ports and a message pool for the ND-100 side: `PO100PORTS` (0x2692C), `PORT100POO` (0x26946), `PO100MSGTY` (0x26ECE),
`POMS100POO` (0x26F02), `POMS100BUF` (0x27C36) and `POSKRG100T` (0x24BC4).

**The card registers the name `*TCP`; the ND-100 looks it up.** The path in the firmware is `TCPNETINIT` ->
`SKPOPENPOR` -> `PORTOPEN` -> `PORTCREATE` -> `PONAREGIST` (0x20ACC). `PORTCREATE` puts port type 2 in
`PO100PORTS`, the pool the ND-100 can reach; types 0 and 1 go to `POPIOCPORT`, on the card only.

The format of the messages on the port `*TCP`, seen from the ND-100, was not decoded here.

---

## 13. Not known

- What command 22 carries.
- The names of commands 0, 2, 10, 24 and 26 are concluded, not read.
- The layout of an RB on the data ports.
- The five longwords before the port-name table, at 0x24A4C (0x492A, 0x4900, 0x492A, 0x491A, 0x492A). They are in the range of the port
  system's error codes.
- `PORTRECEIV` (0x20702) was not read, so that the reader uses the index at port+0x14 is concluded from the writer's side.
- `TCPINCKSUM` (0xF856), `SENDARP` (0xCF0E) and `ARPINPUT` (0xD290) were not read.

---

## 15. Related documents

- [ENCOS firmware symbol table](../../../../Installation/Communication/Ethernet/x/stripped/docs/ENCOS-FIRMWARE-SYMBOL-TABLE-2026-07-26.md)
- [PLANC-MC 68K frame facts](../../../../tools/ghidra-planc/PLANC-MC-68K-FRAME-FACTS-MANUAL-SOURCED.md)
- [ghidra-planc toolkit README](../../../../tools/ghidra-planc/README.md)
- [Ethernet Basic Software Programmer Guide](../../../../Reference-Manuals/ND-60.197.01%20EN%20Ethernet%20Basic%20Software%20Programmer%20Guide.md)
