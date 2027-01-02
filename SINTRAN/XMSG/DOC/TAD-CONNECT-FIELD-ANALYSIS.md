# The fields of a TAD connect, compared across four captures

What each side puts into the frames of a `CONNECT-TO` session, and which of the values are not understood. The captures are in
[captures/ARCHIVE-2026-07/](captures/ARCHIVE-2026-07/):

- `conn-to-102-from103-via100.pcapng` - 103 connects to 102, which answers. 102 frames each way.
- `conn-to-d102-from-100.pcapng` - 100 connects to 102, which answers.
- `new-conn-to-102-from-100.pcapng` - 100 connects to 102, **58 frames each direction** (a full session).
- `li-syst-tad-103.pcapng` - 103 connecting outward (asker side only).

The meaning of the terminal messages is in [TAD-Message-Formats.md](../../TAD/TAD-Message-Formats.md), the headers in
[XMSG-PROTOCOL.md](XMSG-PROTOCOL.md).

## 1. Fixed rules

| Field | Rule |
|-------|------|
| Flags 1 | each side counts its own data frames; an acknowledgement repeats the number it answers |
| Header word 6 | a checksum over the header |
| System and port pairs in the sub-header | swapped in a reply; the responder's own port is its source port |
| Role byte | `0x40` from the responder during set-up (accept, port-assign), `0x00` in its session frames |
| Flags 2, and the last word of the sub-header | `0400` connect and set-up, `0108` terminal data, `0008` control |

In these captures the two sides' Flags 1 are equal in a question and its answer. That is because both counters had run equally far, not
because the responder copies the number: see [captures/TRIO-SEQUENCE-2026-08-11/FINDINGS.md](captures/TRIO-SEQUENCE-2026-08-11/FINDINGS.md).

The accept carries `01 02 0000 02 02 000A` here. Other captures have `01 02 0001 02 02 0009`:
[TAD-ACCEPT-TRAILER-IS-NOT-CONSTANT-2026-08-17.md](TAD-ACCEPT-TRAILER-IS-NOT-CONSTANT-2026-08-17.md).

A responder has to acknowledge (subtype `0x03`) every frame it gets. A caller that gets no acknowledgement sends the connect and the
set-up again, and then gives up: "waiting for feedback from 103" / "Unable to communicate with this TAD".

## 2. Values that are not understood

### 2.1 Frame-flags byte (sub-header offset 2)

The responder's value is sometimes the asker's, sometimes not:

| Flags1 | asker frame-flags | responder frame-flags |
|---|---|---|
| 0x0004 | 0x86 | 0x86 |
| 0x0005 | 0x86 | 0x86 |
| 0x0006 | 0x86 | **0x92** |
| 0x0007 | 0x82 | **0x86** |
| 0x0008 | 0x96 | 0x96 |
| 0x0009 | 0x96 | **0x92** |
| 0x000A | 0x96 | 0x96 |

The values seen are `0x82, 0x86, 0x92, 0x96`:

| value | b7 | b4(0x10) | b2(0x04) | b1(0x02) |
|-------|----|----|----|----|
| 0x82 | 1 | 0 | 0 | 1 |
| 0x86 | 1 | 0 | 1 | 1 |
| 0x92 | 1 | 1 | 0 | 1 |
| 0x96 | 1 | 1 | 1 | 1 |

What bits 4 (`0x10`) and 2 (`0x04`) mean is not known. Which value goes with which kind of frame is in
[TAD-Message-Formats.md](../../TAD/TAD-Message-Formats.md) section 22.11 and in
[protocols/sintran-wire.json](protocols/sintran-wire.json), `xmsg_frame_flags`.

### 2.2 Role byte, high nibble

The low nibble is 4 for the asker and 0 for the responder. The high nibble varies:

| Seen (asker) | Seen (responder) |
|---|---|
| `0xC4`, `0xE4`, `0x84`, `0x94` | `0x40`, `0x00` |

What it means is not known.

### 2.3 The session port

The responder gives out a session port and tells it in `07 05 00 00 <sys> <portHi> <portLo>` (`7CORS`). Seen:

| Capture | asker | port word | port (>>7) | low 7 bits |
|---|---|---|---|---|
| conn-to-102-from103 | 103 | 0x0313 | 6 | 0x13 |
| conn-to-d102-from-100 | 100 | 0x04C2 | 9 | 0x42 |
| new-conn-to-102-from-100 | 100 | 0x0341 | 6 | 0x41 |

The low 7 bits are random, drawn by the responder's XMSG kernel (routine `ZRAND`); see
[XMSG-MAGIC-NUMBER-LAYOUT-CARVED-2026-07-26.md](XMSG-MAGIC-NUMBER-LAYOUT-CARVED-2026-07-26.md).

### 2.4 The logical unit in the port-assign

The port-assign is the same in all captures except for the port and one byte of `0B 02 03 ??`:

| Capture | asker | `0x0B` data | session port |
|---|---|---|---|
| conn-to-102-from103 | 103 | `03 00` | 0x0313 |
| conn-to-d102-from-100 | 100 | `03 04` | 0x04C2 |
| new-conn-to-102-from-100 | 100 | `03 02` | 0x0341 |

`0x0B` is `7LUN` in the symbol tables, and `03 XX` is the logical unit of the terminal on the responder: 768 + XX.
