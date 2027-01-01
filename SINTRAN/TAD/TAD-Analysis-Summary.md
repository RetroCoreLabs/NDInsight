# TAD protocol - a short overview

TAD (Terminal Access Device) is how SINTRAN III gives a terminal session to a user on another system. This page tells in
short how the protocol works: the message layout, the buffers, the connection, break and echo, flow control and
errors. It is read from the SINTRAN L sources `MP-P2-TAD.NPL` (the driver) and `RP-P2-TAD.NPL` (the routines) in
`SINTRAN/NPL-SOURCE/NPL/`. Line numbers below are in those files.

Numbers in NPL source are octal. Where a size comes from the source, both forms are given.

The details are in:

- [TAD-Protocol-Analysis.md](TAD-Protocol-Analysis.md) - message types, entry points, datafields, flag bits
- [TAD-Message-Formats.md](TAD-Message-Formats.md) - each message byte by byte, with the codes and captured frames
- [TAD-Protocol-Flows.md](TAD-Protocol-Flows.md) - diagrams of connection, data, buffers, escape, errors, disconnect
- [TADADM-CARVE.md](TADADM-CARVE.md) - the program that accepts a connection and picks the TAD

---

## 1. Message layout

A message has a fixed header and up to 255 bytes of data, and always starts on an even byte:

```
┌──────────┬────────────┬────────────┬─────────────┐
│ Pad (0-1)│ Type (1)   │ Count (1)  │ Data (0-255)│
└──────────┴────────────┴────────────┴─────────────┘
```

- A pad byte (0x00) is put in if the message would start on an odd byte (`WRMHEAD`, `RP-P2-TAD.NPL` line 162-178; `TDBTPT BIT "0"`).
- The type is a one-byte number. Names such as `7BDAT` are SINTRAN symbols for it (`7BDAT` = 1, `7RFI` = 2, `7REJE` = 376B = 0xFE).
- The count is the size of the data only, not the header.

## 2. TAD on top of XMSG

TAD uses XMSG for its ports and buffers:

- `XFOPN` - open port
- `XFALM` - allocate message space
- `XFGET` - get buffer
- `XFSCM` - set current buffer
- `XFSND` - send buffer
- `XFRCV` - receive buffer
- `XFREL` - release buffer
- `XFDCT` - disconnect port
- `XFWHD` - write header
- `XFRHD` - read header
- `XFPST` - port status
- `XFWDF` - wake driver function

A buffer goes round like this: `INIBDR` allocates the pool; a buffer is taken from the pool (`MGETPOOL`), filled with messages
(`CREMES`, `BYTPUT`), sent (`XFSND`), and put back (`MPUTPOOL`). The free buffers are a chain from `POOLLI`. The number of buffers
is the datafield word `NOBUFF` and their size `FBSIZ` (a SINTRAN M system had `NOBUFF` 3 and `FBSIZ` 410B).

## 3. Two priorities

**High priority** messages are received at once into `TMPBUF` and handled before the driver returns:

- Escape signals (7ESCA, 7RLOC)
- Connection control (7DCON)
- Responses (7CERS, 7RECO, 7ISRS, 7ERRS, 7TREP)
- Nowait restart (7NWRE)

**Normal priority** messages are received only when the input buffer is empty (`BUFFID=0`) and are taken in order:

- Data (7BDAT)
- Configuration (7TMOD, 7TTYP, 7DESC, 78MOD, 7OPSV)
- Dummy (7DUMM)

**Source:** `MP-P2-TAD.NPL:445-496`

## 4. Setting up a connection

1. **`INIBDR`** (line 382): open an XMSG port if there is none, allocate message space, get `NOBUFF` buffers into the pool.
2. **`INISND`** (line 398): take a buffer, write the header of a dummy message (7DUMM), send it to the partner, and ask XMSG to
   wake `BDRINP` when a buffer arrives.
3. **Configuration:** the other side sends 7TMOD, 7TTYP, 7DESC and 7OPSV; the settings are put in the datafield.

Before this, TADADM has accepted the connection and picked the TAD ([TADADM-CARVE.md](TADADM-CARVE.md)).

## 5. Break and echo tables

With break or echo strategy 7 a table of characters goes with the message. It is 8 words, one bit per character 0x00-0x7F (128 bits); a
bit that is set makes the character a break (or echo) character.

`CBRECTA` copies 8 words and moves the byte pointer 20 octal = 16 bytes. So 7BMMX has 3 bytes of data without a table and 23 octal = 19
with one; 7ECKM has 1, or 21 octal = 17.

The tables are kept in `PBRK7` (input datafield) and `PECH7` (output datafield).

**Source:** `RP-P2-TAD.NPL:717-727` (CBRECTA), `766-795` (BDBREA)

## 6. Nowait mode

`ISTATE` holds the state of the calls that do not wait:

- `0` = normal, the program waits
- `<0` = nowait mode
- `2` = waiting to do the monitor call again

Messages: `7NOWT` with status 0 = success, `7TNOW` with the error = failure, `7NWRE` = start again. Bit 17 (octal) of the status
marks a break character.

**Source:** `RP-P2-TAD.NPL:1088-1102` (NOWTSTA)

## 7. Ready for input (7RFI): flow control

The receiver asks for data. 7RFI is sent when a program reads from an empty buffer, when a data message is rejected, and for
nowait input.

1. If there is room in the output buffer, or a buffer in the pool, 7RFI is put in it and sent.
2. If not, the input buffer is moved to the output side and used for it.
3. If there is no buffer at all, `5WRQI` is set in `DFLAG` and the driver sends 7RFI when a buffer comes free.
4. `5RQI` in `DFLAG` marks that 7RFI is sent.

The other side answers with 7BDAT.

**Source:** `RP-P2-TAD.NPL:1115-1147` (SNDRFI)

## 8. Escape

`7ESCA` says that the escape character was typed, `7RLOC` is remote/local (NORD-NET).

- Escape is enabled when bit `5IESC` in `DFLAG` is **clear** (`MP-P2-TAD.NPL:603`). Then the character is taken from `CESCP`, the escape
  handler is called, and `7CERS` is sent as the answer.
- When escape is disabled, `7CERS` is sent with the disabled answer.
- While an escape is delayed, `5ESCLOFF` is set in `FLAGB` and input is held back until the escape is handled.

**Source:** `MP-P2-TAD.NPL:602-625`, `RP-P2-TAD.NPL:514-528`

## 9. Errors

- A message with a wrong size (A=3) or an unknown type is answered with `7REJE`, which carries the rejected type. If it was a data message, `7RFI`
  is sent too (`RP-P2-TAD.NPL:1161-1201`, SNDREJ). With no buffer at all no reject is sent.
- Pool empty: wait for a buffer, or set `5WRQI`.
- Buffer full: send it and get a new one.
- XMSG error: converted with `CNVERR`, then disconnect.
- Fatal error: `FAERR` -> `DSTOTA` -> log out and disconnect (`MP-P2-TAD.NPL:843-845`).

On disconnect all buffers (TMPBUF, BUFFID, MBFID) are released and BXTADD is cleared before XFDCT.

## 10. Version exchange (7OPSV)

`7OPSV` has three bytes of data. `BDOPSV` stores the first (the SINTRAN version) in the high byte of `OSVTPN` and the third (the TAD
protocol number) in the low byte; it does not store the second (`MP-P2-TAD.NPL:223-235`).

| Protocol | Features |
|----------|----------|
| 1-2 | Basic TAD |
| 3 | Break strategy 8,9; screen control; mail system |
| 4+ | UMOD message |

`OSVTPN` is tested before a feature of a later protocol is used.

---

## What an implementation needs

**Always:** 7TMOD, 7TTYP, 7DESC, 7OPSV at connect; 7BDAT, 7RFI, 7REJE for data; 7BMMX and 7ECKM (strategies 1-7); 7SYCN,
7USCN, 7CPCO; 7RESE, 7RECO, 7DCON; 7ESCA, 7CERS; 7ISRQ, 7ISRS.

**Protocol 3 and up:** 7NOWT/7TNOW, 7NWRE, 7TREP, 78MOD.

**Protocol 4 and up:** 7UMOD.

Points that are easy to get wrong:

1. Start each message on an even byte, with a pad byte where needed.
2. Use the buffer numbers XMSG gives; do not reuse them.
3. When `RSPNUM` is not 0, the connection waits for one particular response.
4. Handle 7ESCA, 7DCON and the other high-priority messages at once.
5. When the input buffer is empty, send 7RFI, or no more data comes.

## Where the routines are

`MP-P2-TAD.NPL` (driver, 988 lines):

- INIBDR (382): initialize connection
- INISND (398): send initial buffer
- BDRINP (439): input driver
- BERESP (638): escape response
- STOTAD (660): stop TAD
- BDROUT (800): output driver

`RP-P2-TAD.NPL` (routines):

- PUTPOOL (20): return buffer to pool
- GETPOOL (44): get buffer from pool
- SNDBUF (87): send buffer
- CREMES (198): create message
- GETMES (224): get message
- BYTPUT (365): put byte
- BYTGET (431): get byte
- SNDRFI (1115): send RFI
- SNDREJ (1161): send reject
