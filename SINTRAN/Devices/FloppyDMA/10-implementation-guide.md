# 10. Implementation Guide

What a software or hardware model of the 3106/3112 card must do so that the ND-100 cannot tell it from the real card.
Each rule comes from the manual (ND-11.021.1) or from the card's own ROM (`34300G.bin`). Where the two differ, the ROM
decides, because it is what the card really does.

`[FW @addr]` is an address in the ROM. §x.y is a section of the manual. §4.x refers to
[`04-boot-and-autoload.md`](04-boot-and-autoload.md). Octal numbers are marked with ₈ or the word "oct".

---

## 10.1 Boot and autoload

The full flow in the ROM is in [`04-boot-and-autoload.md`](04-boot-and-autoload.md) §4.3.

**What a correct autoload needs** (from the ROM, §4.3 and §4.6):

1. Start on control-word bit 2 (State I). It is not known which bit the ND-100 microcode sets for LOAD (§4.2), so also
   accept bit 8, fetch and execute.
2. RESTORE to track 0 and read the first 2 KB into a buffer. The ROM selects and restores drive 0.
3. Find the BPUN signature `'!'` (0x21). There must be a CR (0x0D) within the 128 bytes before it, and an octal digit
   `'0'..'7'` just before the CR. If not: **error 50₈**, no bootstrap found on diskette.
4. Optional: reject an out-of-date monitor with **error 51₈**.
5. Read the ND-100 load address and the word count from the BPUN header, and transfer the image to that address by DMA.
6. Complete with an interrupt. Do **not** start execution: the ND-100 LOAD microcode does that.

The controller must be busy (RFT clear) while it works, and must set RFT again at the end. **It must do that when the
autoload fails too.** A guest that asks for autoload and waits for RFT hangs if the completion never comes.

On failure the error code goes into Status Word 1, and the hardware status word shows bit 4 (OR of errors) and bit 7
(hard error). The card also sends an error image to ND-100 memory, which prints the LOAD-ERROR text: see §4.4.

> The exact arithmetic of the BPUN header is not resolved (§4.6, [COULD NOT DETERMINE]). A model that does not run the
> ROM should read the BPUN format from that format's own description.

A model can also boot without this path: the emulator loads the BPUN bootstrap into ND-100 memory itself and only sets the
selected drive and RFT. That is a shortcut, not what the card does.

---

## 10.2 Rules that are easy to get wrong

Each of these was wrong in at least one early software model of the card.

| # | Topic | What the card does | Common mistake |
|---|-------|--------------------|----------------|
| 1 | Error-code bit position | `(code & 0x3F) << 1` in the high byte, so **bits 9–14** [FW @06b4] | code placed from bit 8 |
| 2 | IOX `+4` read | `+4` gives the same hardware status word as `+2` (§3.1 Note 1) | returning Status Word 2 |
| 3 | Two status words | The hardware word (IOX) has bit 15 = dual density and no code. Status Word 1 (CB+6) has the code in bits 9–14 and bit 15 clear | one word used for both |
| 4 | Write protect on a write | error 16₈, stopped before anything is written [FW @0e84, @1ea2] | the write goes through |
| 5 | Bit 4, OR of errors | set for **any** non-zero code, and for a DMA error [FW @06bc] | never set, or set only from hard error, deleted record and retry, which misses for example a plain CRC error |
| 6 | Error codes | the full octal table in §3.9 of the manual, [`06-error-codes.md`](06-error-codes.md) | codes missing |
| 7 | The disk image cannot be read or written | drive not ready, 20₈. CRC error (5) means bad media (§3.10) | CRC error for every failure |
| 8 | Identify and unknown commands | every command must complete and interrupt [FW @03e3] | no completion, so RFT stays clear and the guest hangs |
| 9 | Autoload | the full bootstrap load (§4.3) | a stub that loads nothing, or never completes |
| 10 | Dual-density bit 15 | in the IOX hardware word **only**, clear in CB+6 (§3.4, §3.7) | set in both |

## 10.3 Details

**Two builders for two status words.** Make one function for the hardware status word (bit 15 set, no error code), used
by IOX +2 and +4, and one for Status Word 1 (error code in bits 9–14, bit 15 clear), used for the write to CB+6.
The layout of Status Word 1:

```c
uint16_t hardError : 1;   // Bit 7
uint16_t notUsed8  : 1;   // Bit 8
uint16_t errorCode : 6;   // Bits 9-14
uint16_t notUsed15 : 1;   // Bit 15
```

**Write protect.** Test it before the write. If the diskette is protected: set the error code, set RFT, write the status
block, interrupt, and do not write.

**Error code values.** The table in the manual is octal. In a program with decimal constants, write protected is 14
(16₈), format not found is 8 (10₈), RAM error is 57 or 0x39 (71₈). The value 14 in bits 9–14 is read back by the
SINTRAN driver as 016₈, "Write protected".

**Identify.** The function code is 0x38 (70₈).

**Sector size and geometry.** The sector-size code 2 (bits 9,8 = 1 0) is **128** bytes per sector. Derive sides, tracks
and sectors per track from the selected format ([`05-floppy-formats.md`](05-floppy-formats.md)), not from a fixed
number. The double-density 1024-byte format has 8 sectors per track and 77 tracks.

**Status Word 2.** The layout for the 3112 (§3.5.2.2) differs from what emulators have used: see
[`02-programming-interface.md`](02-programming-interface.md) §2.5.

**Reset.** A reset leaves RFT clear, as the ROM does. Setting it gives a false interrupt on level 11.

## 10.4 How to check a model

- Boot SINTRAN and run its floppy driver, `BFDIS`. It reads the error code from CB+6 bits 9–14, and it recognises the DMA
  controller by bit 15 in IOX +2.
- Write to a write-protected diskette: expect error 016₈ in CB+6 bits 9–14, and bit 4 set.
- Send Identify and an unknown function code: expect RFT and an interrupt.
- Ask for autoload with no diskette, and with a diskette that has no bootstrap: expect error 50₈, RFT and an interrupt.
- Read IOX +2 and +4: they must be equal, with bit 15 set. Bit 15 in CB+6 must be clear.
