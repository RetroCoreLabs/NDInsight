# ND-100 bus termination

How every line of the ND-100 bus (the C connector on every ND-100 card) is ended by resistors on
the backplane: which lines, to what supply, with what values, and what voltage each line rests at.

**Source:** Norsk Data, "ND-100 / General Product Information - ND-100-BUS termination",
dated 880630 (30 June 1988), 2 pages. Typed out below from scans of the two pages. There is a
handwritten mark "BL;" after the first paragraph of page 1; what it means is not known.

---

## The rule, as ND wrote it

> Every Control-line is terminated by four resistors, one 180 Ω to +5V and one 390 Ω to Ground
> at each end (DIL-resistor packs), except for BREF (Ca12), BDRY (Ca19), BINACK (Cb19),
> BMCL (Cb20), BMEM (Cc20) and BMINH (Cb23) which are terminated by 180 Ω/390 Ω to +5VStb/GND
> (SIL-resistor packs).
>
> The multiplexed Data and Address-BUS (BD 0-23) are terminated by 220 Ω/330 Ω to +5V/GND
> (DIL-resistor packs).

The drawing on page 1 shows the same thing: one resistor to the supply and one to ground, at
**both** ends of the bus, labelled "+5V for DIL-resistorpacks, +5VStb for SIL-resistorpacks".

| Group | Lines | To supply | To ground | Supply | Pack type | Resting level |
|---|---|---|---|---|---|---|
| Data / address | BD0-BD23 (24 lines) | 220 Ω | 330 Ω | +5V | DIL | 3.0 V |
| Control | 20 lines (see table) | 180 Ω | 390 Ω | +5V | DIL | 3.4 V |
| Control on standby power | BREF, BDRY, BINACK, BMCL, BMEM, BMINH (6 lines) | 180 Ω | 390 Ω | +5V standby | SIL | 3.4 V |
| Not terminated | PA0-PA3, INCONTR/OUTCONTR, INIDENT/OUTIDENT, INGRANT/OUTGRANT | - | - | - | - | - |

Each value is fitted twice ("2X" in the table header): once at each end of the bus. A line
therefore sees two resistors to the supply and two to ground in parallel.

The resting levels follow from the values: 5 V x 330 / (220 + 330) = 3.0 V, and
5 V x 390 / (180 + 390) = 3.42 V.

---

## The pin table

Column meanings, as on the original:

- **Source** - which kind of card drives the line; **Used** - which kind of card reads it.
  C = CPU, D = DMA interface, I = I/O interface, M = memory, P = power.
- **Ω to GND**, **Ω to +5V Stb**, **Ω to +5V** - the termination resistance at each end
  (the original's three "2X-Ω" columns).
- **Volt DC** - the voltage to measure on the line.

An empty cell is empty on the original.

### Page 1 - power and the BD lines

| Pin | Signal | Source | Used | Ω to GND | Ω to +5V Stb | Ω to +5V | Volt DC | Comment |
|---|---|---|---|---|---|---|---|---|
| Ca01 | GND | P | CDMI | | | | 0.0 | |
| Cb01 | GND | P | CDMI | | | | 0.0 | |
| Cc01 | GND | P | CDMI | | | | 0.0 | |
| Ca02 | +5V | P | CDMI | | | | 5.0 | |
| Cb02 | +5V | P | CDMI | | | | 5.0 | |
| Cc02 | +5V | P | CDMI | | | | 5.0 | |
| Ca03 | BD 01 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Cb03 | BD 16 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Cc03 | BD 00 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Ca04 | BD 03 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Cb04 | BD 17 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Cc04 | BD 02 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Ca05 | BD 05 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Cb05 | BD 18 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Cc05 | BD 04 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Ca06 | BD 07 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Cb06 | BD 19 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Cc06 | BD 06 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Ca07 | BD 09 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Cb07 | BD 20 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Cc07 | BD 08 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Ca08 | BD 11 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Cb08 | BD 21 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Cc08 | BD 10 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Ca09 | BD 13 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Cb09 | BD 22 | CDMI | CDMI | 330 | | 220 | 3.0 | ECO-100-653 |
| Cc09 | BD 12 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Ca10 | BD 15 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Cb10 | BD 23 | CDMI | CDMI | 330 | | 220 | 3.0 | |
| Cc10 | BD 14 | CDMI | CDMI | 330 | | 220 | 3.0 | |

### Page 2 - control lines and the rest of the power pins

| Pin | Signal | Source | Used | Ω to GND | Ω to +5V Stb | Ω to +5V | Volt DC | Comment |
|---|---|---|---|---|---|---|---|---|
| Ca11 | GND | P | CDMI | | | | 0.0 | |
| Cb11 | GND | P | CDMI | | | | 0.0 | |
| Cc11 | GND | P | CDMI | | | | 0.0 | |
| Ca12 | BREF | C | M | 390 | 180 | | 3.4 | |
| Cb12 | LOAD | DI | C | 390 | | 180 | 3.4 | |
| Cc12 | BREQ | D | C | 390 | | 180 | 3.4 | |
| Ca13 | PA 1 | | M | | | | | |
| Cb13 | RESTART | DI | C | 390 | | 180 | 3.4 | |
| Cc13 | PA 0 | | M | | | | | |
| Ca14 | PA 3 | | M | | | | | |
| Cb14 | RUN | C | I | 390 | | 180 | 3.4 | |
| Cc14 | PA 2 | | M | | | | | |
| Ca15 | BINT 10 | I | C | 390 | | 180 | 3.4 | |
| Cb15 | CONTINUE | I | C | 390 | | 180 | 3.4 | |
| Cc15 | BINT 11 | DI | C | 390 | | 180 | 3.4 | |
| Ca16 | BINT 12 | DI | C | 390 | | 180 | 3.4 | |
| Cb16 | STOP | I | C | 390 | | 180 | 3.4 | |
| Cc16 | BINT 13 | DI | C | 390 | | 180 | 3.4 | |
| Ca17 | SEMRQ | C | M | 390 | | 180 | 3.4 | |
| Cb17 | BLANK | I | I | 390 | | 180 | 3.4 | |
| Cc17 | BINT 15 | I | C | 390 | | 180 | 3.4 | |
| Ca18 | BINPUT | CDI | CM | 390 | | 180 | 3.4 | |
| Cb18 | BPARERR | M | C | 390 | | 180 | 3.4 | |
| Cc18 | BDAP | CDI | DIM | 390 | | 180 | 3.4 | |
| Ca19 | BDRY | CIM | CDI | 390 | 180 | | 3.4 | |
| Cb19 | BINACK | C | DI | 390 | 180 | | 3.4 | |
| Cc19 | BIOXE | C | DI | 390 | | 180 | 3.4 | |
| Ca20 | BAPR | CDI | DIM | 390 | | 180 | 3.4 | |
| Cb20 | BMCL | CDI | CDMI | 390 | 180 | | 3.4 | |
| Cc20 | BMEM | C | DM | 390 | 180 | | 3.4 | |
| Ca21 | INCONTR | | | | | | | |
| Cb21 | BERROR | CM | DI | 390 | | 180 | 3.4 | |
| Cc21 | OUTCONTR | | | | | | | |
| Ca22 | INIDENT | CDI | DI | | | | | |
| Cb22 | BCRQ | | | 390 | | 180 | 3.4 | Not Used |
| Cc22 | OUTIDENT | CDI | DI | | | | | |
| Ca23 | INGRANT | CD | D | | | | | |
| Cb23 | BMINH | C | DM | 390 | 180 | | 3.4 | |
| Cc23 | OUTGRANT | CD | D | | | | | |
| Ca24 | GND | P | CDMI | | | | 0.0 | |
| Cb24 | GND | P | CDMI | | | | 0.0 | |
| Cc24 | GND | P | CDMI | | | | 0.0 | |
| Ca25 | +15V | P | CDMI | | | | | Not Used |
| Cb25 | +15V | P | CDMI | | | | | Not Used |
| Cc25 | +15V | P | CDMI | | | | | Not Used |
| Ca26 | An. Return | P | DI | | | | | Not Used |
| Cb26 | An. Return | P | DI | | | | | Not Used |
| Cc26 | An. Return | P | DI | | | | | Not Used |
| Ca27 | -15V | P | CDMI | | | | | Not Used |
| Cb27 | -15V | P | CDMI | | | | | Not Used |
| Cc27 | -15V | P | CDMI | | | | | Not Used |
| Ca28 | +12V | P | CDI | | | | 12.0 | |
| Cb28 | +12V | P | CDI | | | | 12.0 | |
| Cc28 | +12V | P | CDI | | | | 12.0 | |
| Ca29 | POW. SENSE | P | C+Panel | | | | | |
| Cb29 | POW. SENSE | P | C+Panel | | | | | |
| Cc29 | POW. SENSE | P | C+Panel | | | | | |
| Ca30 | +5V Standby | P | CDM | | | | 5.0 | |
| Cb30 | +5V Standby | P | CDM | | | | 5.0 | |
| Cc30 | +5V Standby | P | CDM | | | | 5.0 | |
| Ca31 | +5V | P | CDMI | | | | 5.0 | |
| Cb31 | +5V | P | CDMI | | | | 5.0 | |
| Cc31 | +5V | P | CDMI | | | | 5.0 | |
| Ca32 | GND | P | CDMI | | | | 0.0 | |
| Cb32 | GND | P | CDMI | | | | 0.0 | |
| Cc32 | GND | P | CDMI | | | | 0.0 | |

---

## Counts, checked against the table

| What | Count |
|---|---|
| BD lines, 220/330 to +5V | 24 |
| Control lines, 180/390 to +5V | 20: LOAD, BREQ, RESTART, RUN, BINT10, CONTINUE, BINT11, BINT12, STOP, BINT13, SEMRQ, BLANK, BINT15, BINPUT, BPARERR, BDAP, BIOXE, BAPR, BERROR, BCRQ |
| Control lines, 180/390 to +5V standby | 6: BREF, BDRY, BINACK, BMCL, BMEM, BMINH |
| Signal lines with no termination | 10: PA0-PA3, INCONTR, OUTCONTR, INIDENT, OUTIDENT, INGRANT, OUTGRANT |

BINT14 is not in the table: it has no pin on the C connector.

---

## What the backplanes show

| Backplane | What is fitted at each end | Matches the sheet? |
|---|---|---|
| 322650, ND-100 backwiring, 21 positions | Two DIL packs "BI 899-5 R220/330" and two packs "14-3- 181/391G" (180/390 Ω), plus a hand-soldered red wire between the 180/390 packs | Values match. Which pack pin carries which line was not traced. |
| 324409, ND-100 Compact backwiring, 12 positions (photos in [ND-Compact-Backwiring/](ND-Compact-Backwiring/README.md)) | Six standing 10-pin SIL packs and one flat 8-pin SIL pack | The flat 8-pin pack can end exactly 6 lines, the number of standby lines. The print on the standing packs, read from a blurred photo, looked like 180/390 only; the sheet says BD needs 220/330. Not settled. |

The 1988 sheet is general ND-100 information. That it applies to the Compact is assumed, not
stated on it.

---

## Still open

- Which physical pack and pack pin carries which line on either real backplane. Not on the sheet.
- The values printed on each standing pack of the Compact backwiring (a sharp photo would settle it).
- What the red wires on the 322650 backplane do.
- What the handwritten "BL;" on page 1 means.

---

## Related

- ND-Schematics (RetroCoreLabs/RetroSchematic): the 4-slot backwiring design
  `src/sheets/nd-100/324409-nd-100-backwiring-4-slot.rsc` is wired from this sheet.
- LOKI (RetroCoreLabs/LOKI): `docs/design/ND-100-BUS-C-CONNECTOR.md`, the full C connector
  reference.
- `ND-100-IO-ND-06.016.01_NORD-100_Input_Output_System_1980.pdf` in this folder: its
  "Bus Termination Circuitry" figure is about ending a bus cycle (the timeout), not these resistors.

---

**Parent:** [README.md](README.md)
