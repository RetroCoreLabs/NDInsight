# TAD: what the captured sessions do not show

What is not known about the TAD terminal protocol as it goes over XMSG, and which source could tell. Most of it comes from two captures of
one `CONNECT-TO` session each, [new-conn-to-102-from-100.pcapng](captures/ARCHIVE-2026-07/new-conn-to-102-from-100.pcapng) and
[conn-to-102-from103-via100.pcapng](captures/ARCHIVE-2026-07/conn-to-102-from103-via100.pcapng), so what only shows up with another
terminal, an error or a slow line is missing. What is known is in [TAD-Message-Formats.md](../../TAD/TAD-Message-Formats.md); the headers
below it in [XMSG-PROTOCOL.md](XMSG-PROTOCOL.md).

- VERIFIED - stated by ND documents or the SINTRAN III symbol tables (K03/L07/M06).
- OBSERVED - seen in a capture.
- INFERRED - reasoned from structure, not directly seen.

## 1. Messages seen in the captures, and not in the tables of the TAD sources

The names are from the symbol tables; how sure each one is, is told in TAD-Message-Formats.md section 2.1.

| Opcode | Name | Where seen | Count and data | Not known |
|-------:|------|-----------|----------------|-----------|
| `0x06` | `7CORQ`, connect request | client, set-up | 0 | - |
| `0x07` | `7CORS`, the port handed out | server, set-up | 5, `00 00 66 03 41` = system 102, port word 0341 | - |
| `0x0B` | `7LUN`, logical unit | server, set-up | 2, `03 02` | - |
| `0x15` | `7FBSI`? | server, set-up | 2, `01 08` | the meaning; it is the `0x0108` of terminal data frames |
| `0x1B` | `7KEYI`? | client, set-up | 0 | the meaning |
| `0x1C` | `7BADT`? | client, set-up | 1, `00` | the meaning |
| `0x20` | `7ESRS`, escape response | server, control frame | 0 | - |
| `0xFF` | `7EOP`? | both, last in a set-up chain | 0 | whether it ends every chain |

`0x10`, `0x11`, `0x12`, `0x56`, `0x60` and `0xFD` have been reported from other captures.

## 2. Other terminal types

Only one terminal type was seen: TTYP = `0x0000`.

- How the server's echo and mode answers depend on the terminal type is not known.
- The 20-byte echo/break tables (ECKM and BMMX with count 21/23) never appear; only the short forms do. What their bits mean has not been
  checked.
- The version exchange was client `4C 01 04`, server `4C 00 00`. What the protocol level allows (7UMOD/78MOD at level 4 and up) is VERIFIED
  in the source, but was not used in these sessions.

Could tell: captures from several terminal types; the tables that `BDECHO`/`BDBREA` use.

## 3. From the name to the port

The session opens with a letter to `*TADADM` on the other system: `FF 07 2A 54 41 44 41 44 4D 00`, then the target name as string parameter
2 (`FE <len> <name>`). `FF 07` is string parameter 1, seven characters, and `2A` is the `*` of the name. The server answers from its own
port, and then hands out the session port with `7CORS`. The client uses the two port words it has learned as they are. How they are made:
[XMSG-MAGIC-NUMBER-LAYOUT-CARVED-2026-07-26.md](XMSG-MAGIC-NUMBER-LAYOUT-CARVED-2026-07-26.md).

## 4. Flow control

RFI (`0x02`, Ready For Input) is VERIFIED as "a fresh input buffer is there; you may send". The server puts an RFI at the end of several
bursts of data. Not known:

- whether one RFI is worth one message, one buffer or a number of bytes;
- whether the client must hold back its data until it has an RFI;
- how this goes together with ISRQ/ISRS, the question for the input size, which was never seen.

Could tell: a capture with a slow reader; `SNDRFI` and its callers in `RP-P2-TAD.NPL`.

## 5. Time-outs

No loss, stall or retransmission occurs in the two captures. Whether TAD has timers of its own, for example for an unanswered CERS or
RECO, is not known. `SNDWT` (send and wait) in `RP-P2-TAD.NPL` is used for CERS, RECO and USCN.

## 6. The end of a session

- The client ends with DCON (`0x09`, count 0), as the last frame of `new-conn-to-102-from-100.pcapng` and in
  [captures/ND-TO-ND-2026-08-08/](captures/ND-TO-ND-2026-08-08/RIG.md). What a server sends at the end is in TAD-Message-Formats.md
  section 22.7.
- RESE (`0x16`) / RECO (`0x17`) during set-up is the server asking and the client confirming. It is there to get in step, not to end
  anything.

Could tell more: `DSTOTA` in `MP-P2-TAD.NPL`.

## 7. Errors

None of these was seen in the captures; the layouts are VERIFIED in the source:

- REJE (`0xFE`): reject; repeats the bad opcode. Under which conditions a real server sends it is not known. The source shows that a
  rejected BDAT also gives an RFI.
- ERRS (`0xFB`): a 16-bit SINTRAN error code. The list of codes is not known.
- CPCO (`0xFA`): a 32-bit completion code. That the high word comes first is assumed.
