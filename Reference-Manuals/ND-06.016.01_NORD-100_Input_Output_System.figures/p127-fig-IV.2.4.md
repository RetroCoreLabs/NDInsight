# Figure IV.2.4 - The BINIDENT/BOUTIDENT Interrupt Identification Search Chain

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 127.
Back to the manual: [page 127](../ND-06.016.01_NORD-100_Input_Output_System.md#page-127)

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.
Views made: A chain (block) diagram: SVG + a table of every block, pin and connection. No PlantUML and no WaveDrom: it has no sequence in time; the search timing is Fig. IV.2.3.

## The original

![Scan of Fig. IV.2.4](./p127-fig-IV.2.4.scan.png)

## Phases

ND names no phase in this figure.

## Element table (every block, signal and connection)

| # | Path | Who | What happens / element | ND text (verbatim) | Source |
|---|---|---|---|---|---|
| 1 | chain | bus | The NORD-100 bus is drawn as two pairs of lines (each a solid and a dashed line); break mark at the right end | NORD-100 BUS | Fig. IV.2.4 p127 |
| 2 | chain | CPU | CPU card (3-D box). Pin circle 'Ca 22', label 'BOUT IDENT'; arrow up onto the bus. INFERRED drawing error: OUTIDENT is pin c22 (ND-100-BUS-CYCLES.md open item 11) | CPU; Ca 22; BOUT IDENT | Fig. IV.2.4 p127 |
| 3 | chain | bus | The chain wire crosses the bus in a small bracket and comes down with an arrowhead into the next card's Ca 22 | - | Fig. IV.2.4 p127 |
| 4 | chain | MMS & CACHE | Ca 22 BINIDENT -> arrow -> Cc 22 BOUTIDENT (strapped through, note 3); Cc 22 up with an arrowhead onto the bus | MMS & CACHE; Ca 22; Cc22; BINIDENT; BOUTIDENT | Fig. IV.2.4 p127 |
| 5 | chain | CPU / MMS | A small double-headed arrow between the CPU box and the MMS & CACHE box (meaning OPEN) | - | Fig. IV.2.4 p127 |
| 6 | chain | bus | Wire down into the I/O interface's Ca 22 (no arrowhead drawn) | - | Fig. IV.2.4 p127 |
| 7 | chain | I/O INTERFACE | Ca 22 -> arrow -> box INT. ON LEVEL | Ca 22; INT. ON LEVEL | Fig. IV.2.4 p127 |
| 8 | pass | I/O INTERFACE | NO: arrow up into Cc 22 = pass the search on | NO; Cc 22 | Fig. IV.2.4 p127 |
| 9 | stop | I/O INTERFACE | YES: arrow down to box RETURN ID CODE = stop the search | YES; RETURN ID CODE | Fig. IV.2.4 p127 |
| 10 | chain | bus | Cc 22 line up onto the bus (no arrowhead), on to a dashed U-loop below the bus = an empty slot (note 1, INFERRED) | - | Fig. IV.2.4 p127 |
| 11 | chain | between cards | A dashed horizontal line between the I/O INTERFACE box and the MEMORY MODULE(S) box (meaning OPEN; INFERRED more cards) | - | Fig. IV.2.4 p127 |
| 12 | chain | MEMORY MODULE(S) | Three stacked boxes. Arrow down into Ca 22 BINIDENT -> arrow -> Cc 22 BOUTIDENT; Cc 22 up onto the bus, which ends in a break mark | MEMORY MODULE(S); Ca 22; Cc 22; BINIDENT; BOUTIDENT | Fig. IV.2.4 p127 |
| 13 | note | - | Note 1 | NOTE 1: EMPTY SLOT POSITIONS BREAK THE BINIDENT/BOUTIDENT SEARCH CHAIN | Fig. IV.2.4 p127 |
| 14 | note | - | Note 2 | NOTE 2: MODULE PLACED NEAREST THE CPU HAS HIGHEST PRIORITY WITHIN ONE LEVEL | Fig. IV.2.4 p127 |
| 15 | note | - | Note 3 | NOTE 3: MODULES NOT USING THE INTERRUPT SEARCH CHAIN SHOULD STRAP BINIDENT TO BOUTIDENT | Fig. IV.2.4 p127 |

## Drawing (redrawn from the scan)

![Fig. IV.2.4 redrawn](./p127-fig-IV.2.4.flow.svg)

## What the drawings cannot show exactly like ND

- No PlantUML and no WaveDrom: it has no sequence in time; the search timing is Fig. IV.2.3.

## Open and inferred points

- The CPU pin is printed 'Ca 22'; every other source has OUTIDENT on c22 (INFERRED drawing error, ND-100-BUS-CYCLES.md open item 11). Drawn as printed.
- Meaning of the double-headed arrow between the CPU and MMS & CACHE boxes is not stated.
- Meaning of the dashed horizontal line between I/O INTERFACE and MEMORY MODULE(S) is not stated (INFERRED: more cards in between).
- The dashed U-loop is read as an empty slot (note 1) - INFERRED.

## Checklist: every mark on the scan, ticked in each drawing

| Mark on the scan | SVG | PlantUML | WaveDrom |
|---|---|---|---|
| bus: two double lines (solid + dashed), title NORD-100 BUS, break mark at right | yes | n/a | n/a |
| 4 cards: CPU, MMS & CACHE, I/O INTERFACE (3-D boxes), MEMORY MODULE(S) (3 stacked) | yes | n/a | n/a |
| pin ellipses: Ca 22 (CPU), Ca 22 + Cc22 (MMS), Ca 22 + Cc 22 (I/O), Ca 22 + Cc 22 (memory) | yes | n/a | n/a |
| labels BOUT IDENT (CPU), BINIDENT/BOUTIDENT (MMS, memory) | yes | n/a | n/a |
| chain wires with brackets over the bus; arrowheads: CPU up, MMS Ca down, MMS Cc up, memory Ca down; I/O wires no head | yes | n/a | n/a |
| strap arrows Ca -> Cc in MMS and memory | yes | n/a | n/a |
| I/O: arrow into INT. ON LEVEL, NO arrow up into Cc 22, YES arrow down to RETURN ID CODE | yes | n/a | n/a |
| dashed U-loop below the bus between I/O and memory | yes | n/a | n/a |
| dashed horizontal line between I/O and memory boxes | yes | n/a | n/a |
| double-headed arrow between CPU and MMS boxes | yes | n/a | n/a |
| three notes | yes | n/a | n/a |

## Checked

- Checked against PDF page 127 (scan rendered at 300-500 dpi).
- Figure pages named on this page: [Fig. IV.2.3](./p125-fig-IV.2.3.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).
