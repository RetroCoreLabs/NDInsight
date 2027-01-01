# 3D print models of the ND cabinets

**These are the FIRST-CUT models, generated from tape measurements by script on
2026-08-03. They are NOT the current models.** The hand-built FreeCAD models beside
them - `ND100-Satellite.FCStd`, `ND100-Compact.FCStd`, `ND5900.FCStd`,
`ND246-Terminal.FCStd` and the STLs exported from them - came the next day and carry
far more detail. Use those to print.

What is kept here is the two generator SCRIPTS, because they build a cabinet from raw
numbers in code: change a measurement, re-run, get a new STL at any scale. That is
useful when a measurement is corrected, and it is not something the FreeCAD files do.

Test-print models at **1:10**, generated from the owner's tape measurements recorded in
[ND-PHYSICAL-MODELS.md](../ND-PHYSICAL-MODELS.md). Watertight binary STL - drag straight
into Bambu Studio. Print flat on the base, no supports needed.

| File | Machine | Printed size (W x D x H) |
|---|---|---|
| `satellite-1to10.stl` | ND-100 Satellite | 23 x 71.7 x 50 mm |
| `compact-1to10.stl` | ND-100/CX Compact | 54 x 74.5 x 69 mm |

Regenerate with `python satellite_stl.py` / `python compact_stl.py`
(needs `pip install trimesh manifold3d shapely numpy`; output paths are set at the
bottom of each script). Change the `SCALE` / `apply_scale` value for other sizes.

## The ND 246 terminal model

`ND246-Terminal.FCStd` (with `.obj` / `.mtl` at full size in mm) is drawn from the factory numbers:
cabinet, keyboard and stand sizes are in the product sheet,
[ND-246-A1-EN.md](../../Installation/Product-Info/ND-246-A1-EN.md). The TDV 2215 datasheet gives the
same mechanical numbers.

- The stand can put the cabinet bottom 130 to 220 mm above the desk; the model uses 175 mm.
- The text area of the 15 inch screen is 260 x 195 mm, green on dark green (TDV 2215 datasheet).
- Key colours, from a colour photo of a real keyboard: letters, digits, the number pad digits and space are
  white; ESC, MARK to WORD, the edit block, the F-keys and the strip with the PUSH-key texts are orange;
  P1 to P8, LOCAL and the arrows are tan.
- Drawn by eye from photos, not measured: the bezel recess (340 x 280 mm), the vent slots, the neck
  column and the place of each key (round caps at 19 mm pitch). No keyboard cable is modelled.
- For Unity: copy both `.obj` and `.mtl`, scale 0.001, rotation X = -90. The terminal stands on z = 0.

## What is measured vs assumed

Everything dimensioned in the record file is used as measured. Marked assumptions:

**Satellite**
- Lip height set at 240 mm (projections +25/+68/+55 are measured, the HEIGHT of the
  lip nose is not)
- Grille louvres: 14 indicative - count and top edge still open
- Recess depth 16 taken from the Compact
- No stand - the model is the box only, per the owner
- Side air-filter cuts omitted (0.6 mm at this scale, unprintable)

**Compact**
- Lip drawn as a simple diagonal return - the nose radius and concave fillet are
  unmeasured (items A-G on the worksheet)
- Rear fan group drawn centred - not confirmed
- Operator panel drawn on the main slope; its extra outward angle (~16 mm at the end)
  is not modelled at this scale
- The 10 mm castor gap is not modelled; the model base is the front panel bottom

At 1:10 most of these are below one layer height. They matter for the final large-scale
model, not the test print.
