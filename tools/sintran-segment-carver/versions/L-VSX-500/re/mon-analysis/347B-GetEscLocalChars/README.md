# MON 347B (octal) - in L07 the same code as MON 230B: get the escape and local characters

In SINTRAN III VSX/500 **L07**, MON 347B runs the 230B worker `MGDAE` (047072B). The manual's
name for 347B, NucleusFunction, does not describe what this version does. MON 227B is the set
twin, `MSDAE` (047070B), two words earlier. All values octal.

- Listing: [`347B-GetEscLocalChars.ASM`](347B-GetEscLocalChars.ASM) (MGDAE, MSDAE and FDATA)
- Emulator model: [`347B-GetEscLocalChars.pseudo.c`](347B-GetEscLocalChars.pseudo.c)

## Dispatch (all byte-proven)

| Role | Segment | Address | Byte offset | Value |
|------|---------|---------|-------------|-------|
| GOTAB[347B] | `026-S3IMPIT` | `071602B` | 32516 | `072114B` = MFELL (to MCTAB) |
| MCTAB[347B] | `044-S3IDPIT` | `006167B` | 2286 | `047072B` = MGDAE |
| MCTAB[230B] | `044-S3IDPIT` | `006050B` | | `047072B` = MGDAE |
| MCTAB[227B] | `044-S3IDPIT` | `006047B` | | `047070B` = MSDAE |
| worker | `025-S3IRPIT` (load 032000B) | `047070B-047116B` | 13428 (047072B) | |

GOTAB was checked against slots 0 (MFELL), 1 (M1 071633B) and 2 (M2 071635B).

## What it does

1. `FDATA` (044327B) finds the datafield. The device is the caller's **T**. On a device
   100B-177B, a device with no datafield, or a datafield whose word 3 lacks bit 13B, it goes
   straight back to the program through `RET`: **nothing is set, A is not changed, no skip**.
   With `BACKG` (004004B) nonzero it takes the datafield from the field at 144200B instead
   (words -146B/-103B; names INFERRED from value matches).
2. Get (230B, 347B): A := datafield word `CESCP` (-16B). Set (227B): `CESCP` := caller's A, and
   on a TAD (word 3 bit 4) `CMSDAE` sends the change.
3. Return through `RET` **without** a skip in every case.

The lane-2 rows in `Developer/MON/calls/227B_SetEscLocalChars.yaml` (230B gives back what 227B
set, on terminals 1 and 39, back at P+1) agree with this. That those terminals' datafields have
word 3 bit 13B set follows from it working; it was not read from a live machine.

## Open

- **Measured 2026-12-13, and it disagrees with this folder:** on lane 2 347B gave A 101025B (NNOTI) at P+1 for T 1,
  44B, 2 and 100B, where 230B in the same run gave the escape character (nd-lang probe R21B,
  `docs/measurements/moncall-321b-other-terminal-lane2-2026-12-13.md`). 047072B is symbol `SERVE`, the NUCLEUS
  door (`../../domino-nucleus-io/NUCLEUS-PRIMITIVES-CARVE.md` section 6, listing `a-snucl-enkic.txt`): with no
  NUCLEUS server (word 1 of datafield 125153B 0) it loads NNOTI. Which of the two listings of 047072B is the code that runs for
  347B was not traced; the lane-2 answer fits SERVE, not MGDAE.
- `XSETB` was read only as far as the listing; that it maps the datafield into a window is INFERRED.
- 347B in K05 or M06 was not checked.
