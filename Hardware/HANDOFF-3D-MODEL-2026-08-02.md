# ND cabinet dimensions for 3D modelling

Dimensions and geometry for building and 3D printing scale models of Norsk Data machines, starting
with the ND-100/CX Compact. The full record, with the source of each number, is
[ND-PHYSICAL-MODELS.md](ND-PHYSICAL-MODELS.md). The finished models are in
[3D-Models/](3D-Models/README.md).

Values marked "measured" were taken with a tape on a real, running ND-100/CX Compact and a real ND-100
Satellite. Where such a measurement and a manual disagree, the measurement is used here.

---

## 1. Sources

| What | Where |
|---|---|
| Full record of sizes, weights and cabinets | [ND-PHYSICAL-MODELS.md](ND-PHYSICAL-MODELS.md) |
| Panel PROM and part-number notes | the nd-120 repository, `Code/68705/readme.md` |

---

## 2. ND-100/CX Compact

### Measured

| Item | Value |
|---|---|
| Overall | 540 wide x 690 high |
| Depth, cabinet only | **710 mm** (620 box + 90 wedge) |
| Depth, including rear fans | **745 mm** |
| Front projection at the roof | +50 mm |
| Front projection at the lip | +90 mm, at 370 mm above the floor |
| Front projection at the grille face | +45 mm |
| Chamfer at the base | 45 degrees, 20 mm run, down to +25 mm at 10 mm height |
| Grille: flat top / louvred / count | 80 mm flat, 270 mm louvred, **17 louvres**, about 16 mm pitch |
| Base frame | 40 mm metal, side panels rest on it |
| Castor clearance | about 10 mm, wheels not modelled |
| Rear fans | 3 off, 120 mm square, 35 mm out the back, 30 mm apart, tops 40 mm below the roof |
| Operator panel fascia | **455 x 53 mm** (from the PCB pad grid, +/- 2 percent) |
| Cabinet plan | square - upper and lower sections are the **same width** |

### Structure

- **Five mouldings** per ND-830102.1B section 2.1.1: front (one screw at the top), two side
  panels (two screws, half turn), top panel (four screws), rear panel (four screws).
- **Two-tone**: dark warm brown on the front panel and base frame; lighter greyer brown on
  the side and top panels; cream badge; black operator panel and recess linings.
- **The top section is three planes**: outer wedge face (badge), a **vertical** recess back
  wall carrying the black modules, and an **outward-angled** operator panel face.
- The badge is an **applied label with rounded ends**, 5 mm clear above and below - a decal,
  not moulded geometry. Model text varies: ND-100/CX, ND-110/CX, ND-5000/CX, tpServer A25.
- The **ND mark is a dot matrix**: 18 x 8 square grid, 120 dots, dot diameter 0.93 of pitch,
  and the gap between the N and the D is 1.5 pitches rather than 1.

### Not measured

- **The recess depth.** With it, the angle of the sloping recess wall could be calculated from the
  known 10 mm run. Without it, the angle is a guess.
- Whether the dark area on the front is one opening with a bar or two separate openings.
- Whether the three ribs on top of the side panels are open vents or solid mouldings.

---

## 3. ND-100 Satellite

Only the **230 mm width** has been measured, and it matches the published table. Front face
layout is known from photographs: badge, drive bay with a **5 1/4 inch floppy turned 90
degrees on its side**, cream keyswitch plate (LOCKED / ON / STANDBY) and cream button plate
with six buttons in two groups of three, then the same grille profile as the Compact but
narrower. Colours match the Compact, but the control plates are **cream with dark legends**,
the inverse of the Compact's black panel.

Its section (the side profile) has not been measured. A model of it has to borrow the profile of the
Compact.

---

## 4. Easy mistakes

1. **The grille face is +45, not +20.** The 20 mm figure is the run of the base chamfer. Mixing them
   up makes the lip look twice as deep as it is.
2. **The fans are on the REAR, not the top.** Their 35 mm projection is what makes the measured depth
   agree with the published 740 mm.
3. **The underside of the overhang faces downward.** In an isometric drawing seen from above it must
   not be drawn; if it is, the shape looks physically impossible.
4. **The brochure cabinet photo cannot be measured.** It is a photo of a *bound* brochure, so the page
   curves; width-scaling and height-scaling disagree by 4 percent, and perspective rectification
   cannot fix page curvature.
5. **Two operator panel variants exist**, same size, different keyswitch legends:
   ND-323163 / PCB 1835B reads LOCKED / ON / STANDBY; ND-323165 / PCB 1844B-2 reads
   ON LOCK / ON / OFF. The machine measured here has the 1835 variant.

---

## 5. Measuring a panel from a photograph

**PCB photographs contain their own ruler.** Through-hole pads sit on a 2.54 mm grid.
Autocorrelate the brightness along a pad row, fit about 30 autocorrelation harmonics through
the origin, and the image yields an absolute mm/px scale with no assumed dimension anywhere.
Two independent photographs of the same board agreed to 0.2 percent, which is what makes the
455 x 53 mm operator panel trustworthy.

It fails on sparsely populated boards - it was tried on the ND-322691 panel board and
returned a broad envelope rather than a comb, so that panel has **no** published size, only a
measured aspect ratio of 1.847 and an assumed width.

---

## 6. Other cabinets, not known

- The **large 1690 x 600 cabinet**: no detail of the front.
- The **ND-100 6-module cabinet**: the heights of its six bays.
