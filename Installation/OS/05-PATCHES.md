# 05 — Applying Patches

SINTRAN must be patched each time it is loaded from floppy. The **patch file** comes on a floppy of its own and
holds ND's corrections and additions for one SINTRAN version.

Source: [System Supervisor](../../Operations/SINTRAN/ND-30.003.007%20EN%20SINTRAN%20III%20System%20Supervisor.md)
sections 3.4 and 12.1.

## Rules

- A patch file is only for the SINTRAN version it was made for (K patches for K).
- It must be run on a **fresh copy** of SINTRAN. A new patch file means: load SINTRAN from floppy again, then
  run the patch file.
- The revision level is on the label of the floppy; a higher letter is newer. `@LIST-TITLE` shows the level of
  the running system.

## Order in the installation

1. Load SINTRAN from floppy ([02-BOOTSTRAP-MACM.md](02-BOOTSTRAP-MACM.md)).
2. Run `NEW-SYSTEM`. It asks `Do you want to run the patch-file (def=Y)?` and
   `Defining SEGFILE and loading DMAC (def=Y)?`. It also copies the symbol lists to user SYSTEM.
3. Check the result (below). Diagnostics in the log: the manual says to load SINTRAN once more.
4. Add your own extra patches, if any (Appendix H.7 of the manual has an example).
5. Set the configuration ([04-S3-CONFIGURATION.md](04-S3-CONFIGURATION.md)).
6. Cold start.

## Checking the result

| File on user SYSTEM | What it holds |
|---|---|
| `PATCHES:OUT` | the log of the patching; it should contain `*** 000000 DIAGNOSTICS ***` |
| `PATCH:OUT` (manual), `PATCH-FILE:OUT` (golden disk) | comments to each patch: what it corrects |

`PATCHES:OUT` and `PATCH-FILE:OUT` are on the golden disk of SINTRAN K (`BIGDISK0-K.txt`). That `PATCH-FILE:OUT`
is the same file as the manual's `PATCH:OUT` is a guess from the names.

The distribution archives hold the patch files as text: `FILE-INFO/ND-PATCH-SIN-K.txt` (SINTRAN K),
`FILE-INFO/ND-PATCH-SIN-M.TXT` and `Admin/PATCH-LOG.txt` (SINTRAN M). They are not in this repository.

## Not described here

- The layout of a patch file, and the patches of each version one by one.
