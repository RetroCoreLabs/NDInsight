# What the ACCP answers to ALIVE over the octobus

The answer of the real ACCP firmware (card ND-324716, `octo.bin`) to the command ALIVE (037B) when no microprogram is running. Recorded with the firmware running
in the RetroCore emulator of the card, connected to an emulated octobus. It is not a recording from a real card.

---

## 1. The answer

One ACCP command message (ALIVE) was sent to OMD 3 of the card, as five frames. The card answered:

```
[0] 0x9033   SOMB, source station 0x10, M|S|OMD3
[1] 0x1003   source OMD = 3
[2] 0x1004   byte count = 4
[3] 0x10FF   payload FF
[4] 0x1007   payload 07
[5] 0x1011   payload 11
[6] 0x1011   payload 11
[7] 0x9023   EOMB, M|OMD3
```

The payload is a negative answer: `FF` (Messnak), the error code, and the two bytes of the ASTS register (`11 11` here; `10 11` when
the card was tested alone). **Error code 7 is "not alive": the
microprogram is stopped** (ND-05.020.01 section 5.3.26). That is right, as the control store was not started.

The card sends nothing of this kind on its own. In a run of the same length without the command no frames came.

## 2. The answer is repeated, and the reason is not known

The one command gave about 5,120 copies of the 8-frame message. The first has `FF 07`, all the later ones `FF 06`.

The receiver in this test never answered or acknowledged. Whether the card repeats because it gets no acknowledge is not known.

## 3. To get a positive answer

ALIVE is answered positively only when the microprogram runs. Before that the card's own start/stop test of the microprogram must pass: word 6 of the microword buffer
must read `0x0100` (test at ROM `0xCD86`), see
[HANDOFF-ACCP-LINK-SEAM-CONTRACT-2026-08-04.md](HANDOFF-ACCP-LINK-SEAM-CONTRACT-2026-08-04.md) section 5.
