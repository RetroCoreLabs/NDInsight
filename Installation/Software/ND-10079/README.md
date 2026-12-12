# ND-10079 / ND-210079 - NOTIS-WP (word processor) with NOTIS-TF (text formatter), ND-100

> Status: IN-PROGRESS  -  read from the sheets and floppy files; not yet run on a machine.

| Field | Value |
|-------|-------|
| ND article numbers | `ND-10079` (versions up to M), `ND-210079` (version N) |
| Product name | NOTIS-WP for ND-100, with NOTIS-TF text formatter in the same set |
| Functional category | Office, ND doc-category tag 63 (NOTIS) |
| CPU target | ND-100 |
| OS requirement | M: SINTRAN III version I or newer. N: SINTRAN III J, or K with patch file 3300 or higher (4000 if remote), plus User Environment B or newer |
| Related products | NOTIS-DS (document storage), NOTIS-CALC, NOTIS-BG, NOTIS-ENCRYPT, User Environment (ND-210518), SPRINT (ND-211056) |

## Description

NOTIS-WP is Norsk Data's screen word processor for the ND-NOTIS terminals. NOTIS-TF is the text formatter
(macro language, footnotes, index, contents list). Both come on the same floppies and are installed together by
one installer. A language is chosen at install time; the help texts, error texts, example documents and
hyphenation tables differ per language, the programs `WP-EDITOR`, `WP-CMD`, `WP-PRM`, `WP-UTIL`, `WP-HYPH`
are shared.

## Versions

| Version | Subfolder | Status | Notes |
|---------|-----------|--------|-------|
| M05 | - | floppies only (2 double density, Norwegian and English) | installer `INST-WP-100-M02` |
| M07 | [ND-10079M](ND-10079M/README.md) | sheet transcribed in this repository | 7 single density floppies Norwegian |
| M08 | [ND-10079M](ND-10079M/README.md) | floppies only, no sheet | same installer file as M07 (same md5) |
| N07, N08 | - | sheet for N07 only | 4 double density floppies per language; needs User Environment |
| L00, L01 | - | floppies only | no sheet |

Full floppy list with volume names and md5: [../NOTIS-FAMILY-INSTALL-GUIDE.md](../NOTIS-FAMILY-INSTALL-GUIDE.md), rows 1 to 7.

## Documentation

- Program description M07 and M05: [../../Installation-Description/10079M07_NOTIS-WP_for_ND-100.md](../../Installation-Description/10079M07_NOTIS-WP_for_ND-100.md), [../../Installation-Description/10079M05_NOTIS-WP_for_ND-100.md](../../Installation-Description/10079M05_NOTIS-WP_for_ND-100.md)
- Program description N07: [../../../Reference-Manuals/Notis/210079N_NOTIS-WP_for_ND-100.md](../../../Reference-Manuals/Notis/210079N_NOTIS-WP_for_ND-100.md)
- Product information: [../../Product-Info/ND-210079-A1-EN.md](../../Product-Info/ND-210079-A1-EN.md), [../../Product-Info/ND-10079-B2-EN.md](../../Product-Info/ND-10079-B2-EN.md) (the second one describes the early TED-WP editor)
- Manuals: [../../../Reference-Manuals/Notis/README.md](../../../Reference-Manuals/Notis/README.md)
- Archive page mistake: the archive's `products/ND-210079.yaml` links `ND-895045-1A-EN` as installation description; that document is the sheet for NOTIS-DS for ND-500/5000, not for WP.

## Provenance and open items

- Sources: the sheets above; macro text inside `INST-WP-100-M04:PROG` and `WP-INST-100-N08:PROG` on the floppies.
- Open: see section 8 of the family guide (E1 to E13).

---
**Parent:** [../README.md](../README.md) (Software catalog)
