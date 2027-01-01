# L-VSX-500-07: the distribution floppy's page map compared with the segments on an installed disk

What the distribution floppy says, next to the carved segments in
[`../../../sintran-segment-carver/versions/L-VSX-500/`](../../../sintran-segment-carver/versions/L-VSX-500/).

Facts are marked **[VERIFIED]** when read directly out of a file, and
**[INFERRED]** when derived.

---

## The mapping rule

**[VERIFIED]** The `:DATA` stream states it itself:

> `NOTE THAT THE ABOVE SYMBOLS STATES BLOCK ADDRESSES FOR THE RESPECTIVE
> AREAS AND MUST BE CALCULATED FROM PAGE NUMBER`

So the layout parameters are **SEGFIL page numbers** — the same quantity as
`madr` in `segment-facts.json`.

**[INFERRED]** but exact on 28 of 32 parameters: take the leading additive
terms in octal and discard the trailing `-N` (a length / in-page offset, not
part of the address), then subtract the image base `0o200`:

```
madr = (sum of leading additive terms, octal) - 0o200
```

## Agreement

**[VERIFIED]** 28 exact matches against carved `madr`:

| parameter | raw | page | madr | carved segment |
|---|---|---|---|---|
| `PCCS` common code/start | `200` | 0o200 | 0 | `S3IMAGE` |
| `PSY` system segment | `355-62` | 0o355 | 0o155 | `S3SSYS` |
| `PSPD` spooling datafields | `360-72` | 0o360 | 0o160 | `S3SSPD` |
| `PXP` ext common | `361-13` | 0o361 | 0o161 | `S3SECOM` |
| `PRP` / `PMP` / `PIP` | `363` / `446` / `531-15` | | 0o163 / 0o246 / 0o331 | `S3SRPIT` / `S3SMPIT` / `S3SIPIT` |
| `P5P` / `P5M` | `200+414-13` / `200+421-20` | | 0o414 / 0o421 | `S3S5PIT` / `S3SSM5` |
| `PSTB` segment table | `200+501` | | 0o501 | `S3SSGT` |
| `PU1` / `PU2` | `200+521` / `200+561` | | 0o521 / 0o561 | `S3SU110` / `S3SU120` |
| `PFS` / `PCS` / `PSM` | `200+621` / `706` / `773` | | 0o621 / 0o706 / 0o773 | `S3SFS` / `S3SCP` / `S3SSM` |
| `PXK` / `PXR` / `PXF` | `200+1037` / `1067` / `1137` | | 0o1037 / 0o1067 / 0o1137 | `S3SXMK` / `S3SXROU` / `S3SXMFI` |
| `PNM` / `PDM` / `PNS` / `PNN` | `200+1225` / `1233` / `1237` / `1323` | | | `S3SDNAM` / `S3SDMWD` / `S3SNKSE` / `S3SNKNA` |
| `PEC` / `PED` / `PPM` / `PEX` / `PBO` / `PMT` | `200+1423`…`1767` | | | `S3SERWC` / `S3SERWD` / `S3SPRMA` / `S3SEVMS` / `S3SBOPC` / `S3SMTSE` |

## What the floppy adds

### 1. Segments 60 and 61 are XMSG kernel and XMSG XROUT

**[VERIFIED]** The floppy names the two save areas apart:

| parameter | page | segment | meaning |
|---|---|---|---|
| `PXK=200+1037` | 0o1037 | `S3SXMK` | XMSG **kernel** |
| `PXR=200+1067` | 0o1067 | `S3SXROU` | XMSG **XROUT** |

The macro legend (`PXRO` → XROUT) is in `inputs/distribution-layout-params.txt`.

### 2. A third witness for the segment names

**[VERIFIED]** 30 records in `segment-facts.json` were rated `confidence: "medium"` *solely* because the
OCR'd manual §8.3 name disagreed with the live `LIST-SEGMENT` name — e.g.
manual `#74 name=S3IDMWD` against live `S3SXMK`, because the manual's rows
are shifted by one in that region (`EXTRACTING-SEGMENTS.md` §8 documents the
OCR damage). The floppy is a **third, independent, non-OCR witness** and it backs the
live names.

### 3. One damaged line in the symbol table

**[VERIFIED]** `SINTRAN/NPL-SOURCE/SYMBOLS/L07/SYMBOL-1-LIST.SYMB.TXT`
line 6140 reads `ENT0-011302` (hyphen). The floppy has `ENT0=011302`, which is right.
This is the **only** differing line across all five comparable tables; the
rest are byte-identical.

### 4. An open conflict: `PRD` and `S3SDPIT`

**[VERIFIED]** `PRD` is documented in the floppy legend as *"RESIDENT DATA
PART ONE"* and resolves to page 0o300 → madr 0o100. The carve names madr
0o100 `S3SDPIT` — *"Save of DPIT"*.

These disagree, and it is **[OPEN]** which is right. The
resident-data area and the DPIT save area may overlap, or the `-2`
suffix in `PRD=300-2` may change the interpretation.

### 5. Parameters below the image base: not resolved

**[VERIFIED]** `PPOP=1`, `PEP=100-14`, `PRL=137-14` sit *below* the `0o200`
base, so the `-0o200` rule does not apply. Their nearest carved neighbours
`S3SERRP` (0o77) and `S3SRTC` (0o136) are off by exactly one page.
**[INFERRED]** these address a bootstrap / error-program / RT-loader
pre-image area with a different convention.

---

## The rest of the stream

The remaining ~1.08 MB of `SINTRAN-L-1:DATA` after the 7,457-byte header is
the **as-shipped, un-patched system** in BPUN loadable form (first control
byte at offset 7897; 273,595 of 1,095,538 bytes have the high bit set). It holds 22 `)9READ` blocks. The block
format inside the stream is **not verified**.

The carved segments come from an **installed** system, which has a
segment `S3PATCH` at madr 0o4506. Comparing the decoded blocks with the carved `.bin` files would separate *what ND
shipped* from *what this installation became*; the carve alone cannot do that.
