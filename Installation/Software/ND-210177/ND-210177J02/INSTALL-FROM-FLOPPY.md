# Installing COBOL-500 J02 from floppy

> Status: NOT INSTALLED. On SINTRAN III L the floppy could not be entered as a directory. On sintranx the compiler does not start.
> Version page: [README.md](README.md) - Product: [../README.md](../README.md) - Tool data: [../TOOLCHAIN.md](../TOOLCHAIN.md)

The results on real SINTRAN III L are from the nd100x emulator with an image of the floppy. They
have not been tried on a real machine.

## 1. The floppy

| Volume name | Catalogue id | Image md5 | Disk n of m |
|---|---|---|---|
| `210177J02-XX-01D` | `nd-210177-j02-d1-7ac060f5` | `7ac060f5f683d8504ef735abd8c56479` | 1 of 1 |

Source: norskdata-software-archive `catalog/floppies.json`. There is no installer program on the
floppy. The compiler is a :LINK/:DSEG/:PSEG domain with its own DESCRIPTION-FILE:DESC, and there are
two Linkage-Loader mode files, IS-MULTI-K00:MODE and COBOL-LIB-J02:MODE.

## 2. Before you start

- Log in as SYSTEM.

## 3. What to type

This is the order that follows from the mode files (see [README.md](README.md)). It has not worked
yet: the first command fails, see section 6.

```
@ENTER-DIRECTORY 210177J02-XX-01D,FLOPPY-DISC-1,0,
@ND-500-MONITOR
LIST-DOMAINS
EXIT
@ND (210177J02-XX-01D:FLOPPY-USER)COBOL-500-J02
@ND-500-MONITOR
LINKAGE-LOADER
MODE (210177J02-XX-01D:FLOPPY-USER)IS-MULTI-K00:MODE
MODE (210177J02-XX-01D:FLOPPY-USER)COBOL-LIB-J02:MODE
```

## 4. Files the install made

None. Nothing was installed.

## 5. How to check it worked

Not measured yet.

## 6. Real SINTRAN and sintranx

| Step | Real SINTRAN III L (nd100x) | sintranx | Same? |
|---|---|---|---|
| `ENTER-DIRECTORY 210177J02-XX-01D,FLOPPY-DISC-1,0,` | `OUTSIDE DEVICE LIMITS` | the floppy was entered; the command used was not noted | - |
| `ENTER-DIRECTORY 210177J02-XX-01D,F-D-1,,,` | `OUTSIDE DEVICE LIMITS` | not run yet | - |
| `LIST-DIRECTORIES-ENTERED` after that | shows only PACK-ONE | not run yet | - |
| `LIST-DOMAINS` with the floppy entered | not run: the floppy is not entered | `DESCRIPTION FILE ERROR: DESCRIPTION-FILE` / `NO SUCH FILE NAME` | - |
| `ND (210177J02-XX-01D:FLOPPY-USER)COBOL-500-J02` | `DIRECTORY NOT ENTERED` | `NO SPACE IN DEFAULT DIRECTORIES` | - |
| `ND-500-MONITOR` | `NO SUCH FILE NAME` on the disk used | not run yet | - |

On real SINTRAN the floppy was never entered, so nothing was installed and no file was made. Why
SINTRAN answers `OUTSIDE DEVICE LIMITS` is not known. It can be the emulated floppy drive, the
image or the floppy.

## 7. Known problems

- SINTRAN III L on nd100x does not enter this floppy (section 6).
- On sintranx `ND (volume:FLOPPY-USER)program` ends with error 73B (`NO SPACE IN DEFAULT DIRECTORIES`).

## 8. Not measured yet

- Everything after the first command on real SINTRAN.

## 9. Sources

- The mode files on the floppy, printed in [README.md](README.md).
- norskdata-software-archive `catalog/floppies.json` (volume name and md5).
