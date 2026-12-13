# Device interrupts: from the interrupt to the driver, and how to break on it (K05, L07, M06)

How SINTRAN finds the driver when a terminal, disk, floppy or HDLC card interrupts, where that code is
in each version, and the breakpoint that stops on **one** device and nothing else.

All numbers are octal unless marked otherwise. Read from the carved images and tested on running systems
(section 7). The same for monitor calls is in [document 35](35-MON-CALL-LEVEL-AND-PAGE-TABLE.md).

## 1. The short answer

Every device has a **device block** (a datafield) in memory. Register **B** points to it for as long as the driver runs.
The word just before the block, **B-1**, holds the address where the driver goes on at the next interrupt.

To stop on a device: break where the interrupt code jumps to the driver, with the level and B as the condition.

| Version | Break at, level 10, 12, 13 | Break at, level 11 |
|---|---|---|
| K05 | `027462` = `0x2F32` | `027462` = `0x2F32` |
| L07 | `033535` = `0x375D` | `032001` = `0x3401` |
| M06 | `033743` = `0x37E3` | `032001` = `0x3401` |

Condition: `PIL == 13 && B == 075450` (here HDLC 1 input on L07). `PIL` is decimal, a number with a leading 0 is octal.
To read where the driver goes on, read the word at B-1 through the data page table, for example `dspace:0x7B27@13`.

## 2. Which level a device uses

| Level (decimal) | Used for |
|---|---|
| 10 | Output to terminals, paper tape punch, some printers |
| 11 | Disk, floppy, magnetic tape, SCSI |
| 12 | Input from terminals, HDLC **output**, ND-500 |
| 13 | Clock, HDLC **input**, bus extender, Octobus |

All run in page table 12 (MPIT, image `026-S3IMPIT`), except level 11 on L07 and M06, which runs in page table 15
(IPIT, image `066-S3IIPIT`). On K05 level 11 is in MPIT too.

## 3. How the kernel does it

1. The driver waits by calling `ID10`, `ID11`, `ID12` or `ID13`. That routine stores the return address (register L) in
   B-1 and gives up the level.
2. At an interrupt the level wakes and reads the device's **ident code** with an `IDENT` instruction. On K05 the level 11
   code calls a separate routine for this (`151446`).
3. The code minus 1 is the index in the level's **ident table**. The word there is the device block, and goes to B. If the word is 0,
   the code is looked up in the list of step 4.
4. Codes above the table size are looked up in the level's own list of pairs (code, block): `ITE10`, `ITE11`, `ITE12` or
   `ITE13`. It ends with `177777`, and pairs with code 0 are empty. SCSI is found in `ITE11`. A code that is not there
   either goes to the error path. The lists do not always follow their own table in memory: `ITE10` lies after `ITB12`.
5. `JMP I ,B -1` goes to the address in B-1. For a device found in the table this is the address in section 1.
   For a device found in the list it is the second address below. There A holds the code minus 1.

| | K05 | L07 | M06 |
|---|---|---|---|
| `ID10` / table `ITB10` / size | 027464 / 145344 / 147 | 033537 / 153414 / 147 | 033745 / 155732 / 147 |
| `ID11` / table `ITB11` / size | 027515 / 145513 / 22 | 032002 / 077637 / 22 | 032002 / 077425 / 22 |
| `ID12` / table `ITB12` / size | 027561 / 145535 / 156 | 033613 / 153563 / 205 | 034021 / 156101 / 156 |
| `ID13` / table `ITB13` / size | 027612 / 146044 / 156 | 033666 / 154075 / 205 | 034075 / 156334 / 156 |
| List `ITE10` | 145713 | 153770 | 156257 |
| List `ITE11` | 145727 | 077661 | 077447 |
| List `ITE12` | 145763 | 154012 | 156275 |
| List `ITE13` (empty on disk) | 146035 | 154066 | 156325 |
| Second jump (list), level 10, 12, 13 | 027735 | 033774 | 034204 |
| Second jump (list), level 11 | 027735 | 032101 | 032101 |

**The tables on disk are not the final ones.** At start SINTRAN tests which cards are there, clears the codes of the missing ones
and fills in HDLC (`PH-P2-OPPSTART.NPL`, listing addresses `052351` and `053176`-`053231`). On disk, code 150 in L07 points
to `001655` and `001754`; on the running machine it points to `075306` and `075450`. Read the tables from the running machine.

## 4. The device blocks

| Device | Level | Code | K05 | L07 | M06 |
|---|---|---|---|---|---|
| Terminal 1 input, `DT01R` | 12 | 1 | 024352 | 053607 | 060023 |
| Terminal 1 output, `DT01W` | 10 | 1 | 024365 | 053622 | 060036 |
| Terminal 5 input, `DT05R` | 12 | 44 | 024502 | 053635 | 060051 |
| Disk (SMD), `BIGDI` | 11 | 17 | 012675 | 031550 | 036465 |
| Floppy 1, `FDID1` | 11 | 21 | 021604 | 050615 | 055316 |
| SCSI 1, `SCSI1` | 11 | 140440 | 034036 | 046530 | 053164 |
| HDLC 1 output, `HDOF1` | 12 | 150 | 045124 | 075306 | 103054 |
| HDLC 1 input, `HDIF1` | 13 | 150 | 045266 | 075450 | 103216 |
| Clock, `CLCFI` | 13 | 1 | 010662 | 042400 | 046744 |

The terminal input driver goes on at `TYENT` (K05 `036720`, L07 `055011`, M06 `055265`). Disk and floppy go on at
different places, depending on what they wait for. Read B-1 to see where.

## 5. HDLC: set up, send and receive

Source: `NPL-SOURCE/NPL/MP-P2-HDLC-DRIV.NPL`. The driver takes requests from a queue and jumps through a table of 8 routines.
All of it is in `026-S3IMPIT`.

| Step | Routine | K05 | L07 | M06 | Level |
|---|---|---|---|---|---|
| Waits for a request, then picks the routine | `HDSTA` | 062066 | 103636 | 104614 | 12 or 13 |
| Request 0 and 3: reset the card | `SMCLEAR` | 063364 | 105133 | 106111 | |
| Request 1: data. Jumps to the address in B+73 | | 062143 | 103713 | 104671 | |
| Request 2: reset one direction. Calls the address in B+72 | `TRASET` send | 063640 | 105406 | 106364 | 12 |
| | `RECSET` receive | 063665 | 105433 | 106411 | 13 |
| Request 4: **set up the card** | `HDSIN` | 063460 | 105227 | 106205 | |
| Request 5: status | `SPSTA` | 063757 | 105525 | 106503 | |
| Request 6: send, special entry for XMSG | `XSSND` | 062562 | 104331 | 105307 | 12 |
| Request 7: receive, special entry for XMSG | `XSHDR` | 063353 | 105122 | 106100 | 13 |
| Data, output block: **send a packet** | `XSSDATA` | 062266 | 104036 | 105014 | 12 |
| Data, input block: **give the card a receive buffer** | `HDREC` | 062622 | 104371 | 105347 | 13 |
| Goes on here when a packet is sent (then jumps to `HOINT`) | | 062367 | 104137 | 105115 | 12 |
| Packet sent | `HOINT` | 062464 | 104233 | 105211 | 12 |
| **Packet received** | `HIINT` | 063067 | 104636 | 105614 | 13 |

The request table is at K05 `062056`, L07 `103626`, M06 `104604`. An output block that waits for a request holds
`HDSTA`+1 in B-1. That address is shown as `FALSE` in the symbol list. B-3 holds the card's I/O instruction,
`165640` = `IOX 1640` for HDLC 1. The M06 symbol list has no names for the HDLC blocks; they were found by that word
and by the routines in B+72 and B+73.

Breakpoints for HDLC 1 on L07:

| To see | Address | Condition |
|---|---|---|
| The set up | `0x8A97` | `B == 075450` (the input block; the routine then fills in the output block too) |
| Each packet XMSG sends | `0x88D9` (`XSSND`) | `PIL == 12 && B == 075306` |
| Each packet sent with the ordinary data request | `0x881E` (`XSSDATA`) | `PIL == 12 && B == 075306` |
| Each packet received | `0x899E` | `PIL == 13 && B == 075450` |

**XMSG does not use the ordinary data request.** On a live XMSG link `XSSDATA` and `HDREC` never ran. XMSG sends through
`XSSND` and gives receive buffers through `XSHDR`. At link start the order was `SMCLEAR`, `HDSIN`, `XSHDR`, then the first
`HIINT`.

## 6. Finding any other device

1. Find the level and the ident code of the card.
2. Read the word at table + code - 1 on the **running** machine: `ispace:<address>@<level>`. This is the block. If the code is
   larger than the table, find it in the level's `ITE` list instead, and use the second jump address for the breakpoint.
3. Set the breakpoint of section 1 with that block as B.
4. At the stop, read B-1. That is the driver address. Disassemble there.

## 7. What was tested

Private disk copies in nd100x. Each line is a real interrupt, caught with the breakpoint of section 1.

| System | Device | Level | B | B-1 |
|---|---|---|---|---|
| L07 | Disk | 11 | 031550 | 056125 |
| L07 | Terminal 1 input | 12 | 053607 | 055011 (`TYENT`) |
| L07 | Terminal 1 output | 10 | 053622 | 056726 |
| L07 | Floppy 1 (`ENTER-DIRECTORY`) | 11 | 050615 | 047535 |
| K05 | Clock | 13 | 010662 | not read |
| K05 | HDLC 1 output (XMSG link to a second machine) | 12 | 045124 | went on at 062367 |
| K05 | HDLC 1 input (same link) | 13 | 045266 | went on at 063067 (`HIINT`) |

The HDLC routines of section 5, caught on K05 while an XMSG link started (condition on B only):

| Routine | Level | B |
|---|---|---|
| `SMCLEAR` 063364, `HDSIN` 063460, `XSHDR` 063353, `HIINT` 063067 | 13 | 045266 (input) |
| `XSSND` 062562, `HOINT` 062464 | 12 | 045124 (output) |
| `XSSDATA` 062266, `HDREC` 062622 | no stop in 120 seconds (decimal), same run | |

The ident tables, the lists and the word at B-1 of every device were also read on running K05, L07 and M06 systems, at rest
and with one HDLC card fitted. No code appeared that is not in the disk tables. Codes of cards that are not fitted were cleared.
Only HDLC had another block than on disk: the blocks in section 4, in all three versions. Drivers found at B-1:

| Device | K05 | L07 | M06 |
|---|---|---|---|
| Terminal 1 input (`TYENT`) | 036720 | 055011 | 055265 |
| Terminal 1 output | 041153 | 057066 | 057321 |
| Disk: SMD `BIGDI`, code 17, on K05 and L07; Winchester `WIGDI`, code 1, on M06 | 044665 | 056463 | 056143 |
| Clock | 045675 | 071153 | 071766 |
| HDLC 1 output / input | 062067 / 063067 | 103637 / 104636 | 104615 / 105614 |

Terminal 1 output and the L07 disk have another address here than in the first table: those drivers wait in more than one place.

Breakpoints that must **not** fire did not: the disk address on level 12, `TYENT` with the block of terminal 5 while
terminal 1 was used, and `HIINT` on level 12 in the run that caught packets on level 13.

**Not tested live:** HDLC traffic on L07, because XMSG could not be started on that disk. The L07 ident tables were read live with an HDLC card
fitted, and B-1 of both blocks was as described. On M06 no breakpoint was tried, only the tables were read. Read from
the carved images only: the SCSI entries,
`SPSTA`, `TRASET`, `RECSET` and the body of `XSSDATA` and `HDREC`.
