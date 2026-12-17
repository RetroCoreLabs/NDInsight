# ND-120 CPU card - the A plug

The A connector of the **ND-120 CPU card** (print 3202): how the card meets the operator panel,
the key switch and the console terminal. Read pin by pin from ND's drawing.

**The A and B connectors are not a bus.** Only the C connector (ND-BUS,
[ND-100-BUS-C-CONNECTOR.md](ND-100-BUS-C-CONNECTOR.md)) is common to every card. Each card type has
its own use of A and B, so this page is about the CPU card only. A memory or I/O card has a
different A plug.

**Marks:** READ = drawn on the sheet. INFERRED = my reasoning from the drawing. OPEN = not settled.

---

## Sources

| What | Where |
|---|---|
| Norsk Data, ND120 CPU/MM&M "DELILAH TOP LEVEL - A PLUG", sheet 2 of 50, ID 350002NN, print 3202N, design/drawn JLB/CJTC, dated 91.01.03 | [ND-120-CPU-A-PLUG/3202N-sheet02-A-plug.png](ND-120-CPU-A-PLUG/3202N-sheet02-A-plug.png) |
| Colour-coded A plug pin table (inputs, outputs, voltage, GND), supplied with the drawing | [ND-120-CPU-A-PLUG/A-plug-pin-table.png](ND-120-CPU-A-PLUG/A-plug-pin-table.png) |

Connector: DIN 41612, 3 x 32, rows a / b / c, like the C connector.

---

## What the A plug carries

1. **Operator panel inputs**: switch contacts to ground, pulled up on the card.
2. **Panel outputs**: RUN and five DP lines for lamps or LEDs.
3. **Console terminal**: RS-232 and current-loop pins; the line drivers and receivers are on the
   card, so the connector side is just wires.
4. **Supplies and ground**.

No logic is needed on the panel side: a front panel is buttons, a key switch, lamps and a
console connector (INFERRED from 1-3).

---

## Pin table (as drawn on sheet 2)

Direction is seen from the CPU card. "In" = the card reads it, "Out" = the card drives it.

### Panel and key switch

| Pin | Signal | Dir | On the card (READ) |
|---|---|---|---|
| C15 | LOAD~ (SWLD~) | In | No pull-up on this sheet (OPEN: whether one is on another sheet) |
| C16 | SWMCL~ | In | RN1 1 kΩ pull-up (pin 6); push button SW3 (SECME 436231205) on the card in parallel to GND |
| C17 | STOP~ (SWSTP~) | In | RN1 1 kΩ pull-up (pin 10) |
| C19 | EAUTO~ | In | RN1 1 kΩ pull-up (pin 7) |
| C20 | LOCK~ | In | RN1 1 kΩ pull-up (pin 8) |
| C21, C30 | CONSOLE~ | In | Both pins joined on the card; RN1 1 kΩ pull-up (pin 9) |
| A15 | SWLD | Out | Fed from a supply through R1, 1 kΩ |
| C10 | RUN~ | Out | No pull-up on this sheet |
| C25 | DP~1 | Out | RN2 1 kΩ pull-up to **12V** (pin 2) |
| C26 | DP~2 | Out | RN2 pin 3, to 12V |
| C27 | DP~3 | Out | RN2 pin 4, to 12V |
| C28 | DP~4 | Out | RN2 pin 5, to 12V |
| C29 | DP~5 | Out | RN2 pin 6, to 12V |

RN1 and RN2 are both type 4610X-101-102: a 10-pin SIL pack, 1 kΩ, pin 1 common.

INFERRED:
- The inputs are active low: a closed panel contact pulls the line to GND against 1 kΩ.
  ND's names say which switch each one is: SWLD = switch LOAD, SWMCL = switch master clear,
  SWSTP = switch STOP.
- LOCK~ and EAUTO~ are key-switch contacts. LOCK~ is the key's LOCK position. EAUTO~ is probably
  "enable automatic load" (OPEN).
- DP~1-5 pulled to 12V look like lamp or LED drivers that sink current from a 12V panel supply.
  What DP stands for and what each lamp shows is OPEN.
- SWLD (A15) through 1 kΩ from a supply could be the source for a LOAD lamp or the common of
  the LOAD switch (OPEN).

### Console terminal

| Pin | Signal | Dir | On the card (READ) |
|---|---|---|---|
| C8 | RXD | In | - |
| C7 | (TXD) | Out | Joined to O2N on the card |
| A10 | O2N | Out | Joined to (TXD) C7 |
| A9 | O1P | Out | - |
| A7 | I1P | In | - |
| A8 | 12VN (I2N) | In/out | Drawn with the two-way connector symbol |
| C11 | DSR~ | In/out | Drawn two-way; its net joins the C9/A12 net below |
| C9 | DSR~ (RTS~) | - | Same net as A12 and C11, RN2 1 kΩ to 12V (pin 7) |
| A12 | DSR~ (DTR~) | - | Same net as C9 and C11 |
| C6 | OC0 | In | RN1 1 kΩ pull-up (pin 3) |
| A6 | OC1 | In | RN1 1 kΩ pull-up (pin 4) |
| B3 | OSCCL~ | In | RN1 1 kΩ pull-up (pin 2) |
| B4, C23 | XTR | In | Both pins joined; RN1 1 kΩ pull-up (pin 5) |

INFERRED:
- Two console interfaces share the plug: **RS-232** (RXD, TXD, DSR/RTS/DTR) and a
  **20 mA current loop** (I1P / I2N in, O1P / O2N out). TXD and O2N are one net on the card.
- C9, A12 and C11 are drawn as one net pulled to 12V: a terminal's RTS and DTR looped to the
  card's DSR, held "on" when no terminal drives them. Check on the console sheet before
  relying on it (OPEN).
- "12VN" on A8 may be the -12 V for the RS-232 / loop drivers; the sheet gives no value (OPEN).
- OC0, OC1, OSCCL~ and XTR are pulled up and only read by the card: option straps set by the
  backwiring or the panel (for example console speed or oscillator choice). What each one
  selects is OPEN.

### Supplies and ground

| Pin | What (READ) |
|---|---|
| A31, C22 | Joined, to the supply drawn with a "T" symbol |
| C24 | Supply drawn with a filled-square symbol |
| C31 | 12V in; feeds the RN2 pull-ups (DP~1-5 and the DSR net) |
| A1, B1, C1, C12, A16-A29, A32, B32, C32 | GND |

INFERRED: the filled-square supply is **+5V** and the "T" supply is **+5V standby**. On the same
sheet, four 74F04 inverters (13B, "14=5VSTBY, 7=GND") have their inputs pulled up by R8 (1 kΩ) to
the filled-square supply and drive PD1-PD4 (internal nets, not on the plug). That is a
power-down detector: it only works if the inverters stay powered from standby while their
inputs follow main +5V. So C24 = +5V and A31/C22 = +5V standby. Not stated on the sheet (OPEN until
a supply sheet confirms it).

The pin table supplied with the drawing also marks **row 2 (a, b, c) as VOLTAGE**. Sheet 2
shows no row-2 pins at all, so on this card row 2 is either unused or used on another sheet
(OPEN).

### Not on the sheet

Rows 5, 13, 14 and 18 and most of row b have no connection on sheet 2.

---

## What this means for a replacement CPU or a backplane

- A front panel for an ND-120 CPU needs no electronics: buttons and key contacts to GND
  (LOAD, master clear, STOP, LOCK, EAUTO, CONSOLE), lamps on DP~1-5 and RUN~ from 12V, and a
  console connector wired to the RS-232 or current-loop pins.
- The key switch's power positions (off / standby / on) are not on the A plug. They switch the
  power supply. Only LOCK (and probably EAUTO) reach the CPU here.
- A backplane that takes a real ND-120 CPU must give the CPU slot an A socket. That socket
  carries the panel and console wiring plus +5V, +5V standby (INFERRED), 12V and ground.
- A replacement CPU card (for example RetroCoreLabs LOKI-CPU) that copies this A plug pinout
  can share one front-panel board with a real ND-120 CPU.

---

## Still open

- LOAD~ and RUN~ pull-ups: not on sheet 2.
- What DP~1-5, EAUTO~, OC0/OC1, OSCCL~ and XTR mean.
- Which supply each of the two supply symbols is (inferred above).
- The A8 "12VN" value and the C9/A12/C11 net, to check on the console sheet.
- Row 2 "VOLTAGE" in the pin table against sheet 2.
- What the CPU card's **B** plug carries (maybe a debug or test connector; not seen yet).
- Where the A socket of the CPU slot sits relative to C on a real backplane, and how the
  panel cable is attached to it.

---

**Parent:** [README.md](README.md)
