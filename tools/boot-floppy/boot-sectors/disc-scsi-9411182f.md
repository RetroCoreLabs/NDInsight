# disc-scsi-9411182f

Real ND-100 **mass-storage boot page** - page 0, bytes 0..1999 of an installed SINTRAN III system disc.

| | |
|---|---|
| sha256 | `9411182f0c7c1611c1c17a84cc2353d4f95cfd1038c46ffb3c0b68301e5c798e` |
| size | 2000 bytes (1000 words) |
| word 0 | `150405` (PIOF) |
| KLIOX word index | 000107B |
| KLIOX value | 170400 |
| implied HDEV | n/a (not a literal IOX - SCSI uses IOXT) |
| YSWTY | 3 = SCSI (SCSWD) |

**Extracted from (read-only):**

- `D:\ND\SI1.img`

**How this page was produced on the real machine** - SINTRAN's own COLD-START/RESTART-SYSTEM code (`PH-P2-OPPSTART.NPL`, PL011) reads page 0, copies the fixed LOAD PROGRAM `RELOA..LDEND` (0270B = 184 words) plus the disc-type-specific *swap driver* (1350B = 744 words) into it, patches the parameter words (KLIOX = `IOX HDEV+4`, KLHDE = HDEV, YSWTY, NOBLK, DYBLS, LDRAD, ADR2B, KLRC1, KBLSZ), and writes the page back.
