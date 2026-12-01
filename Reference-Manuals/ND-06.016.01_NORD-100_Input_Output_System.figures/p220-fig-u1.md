# How a control signal is drawn in ND's timing diagrams (BREQ0 and BREQ1)

Manual: ND-06.016.01 NORD-100 Input/Output System, PDF page 220 (printed page F-8), section F.1.  
Back to the manual: [page 220](../ND-06.016.01_NORD-100_Input_Output_System.md#page-220)

No figure number in ND's manual: ND printed this drawing without a number or caption, under "Representation of Signals in Timing Diagrams". The name `p220-fig-u1` is ours.

Views made: SVG redraw, a mark table, WaveDrom. No PlantUML: there are no boxes or decisions. No phases: ND names none here, only the states NOT ACTIVE / ACTIVE.

## The original

![Scan of the control signal drawing on p220](./p220-fig-u1.scan.png)

## In words

The same request is drawn twice. BREQ0 is the active-low form: it sits high when not active, drops low at the LEADING EDGE, stays low while ACTIVE, and goes high again at the TRAILING EDGE. BREQ1 is the active-high form of the same signal: low when not active, high while ACTIVE. So the leading edge is a falling edge on BREQ0 and a rising edge on BREQ1; the trailing edge is the opposite. The text above the drawing gives the rule: BREQ0 = NOT BREQ1 (suffix 0 = active low, suffix 1 = active high).

## Mark table

🔹n = number used in the WaveDrom edge labels.

| # | Mark on the scan | Meaning | ND text (verbatim) |
|---|---|---|---|
| 🔹1 | Dashed arrow with a filled head, down to the falling edge of BREQ0 | the signal becomes active | LEADING EDGE |
| 🔹2 | Dashed arrow with a filled head, down to the rising edge of BREQ0 | the signal stops being active | TRAILING EDGE |
| 🔹3 | BREQ0 line: high, low, high, square edges; filled arrowhead at its left end pointing left | active-low form | BREQ₀ |
| 🔹4 | BREQ1 line: low, high, low, square edges; filled arrowhead at its left end pointing left | active-high form | BREQ ₁ (printed with a space) |
| 🔹5 | Three braces under BREQ1, split at the two edges | the states | NOT ACTIVE / ACTIVE / NOT ACTIVE |

## Drawing (redrawn from the scan)

![Redrawn](./p220-fig-u1.flow.svg)

## Timing

Source (WaveDrom JSON): [main](./p220-fig-u1.wavedrom-main.json).

![Timing: main](./p220-fig-u1.wavedrom-main.svg)

## What the drawings cannot show exactly like ND

- WaveDrom has no left-pointing arrowhead at the start of a line and no braces; the braces become a "state" row (hatched = NOT ACTIVE). The SVG keeps both.
- WaveDrom draws the edges sloped; ND draws them square.

## Open points

- ND does not say what the left-pointing arrowheads on both lines mean. Our reading, not ND's words: the line goes on further back in time.
- The subscript on BREQ0 is printed like a small letter "o"; the text above writes BREQ₀ with a zero. Read as 0.

## Checked

- Checked against PDF page 220 (400 dpi). Marks ticked: LEADING EDGE and TRAILING EDGE labels with their dashed down arrows and filled heads; BREQ0 and BREQ1 lines with their left arrowheads; the square edges; three braces and NOT ACTIVE / ACTIVE / NOT ACTIVE.
