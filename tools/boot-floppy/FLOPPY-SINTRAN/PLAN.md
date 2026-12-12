# FLOPPY-SINTRAN - plan: what does DMASRV do?

Status: written 2026-10-21. Nothing on this list is started. Everything marked MEASURED was read from the files in
this folder; everything marked INFERRED or HYPOTHESIS is not proven.

## Goal

Find out what the real-time program `DMASRV` (segment file `files/DMA-SERVER.SEGM`) does, why the start-up mode
file starts XMSG for it, and whether it is how files were moved to an ND machine after booting this floppy.

## Hypothesis (Ronny)

HYPOTHESIS: the DMA server is a way to transfer files to an ND machine over XMSG after the machine has booted
this special floppy, and possibly the BACKUP-SYSTEM can be used to do the transfer. Not proven.

## Known facts

MEASURED, from `files/START-UP.MODE` (82 bytes, dated 1985-08-29):

```
@SINTRAN-SERVICE-PROGRAM
@START-XMSG
@START-XMSG
@EXIT
@RT DMASRV
@CONTINUE
```

- `START-UP.OUT` (195 bytes, dated 1985-08-21, from the original image) shows the first `START-XMSG` gives "ERROR:
  Command timeout - no reaction from XMSG" and the second gives "OK: XMSG started." After `@CONTINUE` it shows
  "NO SUCH FILE NAME". What that last error belongs to is unknown. INFERRED: the second `START-XMSG` is a retry
  after a timeout, not a mistake. (A used copy of the image showed the reverse order; it was changed by an
  emulator run, see the hash note in `README.md`.)
- The software archive notes say a boot on a real ND-110/CX (September 2024) with `#1560&` went to the
  BACKUP-SYSTEM without further commands.
- `files/DMA-SERVER.SEGM` has XMSG error texts: "XMSG not running", "XMSG crash", "XMSG out of XT-blocks",
  "XMSG out of ports", "XMSG has no space for name". So DMASRV is a client of XMSG and needs it running first.
  That explains `START-XMSG` before `@RT DMASRV`. No text in DMASRV mentions COSMOS.
- Other texts in the segment: "Communication error", "Illegal segment name", "Not initsiated as server",
  "Communication dead, will finish operation and stop", "RT programs not present", "To old SINTRAN version",
  routine names `SRVSL`, `SRVFR`, `SRVTO`, `SERVER`, and RT program names `DMASRV`, `DMAFR`, `DMATO`, `DMASL`.
- The BACKUP-SYSTEM help text in the system segments says remote directories and devices need the COSMOS
  network system. The floppy has no COSMOS.

INFERRED: `FR`, `TO` and `SL` in the names may mean from, to and slave. Not checked.

## Open questions

1. What does each of `DMASRV`, `DMAFR`, `DMATO`, `DMASL` do, and where are their programs loaded from (the
   "NO SUCH FILE NAME" message)?
2. What messages does DMASRV send and receive over XMSG: port names, message numbers, record layout?
3. Who is the other end (the client)? Another SINTRAN with XMSG, a program on a PC, or the BACKUP-SYSTEM?
4. Is "segment" in "Illegal segment name" a SINTRAN segment (the `SEGMENT-nn.SEGM` files) or a file segment?
5. How does `DMAC-SEGMENT.SEGM` relate to `DMA-SERVER.SEGM`?
6. Why does the first `START-XMSG` time out on this floppy, and does DMASRV start at all (the "NO SUCH FILE NAME")?

## Steps (in this order)

1. DONE 2026-10-21: the reference copy is the original (md5 `c285a0724dc915c560437e095da188a1`), see `README.md`.
2. Find the base address (the load table is in `README.md`, section "Loading into Ghidra") of `files/DMA-SERVER.SEGM`: it is the LOGAD word of its entry in the segment table
   (word 2 of the 8-word entry, in pages; the carver notes `../../sintran-segment-carver/EXTRACTING-SEGMENTS.md`
   sections 5 and 7). The table is read from a running system, so boot the original image in the emulator with the
   debugger and read it. Until then load at base 0 only to read strings and code shape. Then read `files/DMA-SERVER.SEGM`, `files/DMAC-SEGMENT.SEGM` and `files/SYSTEM-SEGMENT.SEGM` as segment files with
   the method in `../../sintran-segment-carver/EXTRACTING-SEGMENTS.md` and
   `../../sintran-segment-carver/RE-MASTER-PLAN.md`. Cut out the code of DMASRV.
   Option from Ronny (2026-10-21): watch what `@RT DMASRV` does. The `RT` command loads the segment, so it shows
   the segment number and LOGAD SINTRAN gives it and where the code starts after the header. Experiment: boot the
   original image in the emulator with the debugger, break before `@RT DMASRV` (or type it by hand after boot), and
   read the segment table entry and the RT description of DMASRV before and after. INFERRED, not checked: the
   "NO SUCH FILE NAME" in `START-UP.OUT` after `@CONTINUE` may come from this step; if so the load fails on this
   floppy, and the failing call and file name show what is missing.
3. Disassemble DMASRV and the routines `SRVSL`, `SRVFR`, `SRVTO` (ND-100 code; see
   `../../../Developer/Reverse-Engineering/Disassembling-a-PROG.md`). Mark the XMSG monitor calls and their
   parameters. The XMSG notes are in `../../../SINTRAN/XMSG/`.
4. Write down the XMSG interface of DMASRV: names, ports, message numbers, record layout, error codes.
5. Check whether the BACKUP-SYSTEM on the floppy (`files/` segments, BACKUP-SYSTEM G00 85.06.26) calls DMASRV or
   uses the same XMSG names. The manual for the backup system is
   `../../../Reference-Manuals/ND-60.250.1_EN_BACKUP_User_Guide.md`; it describes version H and only COSMOS for
   remote copy.
6. Prove the findings by running: boot the image in the ND-100 emulator, let `START-UP:MODE` run, and watch the
   XMSG ports and the RT program state of DMASRV. A second machine or a test program for the other end is needed
   only if step 3 and 4 show a client.
7. Write the result as `DMASRV.md` in this folder, with the interface, the evidence and what was NOT checked.
   Update `../CATALOGUE.md` and `../../../SINTRAN/CARVING-HANDOFF.md` as that file's rule requires.

## Tools and notes already in this repository

- `ndfs` lists and extracts SINTRAN file system images (`ndfs -t`, `ndfs -x -v`).
- `../../sintran-segment-carver/` (segment extraction, carver scripts, Ghidra handoff prompt).
- `../FIRST-BOOT.md`, `../INSTALL-PROCEDURE.md` and `../MACM-DIALOGUE.md` for the boot and generation context of
  the other diskettes.
- BACKUP User Guide, chapter 9: `#MACL`, then `#1560&` loads the floppy monitor, an asterisk (`*`) appears, and a
  program is started with `LOAD <name>`. The guide prints the `&` as a `6`.

## Related finding (for the emulator, not for this reverse project)

With X on level 15 equal to 0 the floppy monitor stops at `*`. A nonzero X on level 15 makes it auto-load a
single BPUN file. No microcode path writes level 15 X during `1560&` (ND-120 simulation, 2026-10-21); where the
value comes from on a real board is open.
