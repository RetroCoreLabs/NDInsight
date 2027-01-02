# ACCP firmware: the selftest status word, the command dispatcher and the form of a reply

Three things read out of the ACCP firmware (`Installation/Communication/OctobusAccp/eprom/octo.bin`, MC68000, load address 0; card ND-324716, PCB 5616): where the
selftest status is kept and how the command RTEST reads it, how a command code finds its routine, and how the card answers.
The replies were seen with the firmware running in the RetroCore emulator of the card.

**[V]** read in the image or seen on the emulated card - **[I]** inferred.

---

## 1. The selftest status word

**[V] There is one selftest status word: `0x001131E2`.** Both the summary on the console at start and the
octobus reply to `RTEST` read it.

`RTEST` (`0x30`, 060B):

```
00006616  cmpi.b  #0x30,D0
0000661a  bne.b   0x6644                  ; next command in the chain (0x3D)
0000661c  clr.w   (0x001144ec).l          ; RTEST CLEARS these two first
00006622  clr.w   (0x001144ea).l
00006628  moveq   #0x0,D0
0000662a  jsr     0x6986                  ; emit the ack byte 0x00
00006632  move.w  (0x001131e2).l,D0w      ; <-- the status word
00006638  jsr     0x69d0                  ; emit it as a word
00006640  bra.w   0x6878                  ; common exit
```

Console selftest summary at `0xF1A4`, same address:

```
0000f1a4  move.w  (0x001131e2).l,D0w
0000f1aa  andi.l  #0xffff,D0
0000f1b0  tst.l   D0
0000f1b2  bne.b   0xf1d0                  ; non-zero -> print "failed" + the value
0000f1b4  lea     (0x11ae8).l,A0          ; zero     -> print the OK string
```

**[V] `CMSYSPAR` (`0x0E`) and `CPURES` (`0x39`) clear the word.** So RTEST must be sent before them. In the emulator the card printed
`Selftest failed. Selftest status: 077FH` at start. RTEST as the first command gave `00 07 7F`, the same value; after CMSYSPAR and CPURES it gave `00 00 00`.

**[V]** `RTEST` also clears `0x001144EC` and `0x001144EA` before it replies.

---

## 2. The command dispatcher - 46 commands

**[V] The dispatcher is a chain of `cmpi.b #imm,D0` + `bne`, not a jump table.** This is how the PLANC compiler makes a `CASE`.

The addresses of the 46 comparisons:

```
4d50 4edc 4fc0 519c 52c6 547e 558a 562e 568c 56bc 56ea 5736 57e8 583a 58a4 5980
59b6 5a46 5ab0 5b38 5bc8 5c44 5cc0 5d56 5dc0 5e64 5ece 5f38 5fd6 6016 608c 60f6
6178 61f4 6326 6390 63b8 6408 6438 6504 6534 6562 65b6 6616 6644 66b6
```

**[V]** A search of the whole image for the bytes `0C 00 00 ?? 66` gives the same 46 places. `0x63DC` looks like one, but is followed by `beq`.
The codes are in the runs `0D-18`, `1B-2D` and `30-3E`.

The command behind each code is in [ACCP-OCTOBUS-COMMAND-TABLE-2026-08-02.md](ACCP-OCTOBUS-COMMAND-TABLE-2026-08-02.md).

Commands sent to the emulated card:

| Code | Name | Reply **[V]** |
|---|---|---|
| `0x0E` | CMSYSPAR (016B) | `00` (ack). Clears `0x001131E2`. |
| `0x1F` | ALIVE (037B) | `FF 07 10 11` (nak, code 7) |
| `0x30` | RTEST (060B) | `00 07 7F` when sent first |
| `0x39` | CPURES (071B) | `00` (ack). Clears `0x001131E2`. |

---

## 3. The form of a reply

**[V]** ack = a single `0x00`, and then the data, if any.
**[V]** nak = `FF`, the Messnak code, and the two bytes of the ASTS register (`10 11` here).

ALIVE gives `FF 07 10 11`. ND-05.020.01 §5.3.26 has one nak for ALIVE:
**`7 = NOT alive (stopped)`**, which is right for a card with no microprogram running.

**[V] A bad message is not fatal.** An OBCON message with an empty body gives
`Communication error at address 6FE4H`, then `ACCP Software Reset performed`, and the card starts again.

---

## 4. See also

[ACCP-COMPLETE-REFERENCE.md](ACCP-COMPLETE-REFERENCE.md),
[OCTOBUS-OBCON-PROTOCOL-AND-ACCP-DRIVER-2026-07-27.md](OCTOBUS-OBCON-PROTOCOL-AND-ACCP-DRIVER-2026-07-27.md),
[SINTRAN-OCTOBUS-MESSAGE-CATALOG.md](SINTRAN-OCTOBUS-MESSAGE-CATALOG.md)
