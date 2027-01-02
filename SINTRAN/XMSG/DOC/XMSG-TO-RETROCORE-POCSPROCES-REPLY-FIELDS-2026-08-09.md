# How the Ethernet II card's firmware builds an XMSG answer (POCSPROCES)

The one routine in the card's firmware that answers an XMSG message, where the card keeps its own port and identity, and
which parts of an answer are not in the firmware. All of it is disassembly of
`Installation/Communication/Ethernet/x/stripped/encos-ser-all-banks-68k.bin`. The image maps flat from address 0
(`XMSGIOCGAT` at 0xBD32 is `move.w #$19,d0 / lea $16(a6),a0 / trap #$2`).

---

## 1. The reply builder at 0xBFF8

It fills a descriptor array at `$36(a6)`, **12 bytes per entry**, count in `$9c(a6)`, then
makes ONE supervisor call:
```
00C1B4  move.w  #$24, $8a(a6)          sub-function 0x24
00C1BA  move.l  $9c(a6), d4
00C1BE  move.w  d4, $90(a6)            descriptor count
00C1C4  lea.l   $36(a6, d6.l), a4
00C1C8  move.l  a4, $92(a6)            descriptor array
00C1CC  move.w  #$19, d0               PIOCOS supervisor fn 25
00C1D4  trap    #$2
```

The descriptors, in build order, **each one conditional**:

| # | word 0 | emitted when | +2 | +4 | +6 | +8 |
|---|--------|--------------|----|----|----|----|
| 1 | `8` = **XFSCM** | `$16(a6) != 0xFFFFFFFF` | low16 `$16(a6)` (the handle / MESAD) | **low16 of `*0x1E21A`** | - | - |
| 2 | `6` = **XFREA** | `$20(a6) > 0` | - | `$20(a6)` length | `$1a(a6)` sub-code | long `$1c(a6)` pointer |
| 3 | `7` = **XFWRI** | `$26(a6) > 0` | - | `$26(a6)` length | `0` | long `$22(a6)` pointer |
| 4 | `7` = **XFWRI** | `$2c(a6) > 0` | - | `$2c(a6)` length | `0xFFFF` | long `$28(a6)` pointer |
| 5 | `0x020C` = **XFSND\|XFSEC** | `$2e(a6) > 0` | long `$2e(a6)` = **destination magic** | - | **low16 of `*0x1E21A`** | - |

- Descriptor 5 is built as `move.w #$c,(a4)` then `bset #9` -> `0x020C`, XFSND with the option XFSEC = 9, "Secure message
  (Return if not deliv'd)" (`XMSG-VALUES-M.SYMB` line 91). `0x020C` is also the function word seen in the recorded calls.
- Descriptor 1 is skipped when `$16(a6)` is `0xFFFFFFFF`, as with `XFMST(A=0xFFFF)`: the current message is used.
- Type 8 is `XFSCM`, "set current message" (`XMSG-VALUES-M.SYMB` line 24), not `XFMST`, which is 9.

---

## 2. The card's own identity

The firmware puts its own identity in **two** places, both in the builder above, both the same value:
```
00C0AA  move.l  $1e21a.l, d2
00C0B0  move.w  d2, $4(a1)         <- into the XFSCM descriptor
...
00C1A6  move.l  $1e21a.l, d5
00C1AC  move.w  d5, $6(a4)         <- into the XFSND descriptor
```

`0x1E21A` is a 32-bit global, written once at bring-up:

```
00BDD0  movea.l (a6), a0
00BDD2  move.l  $24(a0), $1e21a.l     continuation of the XMSGIOCGAT trap at 0xBD32
```

There is a **second** identity global you will also need, which section 8b never mentioned:

```
00BE1C  movea.l (a6), a0
00BE1E  move.l  $22(a0), $1e21e.l     continuation of PORTCREATE ($e73c)
```
Both are values the card is given at run time, when it opens its port and registers. They are not in the image as
constants.

The system numbers seen in the recorded messages are not in the image either. `0x45B8` (17848, the remote system of that
recording) does not occur at all. `0x2648` (9800, the card's own number there) occurs 3 times, always inside instructions,
such as `302E 0026 | 48C0` = `move.w $26(a6),d0` + `ext.l d0`.

Which code writes the parameters inside the record has not been traced.

---

## 3. The record types are not in the firmware

- `0x0149`: 0 times. `0x1102`: 0. `0x2753`: 0. `0x054A`: 2, both at ODD addresses (`0x4321`, `0x4329`), so not an
  instruction word.
- **The card does not choose by record type.** `POCSPROCES` at 0xE52E reads a 32-bit mask of waiting events from `0x1E1CA`,
  and where that is empty waits on the PIOCOS scheduler (`move.w #$a,$14(a0) / jsr $1222e`). It then goes by bits
  ([POCSPROCES-EVENT-DISPATCH-2026-08-10.md](COSMOS-RE/POCSPROCES-EVENT-DISPATCH-2026-08-10.md)).
- **One builder, ten hand-written call sites.** `0xBFF8` is reached by `bsr.w` from
  `0xCDC2, 0xD0A8, 0xD1EE, 0xD290, 0xD46C, 0xD4B2, 0xDD2C, 0xDD82, 0xDFB0, 0xE006` -
  spread across `PROCESSXRO` (0xCD4A), `PROCESSXGA` (0xD1FC) and `PROCESSXMS` (0xD4C0).
  Each site fills the frame and calls; there is no table.
The two XFWRI descriptors are `{length, displacement, pointer}`, one with displacement 0 and one with 0xFFFF (add at the
end): an answer is written over the received message in at most two pieces, and sent. Whether a given answer is the
received record with changes, or is put together from fields, cannot be told from this routine alone; the page above reads
the header as put together from fields.
