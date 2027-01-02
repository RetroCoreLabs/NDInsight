# Message 26B (3WMONCO), the context block of a process, and the interrupt of the 3022

Three points about how an ND-500/5000 goes on after a stop: the message that restarts a process and copies a block of data into it, the register block in memory that the ND-5000 loads and saves, and when the 3022 interface raises level 12.

**Where it comes from.** The listing of the B30 microcode (ND-5800) in the repository nd5000uc (octal microword addresses), the manual ND-05.017.01 EN appendix A, NPL source `MP-P2-N500.NPL`, and the L07 symbols. `[V]` = read at the place given, `[I]` = inferred. Words of a message are octal 16-bit words;
offsets in the context block are hex bytes.

---

## 1. Message 26B, `3WMONCO` `[V]`

It is the restart message 24B (`3MONCO`) with a copy of a data block in front of the restart. Code: `MSG_CONWR` at 015703, `MSG_CONWR_1` at 015752 (reads the three parameters), `MSG_CONWR_2` at 015762 (sets the pointers), then the loops `MSG_CONWR_W` (words) and `MSG_CONWR_B` (bytes) to 016004.

```
MSG_CONWR (015703):  call NEWCNTXT               \ load the process if another one is in
  015704-015706:     EA1 := message address
                     call MSG_CONMC_0            \ the same as in 24B: FUNCV -> X1, KFLIP -> K,
                                                 \   write the values back that NUMPA names
  015707:            call MSG_CONWR_1            \ copy the block
  then MSG_CON10:    MICFU := 23B; EXECUTE       \ the process goes on
```

| Word in the message | Name | What |
|---|---|---|
| 15B-16B | `26ADD` | where to: address in the process |
| 17B | `26NRB` | number of bytes |
| 140B-141B | `ABUFA` | where from: **word** address in ND-100 memory |

- The source address is doubled to bytes and read as a physical address (`RD,POF`); the destination is written as an ordinary address of the process.
- First whole words are copied (bytes >> 2), then the 0-3 bytes left.
- **20000B (8192) bytes or more:** nothing is copied. The process still goes on, with K = 1 and X1 = 174B. The message is not refused.
- After that nothing is answered until the process stops again.
- `ABUFA` is reached in two steps of `0x60` (the first at 015754), because the offset in a microword is a signed byte and `0xC0` does not fit.

On the SINTRAN side the two builders are at `MP-P2-N500.NPL` 137136 (`2CLOCK`) and 143020 (`RFRRE`); both leave the address of the MON 60B buffer in `ABUFA`.

---

## 2. The context block `[V]`

The ND-5000 keeps the registers of each process in physical memory. Address of the block:

```
start + 400B + process number * 400B       (bytes)
```

`start` is the constant `OFFSET` in the microprogram, word 000020. It is 4000B in the microprogram file; the manual says the real address is put there when the control store is loaded. The first block is not used. Word 4 of a message (`X5CPU`) is the process number. Saving is `CNTXTSAVE` (014666), loading `CNTXTLOAD` (014742). The manual (appendix A.1) and the microcode agree:

| Byte | Register | | Byte | Register |
|---|---|---|---|---|
| 0x00 | P | | 0x48 | PS |
| 0x04 | L | | 0x4C | (TOS) |
| 0x08 | B | | 0x50, 0x54 | (LL), (HL) |
| 0x0C | R | | 0x58 | (THA) |
| 0x10-0x1C | I1-I4 | | 0x5C | CED |
| 0x20-0x2C | A1-A4 | | 0x60 | CAD |
| 0x30-0x3C | E1-E4 | | 0x64, 0x68 | CES, CAS |
| 0x40 | ST1 | | 0x6C, 0x70 | SC1, SC2 |
| 0x44 | ST2 | | 0x74-0x90 | (OTE1, OTE2, CTE1, CTE2, MTE1, MTE2, TEM1, TEM2) |

The registers in parentheses are not loaded from or saved in this block; they come from the domain information table. Of CED and CAD the microcode loads one **byte**.

What a trap saves, in the same block:

| Byte | Octal | What |
|---|---|---|
| 0x90 | 220B | trap number that caused "trap handler missing" |
| 0x94 | 224B | P of the instruction that trapped |
| 0x98 | 230B | "Status, trapped between trap and entity finished". `TRAP_SAVE` writes it, `TRAP_FIND` (013154-013160) tests it for zero, `MSG_UNIX5RE` clears it |
| 0x9C | 234B | trap number |
| 0xA0 | 240B | restart P |
| 0xA4 | 244B | MMS status |
| 0xA8 | 250B | MMS logical address |
| 0xAC | 254B | MMS physical address |
| 0xB0 | 260B | physical segment number |
| 0xB4 | 264B | WR |
| 0xBA | 272B | slot number / BADAP |

From here the trap writer makes the trap record in the message: the word pair 17B is the logical address (0xA8), 21B the MMS status (0xA4). See [ND500-STATUS-AND-INDEX.md](ND500-STATUS-AND-INDEX.md) section 6.3.

In the printed table of the manual some numbers in the column "DIT Disp." cannot be octal ("12 8B", "15 8B") in the text made from the scan; check them in the PDF.

The process that is loaded is kept in the scratch register file as process number + 1: SRF11 "current/previous process + 1", SRF17 "current process + 1" (manual appendix A.2). SRF2015 holds the CPU type given by the ACCP, SRF2016 "CPU available".

When the message names another process than the one that is loaded, `NEWCNTXT` first saves the old one. For the same process it does nothing.

**In SINTRAN III L** the classic ND-500 gets its registers in a message 21B. No code that writes this context block was found in the NPL source.

---

## 3. For an emulator

- **Message 25B (`3TRACO`, go on after a trap) is not a new start.** On a classic ND-500 the process must go on with the registers it has; loading the block of message 21B again would start the swapper from its first instruction.
- **Stop first, then answer.** The microcode stops the process and then writes the answer. If the answer is given before the process is stopped, a quick 24B or 25B from SINTRAN can come too early and is lost.
- **MON calls.** The ND-5000 microcode handles a call to segment 31 as `TRAP_MONC` (code 6) -> `CALL_MON` -> answer. No domain change takes place, and SINTRAN sees only the message.
- **Level 12 of the 3022** `[I]`: the interface keeps its request until the ND-100 reads it with IDENT, or a master clear. The line to level 12 is "request and CONTROL bit 0", so setting the enable bit with a request waiting raises level 12. A new activation must not take away a request that has not been read. This was not
  checked in a drawing of the card.
