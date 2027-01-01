# PCCS: the start value of the paging control register on each of the 16 interrupt levels

SINTRAN III keeps a small array, **PCCS**, with one word for each interrupt level. At start and after a power failure these words are loaded into
the paging control registers (PCR), so they decide which page tables and which ring each level begins with. This page lists the 16
words, shows how each is built from symbols, and decodes them.

Source: `SINTRAN/NPL-SOURCE/NPL/PH-P2-RESTART.NPL` lines 15-31, comment "INITIAL VALUES OF PCR REGISTERS FOR ALL INTERRUPT LEVELS". In
this listing (SINTRAN L) the array is at 031776B-032015B. What runs on each level, what each page table is for, and how K, L and M differ
are in
[../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md](../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md).

All numbers are octal unless marked otherwise.

---

## Bit layout of a PCR word

| Bits (decimal) | Content |
|---|---|
| 14-11 | PT, the normal page table, 0-17 |
| 10-7 | APT, the alternative page table, 0-17 |
| 6-3 | program level |
| 2 | 1 = sixteen page tables, 0 = four page tables |
| 1-0 | ring, 0-3 |

From `Reference-Manuals/ND-06.026-1-EN ND-110 Functional Description.md`, figure 32 (the A register for `TRR PCR`).

## The symbols

| Symbol | Value | Hex | Meaning |
|--------|-------|-----|---------|
| NMPIT | 050000 | 0x5000 | normal page table 12, MPIT |
| NIPIT | 064000 | 0x6800 | normal page table 15, IPIT |
| NRPIT | 040000 | 0x4000 | normal page table 10, RPIT |
| NXPIT | 030000 | 0x3000 | normal page table 6, XPIT |
| ADPIT | 001600 | 0x0380 | alternative page table 7, DPIT |
| ADTPI | 003600 | 0x0780 | alternative page table 17 |
| ERNG2 | 000006 | 0x0006 | sixteen page tables, ring 2 |
| ERNG3 | 000007 | 0x0007 | sixteen page tables, ring 3 |
| ALEVB | 000010 | 0x0008 | level 1 |
| MLEVB | 000020 | 0x0010 | level 2 |
| SLEVB | 000030 | 0x0018 | level 3 |
| BLEVB | 000040 | 0x0020 | level 4 |
| LV10B | 000120 | 0x0050 | level 10 decimal |
| LV11B | 000130 | 0x0058 | level 11 decimal |
| LV12B | 000140 | 0x0060 | level 12 decimal |
| LV13B | 000150 | 0x0068 | level 13 decimal |
| LV14B | 000160 | 0x0070 | level 14 decimal |

The values are in SINTRAN's symbol lists (`SINTRAN/NPL-SOURCE/SYMBOLS/L07/`), where names are cut to five characters.

## The 16 words

The first entry is level 0. Levels are decimal; page tables are octal.

| Level | Address | Source expression | Value | Hex | PT | APT | Ring |
|---|---|---|---|---|---|---|---|
| 0 | 031776 | `NMPIT+ADPIT+ERNG2+000` | 051606 | 0x5386 | 12 MPIT | 7 DPIT | 2 |
| 1 | 031777 | `NMPIT+ADPIT+ERNG2+ALEVB` | 051616 | 0x538E | 12 MPIT | 7 DPIT | 2 |
| 2 | 032000 | `NMPIT+ADPIT+ERNG2+MLEVB` | 051626 | 0x5396 | 12 MPIT | 7 DPIT | 2 |
| 3 | 032001 | `NIPIT+ADPIT+ERNG3+SLEVB` | 065637 | 0x6B9F | 15 IPIT | 7 DPIT | 3 |
| 4 | 032002 | `NRPIT+ADPIT+ERNG2+BLEVB` | 041646 | 0x43A6 | 10 RPIT | 7 DPIT | 2 |
| 5 | 032003 | `NXPIT+ADPIT+ERNG2+50` | 031656 | 0x33AE | 6 XPIT | 7 DPIT | 2 |
| 6 | 032004 | `64` | 000064 | 0x0034 | 0 | 0 | 0 |
| 7 | 032005 | `74` | 000074 | 0x003C | 0 | 0 | 0 |
| 8 | 032006 | `104` | 000104 | 0x0044 | 0 | 0 | 0 |
| 9 | 032007 | `114` | 000114 | 0x004C | 0 | 0 | 0 |
| 10 | 032010 | `NMPIT+ADPIT+ERNG2+LV10B` | 051726 | 0x53D6 | 12 MPIT | 7 DPIT | 2 |
| 11 | 032011 | `NIPIT+ADPIT+ERNG2+LV11B` | 065736 | 0x6BDE | 15 IPIT | 7 DPIT | 2 |
| 12 | 032012 | `NMPIT+ADPIT+ERNG2+LV12B` | 051746 | 0x53E6 | 12 MPIT | 7 DPIT | 2 |
| 13 | 032013 | `NMPIT+ADPIT+ERNG2+LV13B` | 051756 | 0x53EE | 12 MPIT | 7 DPIT | 2 |
| 14 | 032014 | `NMPIT+ADPIT+ERNG2+LV14B` | 051766 | 0x53F6 | 12 MPIT | 7 DPIT | 2 |
| 15 | 032015 | `174` | 000174 | 0x007C | 0 | 0 | 0 |

Levels 6-9 and 15 hold only their level number and the sixteen-table bit: no page tables are chosen here. They get their tables
when something uses the level.

Worked example, level 3: `NIPIT+ADPIT+ERNG3+SLEVB` = 064000 + 001600 + 000007 + 000030 = 065637. In bits that is
`0 1101 0111 0011 1 11`: PT 15, APT 7, level 3, sixteen tables, ring 3.

## Where the words are used

`PH-P2-RESTART.NPL`:

- Line 669: `PCCS(0); *TRR PCR`, with the comment "SET PCR FOR LEVEL 0".
- Line 775: `A:="ADTPIT+ERNG2"; *TRR PCR`, with the comment "LEVEL 0: NPIT=0, APIT=17, RING=2". This is 003606, not an entry in PCCS: it gives level 0 page table
  0 as normal and 17 as alternative.
