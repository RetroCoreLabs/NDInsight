# Figure V.3.1 - The DMA Allocation Acknowledge Search Chain (INGRANT/OUTGRANT)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 137.
Back to the manual: [page 137](../ND-06.016.01_NORD-100_Input_Output_System.md#page-137)

How to read this page: the scan is the authority. The table says what each part is; the drawings show the same thing.
Views made: A chain (block) diagram: SVG + table of every block, pin and connection. No PlantUML and no WaveDrom: no sequence in time; the grant timing is Fig. V.4.1/V.4.2.

## The original

![Scan of Fig. V.3.1](./p137-fig-V.3.1.scan.png)

## Phases

ND names no phase in this figure.

## Element table (every block, signal and connection)

| # | Path | Who | What happens / element | ND text (verbatim) | Source |
|---|---|---|---|---|---|
| 1 | chain | bus | NORD-100 bus drawn as two pairs of lines (solid + dashed); break mark at the right end | NORD-100 BUS | Fig. V.3.1 p137 |
| 2 | chain | CPU | CPU card (3-D). Pin circle Cc23 OUTGRANT; arrow up onto the bus | CPU; Cc23; OUTGRANT | Fig. V.3.1 p137 |
| 3 | chain | bus | Wire bracket over the bus, arrowhead down into MMS & CACHE Ca23 | - | Fig. V.3.1 p137 |
| 4 | chain | MMS & CACHE | Ca23 INGRANT -> arrow -> Cc23 OUTGRANT (strap); Cc23 up with arrowhead onto the bus | MMS & CACHE; Ca23; Cc23; INGRANT; OUTGRANT | Fig. V.3.1 p137 |
| 5 | chain | CPU / MMS | Small double-headed arrow between the CPU and MMS & CACHE boxes (meaning OPEN) | - | Fig. V.3.1 p137 |
| 6 | chain | bus | Wire down into the DMA interface's Ca23 (no arrowhead) | - | Fig. V.3.1 p137 |
| 7 | chain | DMA INTERFACE | Ca23 -> arrow -> box DMA REQUEST (the box edge cuts the last letter: 'DMA REQUES') | Ca23; DMA REQUES[T] | Fig. V.3.1 p137 |
| 8 | pass | DMA INTERFACE | NO: arrow up into Cc23 = pass the grant on | NO; Cc23 | Fig. V.3.1 p137 |
| 9 | granted | DMA INTERFACE | YES: arrow down to box START DMA TRANS. = this controller takes the bus | YES; START DMA TRANS. | Fig. V.3.1 p137 |
| 10 | chain | bus | Cc23 up onto the bus, on to a dashed U-loop below the bus (empty slot, INFERRED) | - | Fig. V.3.1 p137 |
| 11 | chain | between cards | Dashed horizontal line between DMA INTERFACE and MEMORY MODULES (meaning OPEN) | - | Fig. V.3.1 p137 |
| 12 | chain | MEMORY MODULES | Three stacked boxes. Arrow down into Ca23 INGRANT -> arrow -> Cc23 OUTGRANT; Cc23 up to the bus; break mark | MEMORY MODULES; Ca23; Cc23; INGRANT; OUTGRANT | Fig. V.3.1 p137 |
| 13 | note | - | Note 1 | NOTE 1: EMPTY SLOT POSITIONS BREAK THE INGRANT/OUTGRANT SEARCH CHAIN | Fig. V.3.1 p137 |
| 14 | note | - | Note 2 | NOTE 2: MODULE PLACED NEAREST THE CPU HAS HIGHEST PRIORITY | Fig. V.3.1 p137 |
| 15 | note | - | Note 3 | NOTE 3: MODULES NOT USING THE DMA SEARCH CHAIN SHOULD STRAP INGRANT TO OUTGRANT | Fig. V.3.1 p137 |

## Drawing (redrawn from the scan)

![Fig. V.3.1 redrawn](./p137-fig-V.3.1.flow.svg)

## What the drawings cannot show exactly like ND

- No PlantUML and no WaveDrom: no sequence in time; the grant timing is Fig. V.4.1/V.4.2.

## Open and inferred points

- Double-headed arrow CPU-MMS, dashed line DMA-memory and dashed U-loop: meanings not stated (same as Fig. IV.2.4).
- Here the CPU's pin is Cc23 (row c), unlike 'Ca 22' in Fig. IV.2.4.

## Checklist: every mark on the scan, ticked in each drawing

| Mark on the scan | SVG | PlantUML | WaveDrom |
|---|---|---|---|
| bus: two double lines (solid + dashed), NORD-100 BUS, break mark | yes | n/a | n/a |
| CPU, MMS & CACHE, DMA INTERFACE (3-D), MEMORY MODULES (3 stacked) | yes | n/a | n/a |
| pins Cc23 (CPU), Ca23/Cc23 on the other three cards, labels OUTGRANT/INGRANT | yes | n/a | n/a |
| chain wires with brackets; arrowheads CPU up, MMS Ca down, MMS Cc up, memory Ca down | yes | n/a | n/a |
| DMA REQUES[T] box, NO up into Cc23, YES down to START DMA TRANS. | yes | n/a | n/a |
| dashed U-loop, dashed horizontal line, double-headed arrow CPU-MMS | yes | n/a | n/a |
| three notes (note 2 without 'WITHIN ONE LEVEL') | yes | n/a | n/a |

## Checked

- Checked against PDF page 137 (scan rendered at 300-500 dpi).
- Figure pages named on this page: [Fig. V.4.1](./p140-fig-V.4.1.md), [Fig. V.4.2](./p141-fig-V.4.2.md), [Fig. IV.2.4](./p127-fig-IV.2.4.md).
- See also: [ND-100 bus cycles](../../SINTRAN/Devices/BusSignals/ND-100-BUS-CYCLES.md).
