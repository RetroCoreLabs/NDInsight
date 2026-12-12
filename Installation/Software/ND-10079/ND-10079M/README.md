# ND-10079M - NOTIS-WP for ND-100, version M (revisions M05, M07, M08)

> Status: IN-PROGRESS   -   Install source: [PD] (M07 and M05 sheets) and [FLOPPY] (macro text in the installer)

| Field | Value |
|-------|-------|
| Part number | `ND-10079M` |
| Base product | [`ND-10079`](../README.md) |
| Version | M (M07 and M08 use the installer `INST-WP-100-M04:PROG`, md5 3a6401d1f457540938b4cd674cbcf400 on all four images checked) |
| Release date | M07 sheet dated 87.05.11 (information report 870430); M08 floppy files dated 1988-03-23 |
| CPU target | ND-100 |
| OS requirement | SINTRAN III version I or newer [PD] |

## Description

Revision M07 was released so that WP version M can print on the new ND-616CN printer; it also corrects editor,
print, inspect and text formatter errors [PD, information report 20]. M08 has no sheet in this repository.

## Prerequisites

- **Hardware:** memory 250 Kb + (50-80) Kb per user for 1-5 users (300 Kb for 6-15, 350 Kb above 16), plus 100 Kb if
  the text formatter is used [PD 3.2]. The ND-616CN printer needs SINTRAN K [PD].
- **Software and OS:** SINTRAN III I or newer. SINTRAN I needs revision level 610. All terminals must use XON/XOFF
  [PD report 20]. Friend access between the users involved must be RWACD [PD report 20].
- **Dependency products:** none named for M.
- **Disk:** SYSTEM 159 pages / 12 files; NOTIS user 340 pages / 9 files; program user (default BPUN-FILES) 459 pages /
  7 files. Per extra language: NOTIS user 322 pages / 8 files, program user 176 pages / 2 files. Permanent: SYSTEM 12
  pages / 2 files [PD pages 29-30].
- **Segments:** sheet says 6 plus 2 per extra language and 519 segment-file pages plus 237 per language; the
  installer macro counts 5 plus 2 per language and 294 pages plus the language share. The sources disagree.

## Release package

| Part | This release |
|------|--------------|
| Program Description | [10079M07_NOTIS-WP_for_ND-100.md](../../../Installation-Description/10079M07_NOTIS-WP_for_ND-100.md) |
| Installation | PD section 5 and the installer macro (below) |
| Diskette list | pages 1-21 of the same file |
| Revision log | information report 20 in the same file |

## Distribution media (Norwegian, single density, M07 and M08)

| Order | M07 volume | M08 volume | Key files |
|---|---|---|---|
| 1 | `10079M07-XX-1S` | `10079M08-XX-1S` | `INST-WP-100-M04:PROG`, `WP-SETUP-M03:XCOM`, `DDBTABLES-E04/E05:VTM`, `WP-PRINTERS-L03/L04:SYMB`, `TF-LIB-COMPRESS:PROG` |
| 2 | `10079M07-XX-2S` | `10079M08-XX-2S` | `WP-EDITOR`, `WP-CMD` |
| 3 | `10079M07-XX-3S` | `10079M08-XX-3S` | `WP-PRM`, `WP-UTIL`, `WP-HYPH` |
| 4 | `10079M07-NO-1S` | `10079M08-NO-1S` | `WP-MAIN-NO`, `NYE-FUNK-WP-NO-M` (3 files), `LANGUAGE-DEP-NO:LDEP` |
| 5 | `10079M07-NO-2S` | `10079M08-NO-2S` | `NOTIS-TF-NO` (program) |
| 6 | `10079M07-NO-3S` | `10079M08-NO-3S` | `NOTIS-WP-NO-M06:HELP` first part |
| 7 | `10079M07-NO-4S` | `10079M08-NO-4S` | `NOTIS-WP-NO-M06:HELP` rest, `INIT`, `ERR`, `NOTIS-TF-NO:LIB`, `TAB-HY-NO-J1:HBRF` |

md5 values are in the family guide, rows 1 and 2.

## Installation procedure

1. [PD] Log in as SYSTEM, turn User Environment off on the terminal.
2. [PD] `ENTER-DIRECTORY 10079M,FLOPPY-DISC-1,0` then `(10079M:FLOPPY-USER)INST-WP-100-M`. Whether the short name
   works for the volume names in the archive: UNKNOWN (family guide E2).
3. [FLOPPY] Answer: continue, then I (install), language, program user, NOTIS user, change level; insert floppies when
   asked.
4. [FLOPPY] The installer copies the files, writes `WP-100-DUMP-M:MODE` in the program user's area, runs it with
   `@MODE ...,,` (RT-LOADER clear and delete of each segment name, `@DUMP-PROGRAM-REENTRANT` for `NOTIS-WP-NO-M` and
   `NOTIS-TF-NO-M`, `@LOAD-REENTRANT-SEGMENT` for the PRM, HYPH, UTIL, CMD and EDITOR parts), then starts WP once.
5. [PD] Add `@MODE (program user)WP-100-DUMP-M:MODE,,` to HENT-MODE so the subsystem comes back after a cold start.
   The target machine has no HENT-MODE:MODE: UNKNOWN (E4).

Full command text and the outside-versus-typed split: [../../NOTIS-FAMILY-INSTALL-GUIDE.md](../../NOTIS-FAMILY-INSTALL-GUIDE.md), sections 4 and 6.

## Configuration after install

Defaults asked by the installer [PD 5.2]: expand mode Y, alternative delete Y, fetch INIT file Y, justify at word
wrap Y, justify at CR N, append mode N, storage format 7, changes before backup 250, cancel after delete Y, command
menu Y, use document storage N, horizontal step 50, vertical step 93, scroll on down arrow Y, hyphenation N, fill
mode C. The macro text shows standard terminal type 93 and the sheet's "standard value for EXPAND MODE is changed to
N" [PD report 20]; the two differ on expand mode (sheet table Y, report N).

## Provenance and open items

- Sources: M07 and M05 sheets; macro text read from `INST-WP-100-M04:PROG` and `WP-SETUP-M03:XCOM` after clearing bit 7.
- Open: E1 to E7 and E9 in the family guide.

---
**Parent:** [../README.md](../README.md) (ND-10079 product overview)
