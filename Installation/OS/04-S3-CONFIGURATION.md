# 04 — S3 Configuration (System Generation)

The **SINTRAN III Configuration Program** (ND-211024, `S3-CONFIGURATION:PROG`) changes system parameters in a
generated SINTRAN III VSX, version K or later. The numbers it can set are limited by the maximum values the
SINTRAN was generated with; a larger value needs a new SINTRAN from ND.

Sources: [System Supervisor](../../Operations/SINTRAN/ND-30.003.007%20EN%20SINTRAN%20III%20System%20Supervisor.md)
sections 3.4 and 3.5, and the
[211024C program sheet](../../Reference-Manuals/211024C%20SINTRAN%20III%20Configuration%20program.md).

## When it runs

After SINTRAN is loaded from floppy and the patch file is run (see [05-PATCHES.md](05-PATCHES.md)). The manual
says to set at least the number of background processes, spooling programs and ND-500 processes, and the
spooling device numbers. The changes take effect at the **next cold start**.

## The files

| File (user SYSTEM) | What it is |
|---|---|
| `S3-CONFIGURATION:PROG` | the program |
| `S3-CONFIGURATION:CNFG` | its data: the configuration it saves |
| `DDBTABLES:VTM` | terminal definitions; the program needs them |

`S3-CONFIGURATION:PROG` and `:CNFG` are on the golden disk of SINTRAN K (`BIGDISK0-K.txt`, see
[floppy-contents](floppy-contents/README.md)). NEW-SYSTEM installs the program together with SINTRAN. To install
it alone, copy it from the floppy `211024...`; the 211024C sheet gives the steps.

## Using it

Only user SYSTEM may run it: `@S3-CONFIGURATION`. It is a screen program.

| Command | What it does |
|---|---|
| `BACKGROUND`, `IO-COMM`, `LAMU`, `VARIOUS` | menus of parameters that can be changed |
| `SCSI` | initiates SCSI disks (new in version C) |
| `DISPLAY` | shows parameters that cannot be changed |
| `PRINT` | writes the configuration to a file |
| `GENERATE` | saves the changes in the `:CNFG` file and in the save-area of SINTRAN |
| `HELP`, `EXIT` | help; back to SINTRAN |

The program shows four columns: **Current** (in use now), **Next** (applies after the next cold start), **Max**
(the limit of this generated SINTRAN) and **Input** (what you change).

After a new load from floppy, `@S3-CONFIGURATION GENERATE` sets the same configuration again without the menus.

## Not described here

- The single parameters in each menu (System Supervisor section 3.5.2 and on).
- Differences between the SINTRAN versions.
