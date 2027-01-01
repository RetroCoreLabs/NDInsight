# Installing User Environment C02 from floppy

> Status: NOT COMPLETE. On sintranx the installer starts and then stops at monitor call 244B. Not run on real SINTRAN yet.
> Product: [../README.md](../README.md) - Version C03 (installed on real SINTRAN): [../ND-210518C03/INSTALL-FROM-FLOPPY.md](../ND-210518C03/INSTALL-FROM-FLOPPY.md)

Everything measured on this page is from sintranx. For an install that was finished, see the C03 page.

## 1. The floppy

| Volume name | Catalogue id | Image md5 | Disk n of m |
|---|---|---|---|
| `210518C02-EN-01D` | `nd-210518-c02-d1-c339bde8` | `c339bde88a55217fd71d5cf62e744eb5` | not measured yet |

Source: norskdata-software-archive `catalog/floppies.json`. Installer on the floppy:
`(FLOPPY-USER)UE-INSTALL-C01`. Whether more C02 floppies are needed: not measured yet.

## 2. Before you start

- Log in as SYSTEM.
- Give user USER-ENVIRONMENT space first: `GIVE-USER-SPACE PACK-ONE:USER-ENVIRONMENT 340`. This is what was
  typed. The installer itself says that it needs about 1230 pages (section 6).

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

| Step | Real SINTRAN | sintranx | Same? |
|---|---|---|---|
| Space check | not run yet | prints "This installation requires approx. 1230 pages on user USER-ENVIRONMENT." | - |
| Next step | not run yet | stops: `GetDirEntry (244B) from the ND-100, directory 50B (210518C02-EN-01D on FLOPPY-DISC-1 unit 0): the host gives no directory record for an entered directory`, at P=074101 | - |

## 7. Known problems

- On sintranx the monitor call GetDirEntry (MON 244B) gave no directory record for the entered
  floppy, and the installer stopped there.

## 8. Not measured yet

- Everything on real SINTRAN; the question texts; files made; the check.

## 9. Sources

- norskdata-software-archive `catalog/floppies.json` (volume name and md5).
