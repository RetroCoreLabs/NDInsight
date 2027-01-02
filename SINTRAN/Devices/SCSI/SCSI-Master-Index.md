# SCSI in SINTRAN III - index and quick reference

Where to read about SCSI in SINTRAN III, with the tables one needs most often: SCSI commands, SINTRAN function codes, sense keys and controller registers,
then answers to common questions and a list of what an emulated SCSI device and controller must do. Taken from the driver source in
`SINTRAN/NPL-SOURCE/NPL/` (`IP-P2-SCSI-*.NPL`); line numbers on this page are lines of those files.

---

## Quick Navigation

| Topic | Document | Key Information |
|-------|----------|-----------------|
| **Using SCSI storage** | [SCSI-STORAGE-UNDER-SINTRAN.md](SCSI-STORAGE-UNDER-SINTRAN.md) | Operator guide: names, IDs, sizes, setup, tapes, backup, optical, CD-ROM |
| **Commands Overview** | [SCSI-Commands-Analysis.md](SCSI-Commands-Analysis.md) | The SCSI commands used, with formats |
| **Optical Disks** | [SCSI-Optical-Commands-Addendum.md](SCSI-Optical-Commands-Addendum.md) | CCRWO recovery, WORM handling |
| **INQUIRY** | [SCSI-INQUIRY-Analysis.md](SCSI-INQUIRY-Analysis.md) | Which device types are accepted; the vendor name is not checked |
| **Interrupt mode** | [SCSI-C#-Implementation-Guide.md](SCSI-C%23-Implementation-Guide.md) | What the controller must do at each interrupt |
| **Disk and streamer driver** | [IP-P2-SCSI-DISK.md](IP-P2-SCSI-DISK.md) | `SCSDISK`, `SCSTREAM`, `CTRSCSI`, `SCSID` |
| **Optical Driver** | [IP-P2-SCSI-OPDI.md](IP-P2-SCSI-OPDI.md) | `SCOPTICAL` |
| **Low-Level Protocol** | [IP-P2-SCSI-DRIV.md](IP-P2-SCSI-DRIV.md) | NCR 5386 protocol driver |
| **Hardware Interface** | [nd-scsi-3201.md](nd-scsi-3201.md), [SCSI-controller.md](SCSI-controller.md) | IOX registers, the card |
| **Disc format** | [scsi-disk-format.md](scsi-disk-format.md) | The control record in the last block |
| **Mounting a disc** | [SCSI-ENTER-DIRECTORY-COMPLETE.md](SCSI-ENTER-DIRECTORY-COMPLETE.md) | ENTER-DIRECTORY step by step |

---

## Table of Contents

1. [Quick Reference](#quick-reference)
2. [Common questions](#common-questions)
3. [What an emulated device and controller must do](#what-an-emulated-device-and-controller-must-do)
4. [Symptoms and causes](#symptoms-and-causes)
5. [Source files](#source-files)
6. [Glossary](#glossary)

---

## Quick Reference

### SCSI Commands by Category

Formats and details are in [SCSI-Commands-Analysis.md](SCSI-Commands-Analysis.md). The opcodes are from the arrays `SCSF1` (disc) and `SCSF2` (tape)
in `IP-P2-SCSI-DISK.NPL` lines 1451-1469.

**All devices**

| Opcode | Name | Function |
|:------:|:-----|:---------|
| 0x00 | TEST UNIT READY | Check device status |
| 0x03 | REQUEST SENSE | Get error details |
| 0x08 | READ(6) | Read data (6-byte CDB) |
| 0x0A | WRITE(6) | Write data (6-byte CDB) |
| 0x12 | INQUIRY | Device identification |
| 0x15 | MODE SELECT(6) | Set device parameters |
| 0x16 | RESERVE | Reserve the device |
| 0x17 | RELEASE | Release the device |
| 0x1A | MODE SENSE(6) | Query device parameters |

**Discs**

| Opcode | Name | Function |
|:------:|:-----|:---------|
| 0x04 | FORMAT UNIT | Format disk |
| 0x0B | SEEK(6) | Position head |
| 0x25 | READ CAPACITY(10) | Get disk size |
| 0x2E | WRITE AND VERIFY(10) | Write with verification |
| 0x2F | VERIFY(10) | Verify; with BYTCHK also compare the media with the buffer |
| 0x2A | WRITE(10) | Only in the write recovery of the optical driver |

**Tapes**

| Opcode | Name | Function |
|:------:|:-----|:---------|
| 0x01 | REWIND | Rewind to beginning |
| 0x05 | READ BLOCK LIMITS | Query tape block sizes |
| 0x10 | WRITE FILEMARKS | Write EOF marks |
| 0x11 | SPACE | Space blocks/filemarks |
| 0x13 | VERIFY(6) | Verify tape data |
| 0x19 | ERASE | Erase tape |
| 0x1B | START/STOP UNIT (LOAD/UNLOAD) | Load, unload, retension |

### SINTRAN Function Codes

**The numbers are octal**, as in the source: function 74 is 60 decimal. They are in bits 0-5 of `ABFUN`; the LUN is in bits 6-8.

**Functions of all three drivers** (disc, optical, streamer)

| Function (octal) | Description |
|:--------:|:------------|
| 0 | READ |
| 1 | WRITE |
| 2 | READ PARITY (verify) |
| 3 | COMPARE |
| 34 | RESERVE DEVICE |
| 35 | RELEASE DEVICE |
| 37 | READ EXTENDED STATUS (the sense data) |
| 42 | READ FORMAT: INQUIRY, then READ CAPACITY or READ BLOCK LIMITS |
| 73 | TEST UNIT READY |
| **74** | **EXECUTE USER SPECIFIED SCSI COMMAND BLOCK** |
| 75 | INQUIRY (read device type) |

**Discs** (`SCSDISK`, lines 130-152)

| Function (octal) | Description |
|:--------:|:------------|
| 4 | SEEK (also in the optical driver) |
| 6 | PRIORITY SELECT (dummy) |
| 36 | READ DISK LAYOUT RECORD |
| 41 | FORMAT |
| 43, 44 | READ / WRITE in the control area |
| 60-63 | READ, WRITE, READ PARITY, COMPARE with double disc address (also in the optical driver) |

**Streamers** (`SCSTREAM`, lines 475-503)

| Function (octal) | Description |
|:--------:|:------------|
| 7 | ERASE |
| 10 | ADVANCE THROUGH EOF |
| 12 | WRITE EOF |
| 13 | REWIND |
| 16 | ADVANCE RECORDS |
| 17 | UNLOAD |
| 20 | READ STATUS (TEST UNIT READY) |
| 23 | SELECT DENSITY |
| 24 | READ LAST STATUS |
| 25 | READ TAPE STATUS (error counters) |
| 30 | LOAD |
| 31 | RESET DEVICE (bus device reset) |
| 46 | RETURN INTERFACE TYPE (3 = SCSI streamer) |
| 54 | COPY |
| 70 | RETENSION |
| 76 | ADVANCE TO END OF RECORDED AREA |

The magnetic tape driver (`IP-P2-SCSI-MAGTP.NPL`) has more: 11 reverse through EOF, 14 write skip, 15 reverse record, 26 and 27 read and write byte
records, 50 and 51 multiple records, 60-63 and 66 double amount. Its function 46 returns 2.

### Sense Keys Quick Reference

| Key | Name | What SINTRAN does |
|:---:|:-----|:--------------|
| 0x0 | NO SENSE | |
| 0x1 | RECOVERED ERROR | the streamer driver counts it |
| 0x2 | NOT READY | |
| 0x3 | MEDIUM ERROR | the streamer driver counts it |
| 0x4 | HARDWARE ERROR | |
| 0x5 | ILLEGAL REQUEST | |
| **0x6** | **UNIT ATTENTION** | **forces a new INQUIRY** (`IP-P2-SCSI-DISK.NPL` lines 1210-1212), and a retry |
| 0x7 | DATA PROTECT | |
| **0x8** | **BLANK CHECK** | the optical driver writes the rest of the blocks (see [Q6](#q6-how-does-ccrwo-optical-recovery-work)) |
| 0xA | COPY ABORTED | special handling for COPY in the streamer driver (`12` octal, line 702) |
| 0xB | ABORTED COMMAND | retry (`13` octal, lines 374 and 705) |
| 0xE | MISCOMPARE | |

Names are from the SCSI standard. In the same byte of the sense data, bit 7 is filemark (EOF), bit 6 end of medium (EOM) and bit 5 wrong length (ILI).
The code tests them so (lines 751-753; `IP-P2-SCSI-MAGTP.NPL` lines 376-391). The comment at the head of `SCSID` (lines 1090-1096) has EOF and ILI the other way round.

### Register Quick Reference

#### WCONT Register (Control)

| Bit | Name | Function |
|:---:|:-----|:---------|
| 0 | Enable Interrupt | Enable level 11 interrupts |
| 2 | Active | Controller active |
| 3 | Test | Test mode |
| 4 | Clear Device | Reset the SCSI controller |
| 5 | DMA Enable | Enable ND-100 DMA |
| 6 | Write ND-100 memory | Direction: from the SCSI bus to memory |
| 10 | Reset SCSI Bus | Reset all devices |

**Common values:** `0` = clear, written at the start of each interrupt; `5` = active with interrupts (bits 0 and 2); `20` octal = clear device (bit 4).

#### RSTAU Register (Status)

| Bit | Name | Meaning |
|:---:|:-----|:--------|
| 0 | Interrupt enabled | From WCONT bit 0 |
| 2 | Busy | Operation in progress |
| 5 | Reset on SCSI bus | Bus reset detected, gives interrupt |
| 9 | NCR interrupt | The NCR 5386 has something to report (`NCRIT=11` octal in the source) |
| 11 | BERROR | DMA error |

**Reference:** [nd-scsi-3201.md](nd-scsi-3201.md), [SCSI-controller.md](SCSI-controller.md), [SCSI-C#-Implementation-Guide.md](SCSI-C%23-Implementation-Guide.md)

---

## Common questions

### Q1: Can applications send INQUIRY commands?

Yes, in two ways.

**Function 74, user specified command.** The caller builds a 12-byte SCSI command block and calls `SCSID` with `ABFUN=74` (octal), the address of the command block in `ABPA2`, the
byte count in `ABPA3` and the data buffer in `MEMAD`. The driver copies the 12 bytes (`GUSCB`, lines 1385-1392) and sends them. Any SCSI command can be sent this way.
For INQUIRY the block is `12 00 00 00 24 00` and six zero bytes (hex).

**Function 75, INQUIRY.** The driver builds the command itself. Function 42 also reads the size: READ CAPACITY for a disc, READ BLOCK LIMITS for a tape.

**Reference:** `IP-P2-SCSI-DISK.NPL` lines 1121-1123, 1216-1314;
[SCSI-Commands-Analysis.md](SCSI-Commands-Analysis.md) "Custom SCSI Command Support"

### Q2: Are there vendor restrictions?

Not in the driver. It uses only the device type in byte 0 of the INQUIRY data (`IP-P2-SCSI-DISK.NPL` lines 1216-1314):

- 0, 3 and 4: direct access, READ CAPACITY is done;
- 1: tape, READ BLOCK LIMITS is done;
- 177 octal: error `NOLUN`, no such unit.

Vendor (bytes 8-15), product (bytes 16-31) and revision (bytes 32-35) are not looked at. More in [SCSI-INQUIRY-Analysis.md](SCSI-INQUIRY-Analysis.md).

The record size from READ CAPACITY must be a power of 2, otherwise the error is `ILRCS` (illegal record size).

### Q3: What happens when WCONT is set to 5?

Bits 0 and 2 are set: interrupt enabled, active. The driver then waits for an interrupt from the SCSI chip. When it comes (`RSTAU` bit 9), the routine
`SCINT` (`IP-P2-SCSI-DRIV.NPL` lines 123-188) writes 0 to `WCONT`, reads `RAUXS` and `RITRG`, sets up the chip for the next phase, and writes 5 again, together with the direction bits if data is to be moved.
This is repeated for each phase. The controller must not do the whole SCSI command at once. A 5 with no transfer set up only means wait.

**Reference:** [SCSI-C#-Implementation-Guide.md](SCSI-C%23-Implementation-Guide.md)

### Q4: What SCSI commands must a device know?

- **All:** TEST UNIT READY, REQUEST SENSE (extended format), INQUIRY, READ(6), WRITE(6), MODE SENSE(6), MODE SELECT(6), RESERVE, RELEASE.
- **Disc (type 0):** READ CAPACITY(10) also. VERIFY(10), SEEK(6), WRITE AND VERIFY(10) and FORMAT UNIT for the functions that use them.
- **Optical (type 4):** READ CAPACITY(10), VERIFY(10) with BYTCHK, WRITE(10), and the sense key BLANK CHECK.
- **Tape (type 1):** READ BLOCK LIMITS, REWIND, SPACE, WRITE FILEMARKS; ERASE and START/STOP UNIT for the functions that use them.

### Q5: Which interrupts does the driver expect?

One for selection (arbitration is part of it), one each time the device asks for a new phase, one for a disconnect, and one for a reconnect.
Details in [SCSI-C#-Implementation-Guide.md](SCSI-C%23-Implementation-Guide.md).

### Q6: How does CCRWO optical recovery work?

`CCRWO` (`IP-P2-SCSI-OPDI.NPL` lines 299-329) is, by its comment, the "routine to recover aborted write operation". A write to an optical disc may stop after some of the blocks. The same blocks
cannot always be written again, so the driver finds out how far it came:

1. It sends VERIFY(10) with BYTCHK (command word 27402 octal) for all the blocks, as a user specified command (function 74).
2. If the device answers with the sense key BLANK CHECK (the routine tests for 100010 octal), the information bytes in the sense data hold the address of the first blank block.
3. It sends WRITE(10) (25000 octal) for the rest, from that block on, with the memory address moved forward.

Example: a write of blocks 1000-1099 stops at 1020. The verify gives BLANK CHECK with 1020, and blocks 1020-1099 are written.

An emulated optical disc must therefore know which blocks are written, give BLANK CHECK for a blank block in VERIFY, and put the exact block number in the information bytes.

**Reference:** [SCSI-Optical-Commands-Addendum.md](SCSI-Optical-Commands-Addendum.md) "CCRWO Recovery"

### Q7: What sense key triggers re-initialization?

Key 6, UNIT ATTENTION (`IP-P2-SCSI-DISK.NPL` lines 1210-1212):

```npl
IF T:=17/\A-6=0 THEN
   T:=SUTYP BZERO 5SCIN=:SUTYP       % FORCE INQUIRY
FI
```

The flag 5SCIN is cleared, and INQUIRY with READ CAPACITY or READ BLOCK LIMITS is done again. A device gives this key after power on, after a
reset, and when the medium is changed.

---

## What an emulated device and controller must do

The drivers can be checked with these cases.

| Case | What the device or controller must give |
|---|---|
| TEST UNIT READY | status GOOD (0x00), no data phase |
| INQUIRY | byte 0 = device type (0x00 disc, 0x01 tape, 0x04 write-once optical), additional length in byte 4, 31 for a 36-byte answer |
| READ CAPACITY | 8 bytes, big-endian: last block address, block size |
| READ BLOCK LIMITS | 6 bytes: 0, maximum block length (3 bytes), minimum block length (2 bytes); equal lengths = fixed block mode |
| Error | status CHECK CONDITION (0x02), then sense data on REQUEST SENSE |
| Sense data | extended format: byte 0 = 0x70 (0xF0 if the information bytes are valid), byte 2 = key and flags, bytes 3-6 information, byte 7 = additional length. Another format gives the error `ILSEN` (`IP-P2-SCSI-DISK.NPL` lines 1199-1207) |
| Undefined opcode | key 5, ILLEGAL REQUEST, additional sense code 0x20 |
| Device reserved by another initiator | status RESERVATION CONFLICT (0x18) |
| VERIFY with BYTCHK, data differ | key 0xE, MISCOMPARE |
| VERIFY of a blank block on an optical disc | key 8, BLANK CHECK, block number in the information bytes |
| Write to a written block on write-once media | an error, the old data unchanged |
| Filemark read on tape | bit 7 in sense byte 2 |
| End of tape | bit 6 in sense byte 2 |
| SPACE with a negative count | move backwards |
| Streamer function 25 | the driver returns its counters for read and write errors and sets them to 0; the device has no part in it |
| Interrupt mode | one interrupt at each step, see [SCSI-C#-Implementation-Guide.md](SCSI-C%23-Implementation-Guide.md) |

---

## Symptoms and causes

| Symptom | Cause |
|---|---|
| Nothing more happens after the first interrupt | The controller ran the whole SCSI command when `WCONT` was written, or gave no interrupt for a later phase |
| `NOT EXTENDED SENSE` (`ILSEN`) | Sense data not in extended format |
| `NO SUCH LUN` | INQUIRY answered with device type 177 octal (0x7F) |
| The driver does INQUIRY again and again | The device never stops giving UNIT ATTENTION. The key must be given once |
| Wrong disc size or block address | Fields in SCSI commands and answers are big-endian |
| Writes to an optical disc are not recovered | No BLANK CHECK in VERIFY(10), or a wrong block number in the information bytes |
| Tape read does not stop at a filemark | Bits 5-7 in sense byte 2 not set |
| ENTER-DIRECTORY stops with error 243B | See [SCSI-ENTER-DIRECTORY-COMPLETE.md](SCSI-ENTER-DIRECTORY-COMPLETE.md) |

---

## Source files

| File | Size | Purpose | Analysis Document |
|------|------|---------|------------------|
| **IP-P2-SCSI-DISK.NPL** | ~1,549 lines | Main disk/tape driver | [IP-P2-SCSI-DISK.md](IP-P2-SCSI-DISK.md) |
| **IP-P2-SCSI-DRIV.NPL** | ~920 lines | NCR 5386 protocol driver | [IP-P2-SCSI-DRIV.md](IP-P2-SCSI-DRIV.md) |
| **IP-P2-SCSI-OPDI.NPL** | ~333 lines | Optical disk driver | [IP-P2-SCSI-OPDI.md](IP-P2-SCSI-OPDI.md) |
| **IP-P2-SCSI-MAGTP.NPL** | ~524 lines | Magnetic tape driver | none |

The magnetic tape driver (`SCMAGTAPE`) is another driver than the streamer driver (`SCSTREAM`) in the disk file.

**IP-P2-SCSI-DISK.NPL:**
- Lines 80-123: CTRSCSI (General SCSI controller entry)
- Lines 154-427: SCSDISK (Disk driver with elevator algorithm)
- Lines 505-1045: SCSTREAM (Tape streamer driver)
- Lines 1100-1547: SCSID (Low-level SCSI device driver)
- Line 1122: Function 74 handling (user CDB execution)
- Lines 1186-1214: REQUEST SENSE handling
- Lines 1216-1314: INQUIRY routine
- Lines 1359-1364: REQUEST SENSE CDB builder
- Lines 1451-1469: SCSF1/SCSF2 command mapping arrays

**IP-P2-SCSI-DRIV.NPL:**
- Lines 25-63: IOX register symbol definitions
- Lines 123-188: SCINT interrupt handler
- Lines 376-397: SELEC activation routine
- Lines 659-700: NEWPH, new phase

**IP-P2-SCSI-OPDI.NPL:**
- Lines 10-28: Optical disk function list
- Lines 111-124: MODE SELECT for optical
- Lines 299-329: CCRWO recovery routine

---

## Glossary

| Term | Meaning |
|------|---------|
| **ASC** | Additional Sense Code - detailed error code |
| **ASCQ** | Additional Sense Code Qualifier - more detail |
| **BYTCHK** | Byte Check - verify data in VERIFY command |
| **CDB** | Command Descriptor Block - SCSI command packet |
| **CCRWO** | Routine in the optical driver that recovers an aborted write |
| **LBA** | Logical Block Address - block number on disk |
| **LUN** | Logical Unit Number - subunit under SCSI device |
| **MO** | Magneto-Optical - rewritable optical disk |
| **NCR 5386** | SCSI protocol chip used in ND-100 |
| **RAUXS** | Read Auxiliary Status - NCR 5386 register |
| **RITRG** | Read Interrupt Register - NCR 5386 register |
| **RSTAU** | Read Status - controller status register |
| **SCINT** | SCSI Interrupt handler routine |
| **SCSID** | SCSI Device driver routine |
| **WCONT** | Write Control - controller control register |
| **WORM** | Write Once Read Many - write-once optical |
