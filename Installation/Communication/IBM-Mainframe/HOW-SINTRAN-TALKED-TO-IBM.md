# How SINTRAN talked to IBM machines - what is proved, and what is not

Written 2026-11-22. Every statement below carries its source and how it was checked.
Where a thing was NOT checked, it says so. Nothing is filled in from memory of how IBM
protocols work in general.

Hub page: [README.md](README.md). Copies of the emulator program: [Reverse-Engineering](Reverse-Engineering/README.md).

## How to read the status column

- **READ** - I read the quoted lines in the file named. The words are the file's own.
- **CROSS-CHECKED** - two independent sources in this repository say the same thing.
- **NAME ONLY** - the link rests on two names matching; the code between was not traced.
- **NOT CHECKED** - not looked at, or looked at and not decided.

## 1. The short answer

SINTRAN had two separate ways to talk to IBM, and they are not the same technology:

| Way | Line protocol | Where the protocol lives | Status |
|---|---|---|---|
| **A. Remote job entry and 3270 over bisync** (2780/3780, HASP workstation, "IBM-3270") | Binary synchronous (bisync) on a synchronous modem or HDLC-type interface | A kernel driver that finds block ends at interrupt level, plus a foreground emulator program | Driver: READ and CROSS-CHECKED. Emulator program: NOT FOUND |
| **B. SNA 3270** (program `SNA-3270-SW-C032`) | SNA, reached through a separate "SNA Gateway module" over XMSG | In the emulator program and the gateway | Only text strings READ; protocol NOT CHECKED |

Colours in the flow diagrams follow the repository standard (`MERMAID_COLOR_STANDARDS.md`),
with black text for contrast:

- green = READ in a source,
- amber = NAME ONLY (names match, code not traced),
- red = NOT FOUND or NOT CHECKED,
- blue = plain description.

### Picture: the two ways

```mermaid
flowchart LR
    subgraph A["Way A: bisync"]
        direction LR
        A1["Emulator program<br/>2780/3780, HASP, IBM-3270<br/>NOT FOUND"]:::missing
        A2["Kernel driver<br/>MODIN and MODUT<br/>READ"]:::read
        A3["Synchronous modem card<br/>IOX 100 and IOX 104<br/>READ"]:::read
        A1 --> A2 --> A3
    end
    subgraph B["Way B: SNA 3270, strings only"]
        direction LR
        B1["Program SNA-3270-SW-C032<br/>found on 9 images"]:::read
        B3["XMSG link<br/>from error text only"]:::name
        B2["SNA Gateway module<br/>NOT FOUND"]:::missing
        B1 --> B3 --> B2
    end
    A3 --> IBM(["IBM host"]):::plain
    B2 --> IBM

    classDef read fill:#4CAF50,stroke:#388E3C,stroke-width:2px,color:#000
    classDef name fill:#FFA726,stroke:#F57C00,stroke-width:2px,color:#000
    classDef missing fill:#F44336,stroke:#C62828,stroke-width:2px,color:#000
    classDef plain fill:#2196F3,stroke:#1565C0,stroke-width:2px,color:#000
```

## 2. Way A - the bisync path

### 2.1 Hardware: a synchronous modem card

| Claim | Source and check | Status |
|---|---|---|
| The input side of the modem driver is attached to hardware device `IOX 100` and the output side to `IOX 104`. | `SINTRAN/NPL-SOURCE-2/S3VS-6.SYMB` lines 1152 (`IOX 100`) and 1164 (`IOX 104`), the "MODEM DATAFIELDS" section (28.8): `IOX 100;MODIN;MODI1` and `IOX 104;MODUT;MODUT`. | READ |
| Device numbers 100-157 are the "synchronous modem buffer card". | `Reference-Manuals/10/ND-30001-01A-EN-Nord 10 Operators Guide.md` line 2938 and `ND-60.116.01 NORD-10 - NORD-50 Operator's Guide.md` line 2706. | READ - agrees with the row above, so CROSS-CHECKED |
| The ND-100 supports "synchronous modem controllers including selectable frame format, HDLC or bisync". | `Reference-Manuals/ND-06.014.2A EN ND-100 Reference Manual.md` line 1023. | READ |
| A second copy of the driver exists for an HDLC interface; the NPL calls it "SYNCRONOUS MODEM DRIVER FOR HDLC INTERFACE" and its set-status routine refuses to run unless the X.21 line is open (`HDXOK><X21OP` then error 12). | `SINTRAN/NPL-SOURCE/NPL/MP-P2-HASP-ETC.NPL` line 342 onward; `RP-P2-1.NPL` lines 1102 and 1144. | READ |
| The same NPL names bisync directly: "TIMER ROUTINES FOR BSC-DMA/HDLC", "DRIVER FOR HDLC - BSC/DMA, LEVEL 12 (OUTPUT)" and "LEVEL 13 (INPUT)". | `RP-P2-1.NPL` line 596; `MP-P2-HASP-ETC.NPL` lines 706 and 771. | READ |
| Appendix A of the system documentation lists "BSC DMA, modem 1..6" control and monitor-call data fields, and "Hasp DMA 1..6" data fields. | `Operations/SINTRAN/ND-60112-01-EN ... Appendix A - Data Fields.md` lines 253-269; `Developer/MON/Monitor Calls.md` lines 27260-27265 and 27510-27530. | READ |

### 2.1a The cards ND sold for bisync (from the product sheets)

Yes: bisync needed a communication card. The IBM emulator sheets name two kinds, and a
third is the fast DMA variant. All rows below are READ from the sheets named, in
`Installation/Product-Info/`. The step from a sheet to the driver's `IOX 100` / `IOX 104` is
NAME ONLY (see the note after the table).

| Card | What the sheet says | Sheet |
|---|---|---|
| **ND 107010 Synchronous Modem Controller** (also headed "Synchronous Communication Adapter") | One standard I/O slot. CCITT V.24 or EIA RS-232-C. "Synchronous character mode or binary synchronous transparent mode". Up to 307.2 kbit/s. Character length 5 to 8 bits, even, odd or no parity, half or full duplex, programmable SYN characters, double buffered by one character. Built on a universal synchronous receiver/transmitter chip. Checks SYN, parity error, overrun, missing carrier. "Communicate with IBM, Univac, Control Data, Honeywell Bull by using the relevant synchronous communication protocol." | `ND-107010-A1-EN.md` |
| **ND 107300 HDLC Interface (DMA)**; 107310 auto-load kit; 107330 with auto-load for ND-100 | A 16-bit microprocessor plus a protocol chip and a PROM. "Great flexibility for both HDLC formats and BSC compatible communication on DMA just by using another PROM"; "each procedure is registered as a separate ND product". One line, V.24/V.28, X.21 bis or X.21. Data moves by a DMA list without program intervention. | `ND-107300-B1-EN.md`, `ND-107300-A2-EN.md` |
| **HASP DMA interface** (option for the HASP workstation) | "Normally, a synchronous modem interface is used, however, a HASP DMA interface is optional for faster transmission"; the feature list says 48K bps. Offloads the CPU. | `ND-10183-B1-EN.md` |

Which card each emulator needs:

| Emulator | Interface required | Sheet |
|---|---|---|
| ND-10016 IBM 3270 | "a binary synchronous modem interface"; a synchronous modem up to 9600 bit/s, or a synchronous modem simulator for local lines | `ND-10016-A1-EN.md` |
| ND-10777 IBM 2780/3780-II Emulator (protocols 2770, 2780, 3780; ND-100 and ND-500, SINTRAN III/VS, needs version H or later) | "ND 730 HDLC Interface (with synchronous modem driver), or ND 701 Synchronous Modem Controller" | `ND-10777-A1-EN.md` |
| ND-10183 HASP-II workstation | synchronous modem interface, or the HASP DMA interface | `ND-10183-B1-EN.md` |
| ND-10358 X.21 option for the RJE packages | the HDLC interface "instead of an ND-701 synchronous modem interface" | `ND-10358-A1-EN.md` |

```mermaid
flowchart TB
    subgraph PGM["Emulator programs"]
        P1["ND-10016 IBM 3270"]:::plain
        P2["ND-10777 IBM 2780/3780-II<br/>and the ND-10030 package"]:::plain
        P3["ND-10183 HASP-II workstation"]:::plain
    end
    subgraph CARD["Cards named on the sheets"]
        C1["Synchronous modem controller<br/>ND-701 and ND 107010<br/>character by character"]:::read
        C2["HDLC interface ND 730 / ND 107300<br/>microprocessor and PROM<br/>DMA, HDLC or BSC by PROM"]:::read
        C3["HASP DMA interface<br/>option, 48K bps"]:::read
    end
    P1 --> C1
    P2 --> C1
    P2 --> C2
    P3 --> C1
    P3 --> C3
    C1 --> M["Modem, V.24 or RS-232-C"]:::plain
    C2 --> M
    C3 --> M
    M --> H(["IBM host"]):::plain

    classDef read fill:#4CAF50,stroke:#388E3C,stroke-width:2px,color:#000
    classDef plain fill:#2196F3,stroke:#1565C0,stroke-width:2px,color:#000
```

Not settled by the sheets, so NOT CHECKED:

- Whether "ND 701" and "ND 107010" are the same card under two numbers; both are called a
  synchronous modem controller. Likewise whether "ND 730" is the same card as "ND 107300".
- Which driver goes with which card. The NPL has one driver that reads a character at a
  time (`MODIN`, `MODUT`; the `IOX 100`/`IOX 104` entries) and a second
  copy "for HDLC interface" (`HODIN`, with `BSC/DMA` drivers). That the first matches the
  character-by-character synchronous controller and the second the DMA card is a fit of
  behaviour (the first sets SYN characters and reads single bytes; the second needs the
  X.21 line open), not something a document says outright.
- What the PROM for "BSC compatible" mode does on the card. The sheet only says another
  PROM gives it; we have no PROM image.

### 2.1b IOX usage: how the driver touches the card

`IOX` is the ND-100 instruction that moves one word between the A register and a device
register (`ND-06.008.01 NORD-10-S Reference Manual.md`, section 3.3: "All program controlled
transfers between the CPU A register and the external devices are controlled by using the
IOX instruction"). The driver builds the instruction in the T register and runs it with
`EXR` (execute the instruction found in a register; `ND-06.014.2A EN ND-100 Reference Manual.md`
line 5391). So `T:=HDEV+DDR; *EXR ST` means "run IOX at the device number plus register
offset". READ. The data-field slot `HDEV` is documented as "IOX instruction (i.e., IOX 100)"
for modem input and "IOX 104" for modem output (Appendix A lines 3203 and 4313). READ.

**Address map** (READ in the two hardware manuals; they agree):

| Fact | Source |
|---|---|
| Group address `e100` is "Synchronous Modems", low bits are the modem number | `ND-06.008.01 NORD-10-S Reference Manual.md` line 3634 |
| Modem 1 uses device registers 100-107, interrupt level 10-12, logical device 6; modem 2 is 110-117, logical device 16; modem 3 is 120-127 (30); modem 4 is 130-137 (31); modem 5 is 140-147 (26); modem 6 is 150-157 (27); modems 7 and 8 are 160-167 and 170-177 | `ND-06.016.01_NORD-100_Input_Output_System.md` lines 5218-5225; same table in `ND-06.015.02 ND-100 Functional Description.md` lines 10231-10234 |
| The logical device numbers agree with the monitor-call manual | `Developer/MON/Monitor Calls.md` lines 26572-26591 (6, 16, 30, 31, 26, 27) - CROSS-CHECKED |

**The full list of synchronous modem devices** (pasted by Ronny 2026-11-22; its origin was not
given, so it is a claim until cross-checked; columns as in the paste: first and last device
register, ident code, interrupt levels, SINTRAN logical device number; all numbers octal):

| Modem | IOX range | Ident code | Interrupt levels | Logical device |
|---|---|---|---|---|
| 1 | 100-107 | 4 | 10, 12 | 6 |
| 2 | 110-117 | 14 | 10, 12 | 16 |
| 3 | 120-127 | 20 | 10, 12 | 30 |
| 4 | 130-137 | 24 | 10, 12 | 31 |
| 5 | 140-147 | 30 | 10, 12 | 26 |
| 6 | 150-157 | 34 | 10, 12 | 27 |
| 7 | 160-167 | 40 | 10, 12 | 72 |
| 8 | 170-177 | 10 | 10, 12 | 73 |
| 9 | 1100-1107 | 70 | 10, 12 | 1044 |
| 10 | 1110-1117 | 44 | 10, 12 | 1045 |
| 11 | 1120-1127 | 50 | 10, 12 | 1046 |
| 12 | 1130-1137 | 54 | 10, 12 | 1047 |
| 13 | 1140-1147 | 60 | 10, 12 | 1050 |
| 14 | 1150-1157 | 64 | 10, 12 | 1051 |
| 15 | 1160-1167 | 74 | 10, 12 | 1052 |
| 16 | 1170-1177 | 75 | 10, 12 | 1053 |

How it checks against the repository:

- **Modems 1 to 6: CROSS-CHECKED.** Ranges, ident codes (4, 14, 20, 24, 30, 34) and logical
  devices (6, 16, 30, 31, 26, 27) match `ND-06.015.02 ND-100 Functional Description.md` lines
  10231-10236 and `ND-06.016.01_NORD-100_Input_Output_System.md` lines 5218-5223.
- **Modems 7 and 8:** the Functional Description gives ident codes 40 and 10 with no logical
  device, which matches the paste. The NORD-100 I/O manual puts 40 and 10 in the logical-device
  column and leaves modem 7's ident empty, which looks like a shifted column: logical device 40
  is a magnetic tape controller in `Developer/MON/Monitor Calls.md`. The paste's logical devices
  72 and 73 are listed there as "Terminal 27 or: Special synchronous modem 7" and "Terminal 28
  or: Special synchronous modem 8" (lines 26637-26641). CROSS-CHECKED, and the paste resolves
  the misprint.
- **Modems 9 to 16: NOT CONFIRMED.** Nothing else in the repository lists IOX 1100-1177 as
  modems. `Developer/MON/Monitor Calls.md` lines 27301-27308 lists logical devices 1044 to 1053
  as "Terminal 37" to "Terminal 44" with no modem alternative. They may share numbers with
  terminals the way 72 and 73 do, or the paste may differ from the manual; the repository does
  not say which.
- **Interrupt levels.** The paste and the Functional Description (10/12) agree on levels 10
  and 12 for the synchronous modem. The "LEVEL 12 (OUTPUT)" and "LEVEL 13 (INPUT)" comments in
  `HDMODRIV` belong to the HDLC-BSC/DMA driver, a different card, not to this table.
- **Both halves of a modem sit in one range.** Eight registers per modem, so the input device
  is at the base address (for modem 1, `IOX 100`) and the output device at base plus 4
  (`IOX 104`), as `S3VS-6.SYMB` has them. For modem 2 that would be `IOX 110` and `IOX 114`;
  the repository's data-field table lists only modem 1's entries, so the other modems'
  addresses are NOT CHECKED against the data fields.

**Register offsets the driver uses** (offset symbols from `SINTRAN/NPL-SOURCE/SYMBOLS/M06/N500-SYMBOLS.SYMB.TXT`
lines 980, 1145, 1370, all READ; what each register does is taken from the comments in the NPL
unless marked):

The modem has two devices, so there are two sets of registers: input at `IOX 100` and
output at `IOX 104`. `HDEV` is the first for the input data field and the second for the
output data field.

| IOX address (modem 1) | Offset symbol and value | Used for | Where |
|---|---|---|---|
| `IOX 100` | `DDR` = 0, read | Read one received character into A | `MP-P2-HASP-ETC.NPL` line 42 (`MODI1`) |
| `IOX 101` | `HDEV-3` from the output device; write | "UPDATE HARDWARE SYNCREGISTERS": write the sync-character setting. Values written (octal) are 777, 426, 462, 1026, 1062, 1226, 626 for the cases in the `MOSTO` comment (filler 377, ASCII sync, EBCDIC sync, sync on 26 / 62 / 226 received, ASCII sync with 226 between data) | `RP-P2-1.NPL` lines 1026-1035 |
| `IOX 103` | `DCONT` = 3, write, input device | Input control word. Values used: **2204** (receiver reset and clear the buffer, start a block search with 2205), **205** (arm to read the next character, "read next character if sync"), **2205** ("INITIATE BLOCK RECEIVE, SEARCH FOR SYNC"), and **0** | `MP-P2-HASP-ETC.NPL` lines 60, 63, 64, 318; `RP-P2-1.NPL` lines 986-996, 1004 |
| `IOX 105` | `DDW` = 1, write, output device | Write one character to send | `MP-P2-HASP-ETC.NPL` line 325 |
| `IOX 107` | `DCONT` = 3, write, output device | Output control word. **5** starts or continues sending ("START SENDING OF CURRENT BLOCK", and again after each byte), **0** stops | `RP-P2-1.NPL` lines 1040, 1055; `MP-P2-HASP-ETC.NPL` lines 323-328 |

This table gives only what the SINTRAN source comments say. The bit meanings (what 2204
versus 205 switch inside the card) are NOT in the SINTRAN source or the ND manuals here; they
come from the card schematic, see the next two subsections ("What the card schematic shows"
and "Sync modem 1050 card"). That reading is for the NORD-10 card and is not checked against
a real ND-100 card.

**What the card schematic shows (added 2026-11-22).** The `retrocore-ndbus` session read the
scanned NORD-10 drawing, sheet 2A50 "SYNCHRONOUS MODEM BUFFER 1050" (page 64 of
`NORD-10 drawings-Gandalf-OCR.pdf`; the OCR text of that page was invented, so it was removed from
`Reference-Manuals/10/NORD-10 drawings.md` on 2026-11-23; read the scanned page). Its full write-up is in the RetroCore repository,
`DOCS/ND_SyncModem_1050_Schematic_Reading_2026-11-22.md`. Status of each point here:

| Point | Status |
|---|---|
| The sheet is 2A50, title "SYNCHRONOUS MODEM BUFFER 1050", Norsk Data drawing dated November 1973; the serial chip is labelled COM 2601; a 7442 decoder has outputs named ODW, OSR, OCW, IDR, SCW, ISR, ICW | READ by me on the scan (page image in the OCR folder) |
| Register map: 0 IDR (read character), 1 SCW (write sync character), 2 ISR (input status), 3 ICW (input control), 5 ODW (output data), 6 OSR (output status), 7 OCW (output control); offset 4 has no decoder output | Reported by the RetroCore session. The decoder output names are READ by me; the numbering is theirs. It matches the driver's use of 100, 101, 103, 105, 107, so CROSS-CHECKED against the driver |
| SCW: bits 0-7 are the character; bit 8 = 0 loads the receive sync character, bit 9 = 0 loads the transmit fill character; all seven values `MOSTO` writes (777, 426, 462, 1026, 1062, 1226, 626 octal) decode by this rule | Reported. Not re-derived by me |
| ICW bits: 0 character interrupt enable, 1 error interrupt enable, 2 DTR and input active, 3 test loopback, 4 clear, 7 timeout enable, 8 sync-character error enable, 9 carrier error enable, 10 receiver reset pulse, 11-14 go to the COM 2601 (meaning unknown), 15 half duplex. So 2204 = reset, DTR, timeout; 2205 = the same plus interrupt; 205 = interrupt, DTR, timeout without reset | Reported. Not re-derived by me |
| OCW bits: 0 interrupt enable, 1 error interrupt enable, 2 request to send; so 5 = interrupt plus RTS | Reported |
| Answering the ident request clears the interrupt enable that fired, which is why the driver writes 205 or 5 again after every character | Reported; fits the driver loop |
| Ident code is set by a switch in bits 2-5, bits 0-1 are wired to 0, so every ident code is a multiple of 4. Modem 16's ident 75 in the pasted list cannot be set on this card | Reported. Check on the list: 75 is the only one of the 16 that is not a multiple of 4 (octal 4, 14, 20, 24, 30, 34, 40, 10, 70, 44, 50, 54, 60, 64, 74 all are), so the list entry for modem 16 may be a typo or the card may differ. NOT RESOLVED |
| The address comparator gives exactly 100-177 and 1100-1177, which is 16 modems | Reported. Agrees with the pasted list (CROSS-CHECKED) |
| The input and output status registers (IOX 102 and 106) are not read by the SINTRAN driver | CHECKED by me: no `HDEV+2` or `HDEV+6` access in `MP-P2-HASP-ETC.NPL` or `RP-P2-1.NPL` |

Important limit: this is the **NORD-10 card from 1973**. Whether the ND-100 card ND 107010
(also called ND 701) is the same design is NOT KNOWN. Still open: what the COM 2601 does
(control bits 11-14, sync hunt, flag timing), what offset 4 is, the time-out period. No COM 2601
datasheet is in the ND manuals in this repository (searched for "2601", "USART" and the AMI
S2350 part number: only an unrelated USART in the Ethernet II controller manual). The earlier
statement above that the status register and the control-word bits are "NOT documented" is
therefore out of date: they are documented by the schematic, for the NORD-10 card.

### Sync modem 1050 card - where the full reading lives (added 2026-11-22)

The register-by-register reading of the card is NOT copied here. It is in the RetroCore
repository, `DOCS/ND_SyncModem_1050_Schematic_Reading_2026-11-22.md`, written by the
`retrocore-ndbus` session from the scanned drawing (sheet 2A50) and the SMC COM 2601 datasheet.
Status of what it says, as reported to this session (not re-derived here):

- Every IOX value SINTRAN writes (the sync register values, 2204, 205, 2205, 5) decodes with the
  schematic's bit meanings. This is the main reason to trust the reading.
- ICW bits 11-14 go to the COM 2601: bits 12/11 give the data bits (00 = 8, 01 = 7, 10 = 6,
  11 = 5), bit 14 adds a parity bit, bit 13 makes it even. The parity polarity is an inference.
- After a receiver reset the chip hunts for the receive sync character and hands that character
  to the CPU, then every character after it.
- Chapter 17 of the ND-100 test program manual (`ND-830005.3`) ties the ND-100 era to the "1050
  card": same switch positions, 19200 bit/s test clock, output status bit 5 = sync transmitted,
  input status bit 7 = overrun, and status 004200 = carrier missing + overrun, which shows the
  modem status bits 10-14 read 1 when the signal is OFF.
- A first `NDBusSyncModem.cs` and a `COM2601` chip class now exist in RetroCore (reported; tests
  were still being written).

Still open (list from `retrocore-ndbus`): offset 4 of the card (no decoder output); the timeout
counter period; serial bit order and whether parity takes part in the sync compare; the chip's
power-on transmitter state; modem 16's ident 75 (not a multiple of 4); and whether the ND-100 card
wiring equals the NORD-10 drawing.

Checked in the SINTRAN source here for those gaps (2026-11-22), nothing found:
- No time-out handling in `MP-P2-HASP-ETC.NPL` (no TIMEOUT, TIMOUT or TMOUT in the file).
- The driver does not compute a CRC; it reads the two CRC characters as ordinary characters
  (MOSW states 16 and 17), so it gives no bit order.
- `S3VS-6.SYMB` has no ident 75 for the modem data fields (lines 1152, 1164 only show the IOX
  addresses). The ident table was not searched further.

**The second driver, for the DMA card** uses another register set: `HODIN`, `HOTRI`, `HOSTI`,
`HOSTO` in `RP-P2-1.NPL` lines 1100-1180 and `HDMODRIV` in `MP-P2-HASP-ETC.NPL` lines 706-810.
Offsets from the same symbol file (lines 3428-4442; values octal):

| Symbol | Value | What the source says it is |
|---|---|---|
| `BRRDR` | 0 | read; "DUMMY READ" before restarting the receiver |
| `BWPCR` | 1 | written to "UPDATE HARDWARE SYNCREGISTER" and with 107 as "SYNC AS UNDERRUN FILL CHAR" |
| `BRRSR` | 2 | name only |
| `BWSAR` | 3 | written to "UPDATE HARDWARE SYNCREGISTER" |
| `BWCHL` | 4 | written with 0 for "8 BITS BYTE" |
| `BWTDR` | 5 | write one character to send; also the "DUMMY SYNC CHAR" write |
| `BWTCR` | 7 | write 1 to "SEND SYNC", 0 to "CLEAR TSOM" (the comment's abbreviation; its meaning was not looked up) |
| `BRRTS` | 10 | read at start, and read in `HODI1` |
| `BWRTC` | 11 | receiver control: 100 "STOP RECEIVER", 105 "START AND SEARCH FOR SYN", 300 / 304 "ENABLE FOR STATUS CHANGE", 307 "ENABLE INPUT AGAIN" |
| `BRTTS` | 12 | "READ TRANSMITTER TRANSFER STATUS" (bit 10 tested) |
| `BWTTC` | 13 | transmitter control: 105 "ENABLE OUTPUT", 0 stops |

`HDMODRIV` ("DRIVER FOR HDLC - BSC/DMA") also writes `HDEV+15` (the DMA list address) and
`HDEV+13`, reads `HDEV+12`, and writes 100 to `HDEV+11` with the comment "SET DTR". It tests
status bits `BROCK` (10) and `BLOVF` (13) and reports DMA errors 164 and 237 (octal). READ;
the meaning of offset 15 is from the source's own use, not from a register document. The HDLC
interface (ND 107300) data sheet does not list registers, so the offset names above were
NOT CHECKED against the card.

```mermaid
flowchart LR
    subgraph IN["Modem 1 input, IOX 100 to 103"]
        direction TB
        R0["IOX 100 read<br/>DDR: received character"]:::read
        R1["IOX 101 write<br/>sync register<br/>written from MOSTO"]:::read
        R3["IOX 103 write<br/>DCONT: 2204, 205, 2205, 0"]:::read
    end
    subgraph OUT["Modem 1 output, IOX 104 to 107"]
        direction TB
        W1["IOX 105 write<br/>DDW: character to send"]:::read
        W3["IOX 107 write<br/>DCONT: 5 send, 0 stop"]:::read
    end
    DRV["Driver MODIN, MODUT,<br/>MOSTI, MOSTO"]:::plain
    DRV --> R0
    DRV --> R3
    DRV --> R1
    DRV --> W1
    DRV --> W3
    R0 --> LINE(["Modem and line"]):::plain
    W1 --> LINE

    classDef read fill:#4CAF50,stroke:#388E3C,stroke-width:2px,color:#000
    classDef plain fill:#2196F3,stroke:#1565C0,stroke-width:2px,color:#000
```

**Receiving one block, in IOX terms** (from `MODIN`, `MODRET`, `MOSTI` and the end-of-block
code at `MP-P2-HASP-ETC.NPL` lines 40-66 and 318-322; the interrupt level 12 comes from the
`MOSTI` code `*MCL PID`, "DISABLE DRIVER ON LEVEL 12"):

```mermaid
sequenceDiagram
    autonumber
    participant P as Program
    participant S as Set-status MOSTI
    participant C as Card IOX 100-103
    participant D as Driver MODIN
    P->>S: set terminal type, start a block
    S->>C: two dummy reads of IOX 100
    S->>C: write 2204 then 2205 to IOX 103, search for sync
    loop every character
        C-->>D: interrupt, level 12
        D->>C: read IOX 100
        D->>D: step the state machine for this terminal type
        D->>C: write 205 to IOX 103, read next character
    end
    D->>C: write 2204 to IOX 103 at end of block
    D->>P: wake the program, one finished block
```

**Sending one block, in IOX terms** (from `MOS0`, `MODUT` and `MOTMO`):

```mermaid
sequenceDiagram
    autonumber
    participant P as Program
    participant O as Set-status MOSTO
    participant C as Card IOX 104-107
    participant D as Driver MODUT
    P->>O: A = 0, start sending the current block
    O->>C: write 5 to IOX 107, start the transmitter
    loop until the buffer is empty
        C-->>D: interrupt
        D->>D: take the next byte from the ring buffer
        D->>C: write the byte to IOX 105
        D->>C: write 5 to IOX 107
    end
    D->>C: write 0 to IOX 107, buffer empty
    D->>P: wake the program
```

The sending diagram is read from the code only: whether the card needs the `5` after every
byte, or only at the start, is shown by the source (the `T:=5` before `HIT` runs for each
byte) but was not tested on a card.

### 2.2 The kernel driver finds the end of each block

The input driver `MODIN` reads one character at a time from the card (`T:=HDEV+DDR;*EXR ST`),
then jumps by a state number `MOSW` to a handler chosen by the terminal type in `TERSW`.
Each handler decides when a block is complete. Source: `MP-P2-HASP-ETC.NPL` lines 40-340.
All rows READ.

| Terminal type (value in `TERSW`) | What the handler does, in the file's own terms |
|---|---|
| 4 - IBM 3780/2780 (`IBM0`, `IBM1`, `IBM2`) | Skips SYN. Starts text mode on STX (and notes if a DLE came first, meaning transparent text). In text mode, ETB, ETX or IUS ends the text; then two block-check characters follow. IUS ends a 2780 record but the block continues; otherwise the block ends and the program is woken. A PAD ends the block outside text mode. |
| 6 - HASP workstation (`HASP0` to `HASP9`) | First two characters must be SYN or it re-syncs. Then PAD ends the block. DLE first means ACK or transparent text; SOH first means ENQ or non-transparent text. Text blocks end with ETB plus two CRC characters plus PAD. |
| 11 - IBM-3270 (`I3270`, `I3271`) | Skips SYN. STX starts text mode. ETX or ETB means two CRC characters follow. EOT means a new sync may follow. PAD ends the block. |

Other terminal types share the same driver (CDC, Univac, Siemens MSV2, VIP, Stansaab, UTS-400),
which shows the driver is a general line handler, not IBM-specific.

The control characters are defined at the top of the file in both tables: EBCDIC names
`EBSOH EBSTX EBETX EBDLE EBIUS EBETB EBEOT EBSYN EBPAD` and ASCII names `ASSOH ... ASSYN`
(`MP-P2-HASP-ETC.NPL` lines 32-36; repeated at 365-369 for the HDLC copy). READ.

What the driver does NOT do, as far as the lines above show: it does not run the IBM
conversation (who sends next, retries, job queues). It only frames blocks. Whether anything
else in the kernel does more was NOT CHECKED.

### Picture: how the driver finds the end of a block

The three diagrams are read from `MP-P2-HASP-ETC.NPL` lines 78-172 (HASP), 175-212 (2780/3780)
and 265-279 (3270). A state is the value of `MOSW`; each character read moves it on.

**HASP workstation (terminal type 6).** PAD ends the block in state 10. The CRC characters
after ETB are skipped by states 16 and 17.

```mermaid
stateDiagram-v2
    direction TB
    [*] --> S0
    S0: 0 first character
    S7: 7 second character
    S10: 10 block body
    S11: 11 after DLE
    S12: 12 after SOH
    S13: 13 transparent text
    S14: 14 DLE seen in text
    S15: 15 plain text
    S16: 16 first CRC
    S17: 17 second CRC
    End: block complete, wake the program
    S0 --> S7: SYN
    S0 --> S0: other
    S7 --> S10: SYN
    S7 --> S0: other, resync
    S10 --> End: PAD
    S10 --> S11: DLE
    S10 --> S12: SOH
    S11 --> S13: STX
    S11 --> End: other, was ACK
    S12 --> S15: STX
    S12 --> End: other, was ENQ
    S13 --> S14: DLE
    S14 --> S16: ETB
    S14 --> S13: other
    S15 --> S16: ETB
    S16 --> S17: any
    S17 --> End: any
    End --> [*]
```

**IBM 3780/2780 (terminal type 4).** IUS ends a 2780 record but the block goes on; ETB or ETX ends the block.

```mermaid
stateDiagram-v2
    direction TB
    [*] --> Wait
    Wait: outside text, SYN skipped
    Text: text mode, after STX
    BCC1: first block check character
    BCC2: second block check character
    End: block complete, wake the program
    Wait --> Text: STX
    Wait --> End: PAD
    Text --> BCC1: ETB, ETX or IUS
    BCC1 --> BCC2: any
    BCC2 --> Wait: IUS, record ends, block continues
    BCC2 --> End: ETB or ETX
    End --> [*]
```

**IBM-3270 over bisync (terminal type 11).**

```mermaid
stateDiagram-v2
    direction TB
    [*] --> Start
    Start: waiting, SYN skipped
    Text: text mode, after STX
    CRC: two CRC characters
    End: block complete, wake the program
    Start --> Text: STX
    Start --> Start: EOT, new sync may follow
    Start --> End: PAD
    Text --> CRC: ETX or ETB
    CRC --> End: after the CRC
    End --> [*]
```

NOTE on the last diagram: the source sets state 1 after ETX or ETB, and states 1 and 2 are
the same handlers the 3780 uses (`IBM1`, `IBM2`). The "two CRC characters" step is drawn
from the comment "ETX/ETB : 2 CRC WILL FOLLOW" at line 101701. What happens exactly after the
CRC was not traced, so the last arrow is the least certain one.

### 2.3 Output side

`MODUT` takes bytes from a ring buffer (`CALL TDBGET`), writes them to the card (`HDEV+DDW`),
and sets a time-out (`MP-P2-HASP-ETC.NPL` lines 323-340). READ.
Output set-status (`MOSTO`, `RP-P2-1.NPL` lines 1026-1056) can: clear the buffer, start
sending the block, choose to send 377 filler bytes, choose the ASCII or EBCDIC sync character,
and "synchronize on" a received sync value. READ.

### 2.4 The terminal type is chosen by a set-status call

`MOSTI` ("SET STATUS FOR MODEM INPUT", `RP-P2-1.NPL` lines 946-1000): a value from 0 to 14
picks the terminate condition; negative values read the state, start a block receive, or
clear the buffer. The table in the comment: 4 = IBM-3780/2780, 6 = HASP WS, 11 = IBM-3270
(and CDC, Univac, MSV2, VIP, BTH/VIP7700, Stansaab, UTS-400). READ.

The same names (`MOSTI MOTRI MOSTO MOTRO MOTMO MOTMI`) appear with the same addresses
in the symbol tables `SINTRAN/NPL-SOURCE-2/BOUT-6.SYMB` lines 1861-1862 and 2357-2358.
CROSS-CHECKED (two files).

### 2.5 How a user program reaches the driver

| Step | Source and check | Status |
|---|---|---|
| Every device has a data field. Offset 7 is `IOTRANS` - "Called from INBT/OUTBT to transfer". Offset 11 (octal) is `SETDV` - "IOSET routine". | `Operations/SINTRAN/ND-60112-01-EN ... Appendix A ...md` lines 811-812 (generic layout). | READ |
| The modem data field fills those slots: input `MOTRI;TEXIT;MOSTI;UDMO1;0`, output `MOTRO;TEXIT;MOSTO;IDMO1;0`. Read slot by slot they are IOTRANS, STDEV, SETDV, DFOPP (the other direction's field: input points at `UDMO1`, output at `IDMO1`) and a spare. The slot order and the opposite-field pairing match the layout above. | `S3VS-6.SYMB` lines 1154 and 1166, against Appendix A lines 815-818. | READ, and the layout match is a CROSS-CHECK |
| So ordinary byte and block reads and writes on the modem's logical device reach `MOTRI` and `MOTRO`; the set-status routines sit in the `SETDV` ("IOSET") slot. | Follows from the two rows above. | NAME ONLY - the monitor-call code that picks these slots was not traced |
| The monitor call `DeviceControl` has the old name `IOSET` (141B) and "Sets control information for a character device". | `Developer/MON/Monitor Calls.md` lines 2454 and 6052-6058. | READ. That it ends up in `MOSTI`/`MOSTO` is NAME ONLY |
| `InUpTo8Bytes` and `OutUpTo8Bytes` may be used on "terminals, internal devices, TADs, HDLCs, and synchronous modems". | `Developer/MON/Monitor Calls.md` lines 14489 and 17287. | READ |
| `DeviceFunction` (MAGTP, 144B) is described as for floppy disks, magnetic tapes, Versatec plotters and SCSI streamers; it is not described for modems. | `Developer/MON/Monitor Calls.md` line 6146 onward. | READ |
| Logical device 6 is "Synchronous modem 1", 16 is "Synchronous modem 2", and 22 is "Versatec printer/plotter 1 on DMA, or: IBM communication". | `Developer/MON/Monitor Calls.md` lines 26560-26600 (Appendix B). | READ |

So the answer to "was it a monitor call?" is: the data moved through the normal device I/O
monitor calls on a logical device number, and the set-status step corresponds to the
`DeviceControl` / IOSET call by name. No monitor call dedicated to bisync was found.

### Picture: from job to wire (Way A)

```mermaid
flowchart TB
    U["User types<br/>@APPEND-REMOTE host,file"]:::read
    Q["Local batch queue<br/>file needs read access for RT"]:::read
    E["Emulator program<br/>foreground, started by SYSTEM"]:::missing
    M["Monitor calls on a logical device<br/>byte and block I/O<br/>DeviceControl = IOSET 141B"]:::name
    DF["Device data field<br/>IOTRANS, STDEV, SETDV, DFOPP"]:::read
    DR["Driver routines<br/>MOTRI MOTRO MOSTI MOSTO<br/>MODIN MODUT"]:::read
    HW["Modem card<br/>IOX 100 in, IOX 104 out"]:::read
    L["Line to the IBM host"]:::plain
    U --> Q --> E
    E -->|"what the emulator calls: NOT CHECKED"| M
    M -->|"names match, code not traced"| DF
    DF --> DR --> HW --> L

    classDef read fill:#4CAF50,stroke:#388E3C,stroke-width:2px,color:#000
    classDef name fill:#FFA726,stroke:#F57C00,stroke-width:2px,color:#000
    classDef missing fill:#F44336,stroke:#C62828,stroke-width:2px,color:#000
    classDef plain fill:#2196F3,stroke:#1565C0,stroke-width:2px,color:#000
```

### Picture: the two data fields of one modem

Input and output are two data fields that point at each other (slot `DFOPP`).
Source: `S3VS-6.SYMB` lines 1154 and 1166 against Appendix A lines 815-818.

```mermaid
flowchart TB
    subgraph IN["IDMO1 - modem input"]
        direction TB
        I1["hardware IOX 100"]:::read
        I2["interrupt routines MODIN, MODI1"]:::read
        I3["timer MOTMI"]:::read
        I4["IOTRANS = MOTRI"]:::read
        I5["STDEV = TEXIT"]:::read
        I6["SETDV = MOSTI<br/>terminal type, clear, start receive"]:::read
        I7["buffer MIBU1"]:::read
    end
    subgraph OUT["UDMO1 - modem output"]
        direction TB
        O1["hardware IOX 104"]:::read
        O2["interrupt routine MODUT"]:::read
        O3["timer MOTMO"]:::read
        O4["IOTRANS = MOTRO"]:::read
        O5["STDEV = TEXIT"]:::read
        O6["SETDV = MOSTO<br/>sync character, filler, start send"]:::read
        O7["buffer MOBU1"]:::read
    end
    I1 ~~~ I2 ~~~ I3 ~~~ I4 ~~~ I5 ~~~ I6 ~~~ I7
    O1 ~~~ O2 ~~~ O3 ~~~ O4 ~~~ O5 ~~~ O6 ~~~ O7
    IN <-->|"DFOPP: opposite field"| OUT

    classDef read fill:#4CAF50,stroke:#388E3C,stroke-width:2px,color:#000
    classDef name fill:#FFA726,stroke:#F57C00,stroke-width:2px,color:#000
    classDef missing fill:#F44336,stroke:#C62828,stroke-width:2px,color:#000
    classDef plain fill:#2196F3,stroke:#1565C0,stroke-width:2px,color:#000
```

### 2.6 The emulator program

| Claim | Source and check | Status |
|---|---|---|
| The IBM emulators are separate software packages: ND-10030 IBM 2780/3780 (manual ND-60.067), ND-10028 IBM HASP Work Station, ND-10063 IBM HASP Work Station DMA, ND-10016 IBM 3270 (manual ND-60.114). The RJE ones together with the interactive ones are called NORD Intelligent Data Terminals (IDT). | `Reference-Manuals/ND-60.134.2 EN SINTRAN III Communication Guide.md` chapter 3.1. | READ |
| An emulator is loaded and started as a foreground program by user SYSTEM; any user may then append jobs to a batch queue. | Same chapter. | READ |
| Two ways to send jobs: from the emulator's own remote batch console (normally terminal 2; files are not queued), or with `@APPEND-REMOTE <remote computer>,<input file>` (jobs are queued locally; the file needs read access for user RT). | Same chapter, 3.1 and 3.2. | READ |
| The HASP emulator has its own patch numbers, IDT-48 and IDT-70, needed together with a kernel HASP-DMA patch. | `DISK23.IMG` in the software archive, reports SIN-H 83 B and SIN-H 148 B; read as raw bytes (the image does not open as NDFS). Details in the hub page. | READ |
| What the emulators do on the wire beyond the framing above (the HASP multi-leaving exchange, the 2780/3780 handshake, retries) | The manuals ND-60.067 and ND-60.114 are not in this repository, and no emulator program has been found or opened. | NOT CHECKED |

### Picture: sending a job (Way A), as the manual describes it

```mermaid
sequenceDiagram
    autonumber
    participant U as User
    participant Q as Local batch queue
    participant E as Emulator, foreground
    participant D as Modem driver
    participant H as IBM host
    Note over E: Started by user SYSTEM from the remote batch console, normally terminal 2
    U->>Q: @APPEND-REMOTE host,file
    Note over Q: Job queued locally. File must be readable by user RT.
    E->>Q: takes the next job
    E-->>D: byte and block I/O on the modem logical device
    D-->>H: bisync blocks
    H-->>D: bisync blocks
    D-->>E: one finished block per wake-up
    Note over E,H: The conversation between E and H (handshake, retries, job numbers) is NOT CHECKED. The emulator program was not found.
```

Steps 1 and 2 come from the Communication Guide. The dotted arrows rest on the driver
source, not on a description of the emulator.

### 2.7 Real faults recorded on the wire

From `DISK23.IMG` (SINTRAN H patch reports, text read; not run):

- **SIN-H 148 B:** a HASP DMA workstation sometimes got SYN (octal 062) as the first character of an input record, went to a format error, sent 4 PAD characters, and the IBM side answered NAK (octal 075) on time-out. The given cause is the way the maximum read length from a `MAGTP` call was picked up. READ
- **SIN-H 83 B:** the IBM side answered too fast, so the driver timed out waiting for ACK; turning the line around at user level was too slow, so it moved into the driver. READ

These agree with the driver above: SYN, PAD and ACK/NAK are the characters the state machine handles. CROSS-CHECKED (patch text and NPL, two independent sources).

### Picture: the SIN-H 148 B fault

```mermaid
sequenceDiagram
    autonumber
    participant H as IBM host
    participant D as HASP DMA driver
    participant E as HASP emulator
    H->>D: record that starts with SYN, octal 062
    D->>E: SYN arrives as the first character of the record
    E->>E: format error, FORMERR
    E->>H: 4 PAD characters
    Note over H: no valid answer in time
    H->>E: NAK, octal 075, on timeout
    Note over D,E: Reported cause: the maximum read length<br/>returned from a MAGTP call was picked up the wrong way.<br/>Fix: always read the maximum word count, IMAXW.<br/>Text read from DISK23.IMG, not run.
```

## 3. Way B - SNA 3270

| Claim | Source and check | Status |
|---|---|---|
| A program `SNA-3270-SW-C032:PROG` (249,856 bytes, user UTILITY, created 1989-07-21) is on the SINTRAN disk images, 9 of 41 listed. | `ndtool --stat` on `tor-disk.img` and `COPYTEST.IMG`; file hashes. See `Reverse-Engineering/README.md`. | READ |
| Its text calls itself an "SNA 3270 Operator Guide" and talks of "LU-SSCP session", IBM "Sense" codes, and a separate "SNA Gateway module"; error text names XMSG and XROUT errors. | Printable strings read from the file (offsets 0x28440, 0x32af7, 0x38d20 and others). | READ (strings only) |
| The gateway module is not on any of the listed images. | Name search of 41 images and the 1,140-image floppy archive. | READ, with the gaps listed in the hub page |
| That the emulator reaches the gateway over XMSG, and how SNA is carried on the line | Inferred from error-message text only. The program's code was not read. | NOT CHECKED |

### Picture: what the SNA program says it talks to

```mermaid
flowchart LR
    T["User terminal<br/>keys CLR, ERASE FIELD, EOF, ATTENTION"]:::plain
    P["SNA-3270-SW-C032<br/>text: Operator Guide, LU-SSCP, Sense codes"]:::read
    X["XMSG and XROUT<br/>named in error text"]:::name
    G["SNA Gateway module<br/>name SNAGATE1 seen in the program<br/>NOT FOUND"]:::missing
    H(["IBM host over SNA"]):::plain
    T --> P
    P -->|"link kind inferred from error text"| X
    X --> G --> H

    classDef read fill:#4CAF50,stroke:#388E3C,stroke-width:2px,color:#000
    classDef name fill:#FFA726,stroke:#F57C00,stroke-width:2px,color:#000
    classDef missing fill:#F44336,stroke:#C62828,stroke-width:2px,color:#000
    classDef plain fill:#2196F3,stroke:#1565C0,stroke-width:2px,color:#000
```

SNA (SDLC) is a different line protocol from bisync. No SDLC was found in the NPL source. The bisync driver in section 2 is therefore not the carrier of way B. NOT CHECKED beyond this.

## 4. What this document does not prove

1. How the emulator programs drive the host conversation. Their code is not found.
2. That `DeviceControl` reaches `MOSTI`/`MOSTO` (names match; code not traced).
3. Anything about the SNA protocol path of the `SNA-3270` program.
4. Which SINTRAN versions contain which of these drivers beyond the two NPL trees read here. Which tree is which version was not re-checked.
5. The Release Information tables that list "HASP DMA interface" counts and Remote Job Entry queues were seen as lines only (for example N version line 516 and 550), not read in context.

## 5. How to close the gaps

- Find manuals ND-60.067 (2780/3780) and ND-60.114 (3270): they describe the emulators' wire behaviour.
- Open `SNA-3270-SW-C032:PROG` in Ghidra (the copy in `Reverse-Engineering`) and read what it calls.
- Trace the monitor-call dispatch for IOSET (141B) to the `SETDV` slot in the NPL.
- Find the HASP emulator program itself, using the patch names IDT-48 and IDT-70.
