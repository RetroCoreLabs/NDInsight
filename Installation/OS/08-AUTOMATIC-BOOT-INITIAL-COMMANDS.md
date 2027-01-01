# 08 — Automatic Boot: Mode Files & INITIAL-COMMANDS

How SINTRAN starts its programs by itself. This is the short form; the full description with examples is in
[SINTRAN-BOOT-AND-MODE-FILES-GUIDE.md](SINTRAN-BOOT-AND-MODE-FILES-GUIDE.md).

Source: [System Supervisor](../../Operations/SINTRAN/ND-30.003.007%20EN%20SINTRAN%20III%20System%20Supervisor.md)
sections 3.2.2 and 3.3 and Appendix H. Real files that do the same are described in
[research/HDD-IMAGE-FINDINGS.md](research/HDD-IMAGE-FINDINGS.md) §2–§4.

## The chain

| Start | What runs | By whom |
|---|---|---|
| Cold start | the mode file `HENT-MODE:MODE`. It defines the initial commands and loads what lives in the segment file | the operator, by hand |
| Warm start | the **initial commands**. The last of them appends the batch job `LOAD-MODE`, which starts XMSG, COSMOS, spooling and so on | SINTRAN itself |

## The initial commands

They are kept in a buffer in the SINTRAN image area, at most **256 characters** for all of them together.

| Command | What it does |
|---|---|
| `@INITIAL-COMMAND <command and parameters>` | clears the buffer and sets the first command |
| `@NEXT-INITIAL-COMMAND <command and parameters>` | adds the next command |
| `@LIST-INITIAL-COMMANDS <output file>` | lists the commands |

- The command inside is written **without** `@`, on one line.
- One command cannot be changed alone: write the whole list again.

The example of the manual (Appendix H.3):

```
@INITIAL-COMMAND ENTER-DIRECTORY PACK-ONE DISC-70MB-1 0
@NEXT-INITIAL-COMMAND CONNECT-FILE SYSTEM-OUTPUT-1 105 W
@NEXT-INITIAL-COMMAND CLOSE-FILE 105
@NEXT-INITIAL-COMMAND SET-ERROR-DEVICE 1
@NEXT-INITIAL-COMMAND BATCH 1
@NEXT-INITIAL-COMMAND APPEND-BATCH 1 LOAD-MODE:BATC SYSTEM-OUTPUT-1
```

The manual names the file `LOAD-MODE:BATC`; the disk images read have `LOAD-MODE:MODE` in the same place.

## Another form of HENT-MODE

`Admin/HENT-MODE.txt` of the SINTRAN M archive begins with `@CC HENT-MODE:MODE` and holds RT-LOADER,
INIT-BACKGROUND, CHANGE-DATAFIELD, BATCH, MAIL and SET-AVAILABLE commands; see
[06-STARTUP-AND-TERMINAL-CONFIG.md](06-STARTUP-AND-TERMINAL-CONFIG.md).
