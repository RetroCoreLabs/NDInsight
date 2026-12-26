# Installing User Environment C02 from floppy

> Status: PARTIAL. sintranx m19: stops at MON 244B on the entered floppy. Real SINTRAN: not run yet.
> Product: [../README.md](../README.md) - Version C03 (installed on real SINTRAN): [../ND-210518C03/INSTALL-FROM-FLOPPY.md](../ND-210518C03/INSTALL-FROM-FLOPPY.md)

## 1. The floppy

| Volume name | Catalogue id | Image md5 | Disk n of m |
|---|---|---|---|
| `210518C02-EN-01D` | `nd-210518-c02-d1-c339bde8` | `c339bde88a55217fd71d5cf62e744eb5` | not measured yet |

Installer: `(FLOPPY-USER)UE-INSTALL-C01` on the floppy (the name typed in the run below).
Whether more C02 floppies are needed: not measured yet.

## 2. Before you start

- sintranx m19 test root, SYSTEM.
- `GIVE-USER-SPACE PACK-ONE:USER-ENVIRONMENT 340` typed first.

## 3. What was typed, and every question with its answer

```
@GIVE-USER-SPACE PACK-ONE:USER-ENVIRONMENT 340
@ENTER-DIRECTORY ,FLOPPY-DISC-1,0
@(210518C02-EN-01D:FLOPPY-USER)UE-INSTALL-C01
  answers in order: RETURN, A, Y, Y, then RETURN at each prompt except N at the 6th
```

The question texts: not measured yet for C02 (the C03 questions are on the C03 page).

## 4. Files the install made

Not measured yet.

## 5. How to check it worked

Not measured yet.

## 6. Real SINTRAN and sintranx

| Step | Real SINTRAN (lane 2) | sintranx m19 (2026-12-26) | Same? |
|---|---|---|---|
| Space check | not run yet | prints "This installation requires approx. 1230 pages on user USER-ENVIRONMENT." | - |
| Next step | not run yet | stops: `GetDirEntry (244B) from the ND-100, directory 50B (210518C02-EN-01D on FLOPPY-DISC-1 unit 0): the host gives no directory record for an entered directory`, at P=074101 | - |

## 7. Known problems

- sintranx m19: MON 244B GetDirEntry gives no directory record for the entered floppy (plan
  question 67, new-planc repository, `docs/measurements/test-system-layout-2026-12-13.md`).

## 8. Not measured yet

- Everything on real SINTRAN; the question texts; files made; the check.

## 9. Sources

- WSL `~/app-keep/sys-ue19-m19-m19` (`screen.txt` read for this page; the installer's logs
  UE-INSTALL-C01-*.LOG and UE-INSTALL-C-*.LOG are there too).
- Floppy record: norskdata-software-archive `catalog/floppies.json`.
