# 2B OutByte to a terminal: what happens to a 0 byte and to 200B

Why: sintranx drops every 0 byte a program writes with MON 2B. This comes from
`io_write_char` in its `run/run.c` (commit 430e82b), based on one lane-2 trace: terminal 1,
A=0 only. Here SINTRAN's own output path is read, to see where a 0 byte or 200B could be
skipped.

[V] = read in the source or the bytes. [I] = read from the code, not measured. [OPEN] = not known.

Source: SINTRAN/NPL-SOURCE/NPL. It is version L, closest to L07: 98.2% of its label distances
match the L07 symbol lists (SINTRAN/NPL-SOURCE/README.md). It is not the L07 image itself.

## The path, step by step

| Step | Where | What it does with the byte | Mark |
|---|---|---|---|
| 1 | MP-P2-2.NPL 071457 `M2: "OUTBT"; GO IOB14` | 2B is run on level 4 (the in/out-byte level) | [V] source |
| 2 | OUTBT 032355 (RPIT segment, not in the source) | finds the datafield, then the level-4 code below | the words were disassembled (016-S3SRPIT) but not followed one by one [OPEN] |
| 3 | RP-P2-MONCALLS.NPL 112444 BIOTR | `CALL IOTRANS` of the datafield; no test on the byte | [V] source |
| 4 | XC-P2-1.NPL 026254 TRTPUT (the terminal output IOTRANS, set in PH-P2-OPPSTART.NPL 056531) | exits if the ring buffer is full or locked; clears bit 7 (`A BZERO 7`) unless TINFO has 5UMOD (8-bit) and the terminal is not in command state 5BCOM; then CXRBPUT | [V] source |
| 5 | RBPUT 005330 (resident) | if there is room, stores the byte in the ring buffer with SBYT and moves the pointer. No test on the value | [V] in the L07 decompile (kernel-browser/npl/L07/resident-SINTRAN-DATA_commoncode.json) |
| 6 | MP-P2-TERM-DRIV.NPL 055646-056366, the level-10 output driver (W0100, SB100, W1100, W2100, W3100, and the ND-500 buffer W0500) | every byte is taken from the ring and written to the card with IOX/IOXT, ANDed with 10MASK. 10MASK is 77577B (bit 7 of each byte off) or -1 when TINFO has 5UMOD. Form feed (14B) and LF (12B) are counted for page stop; CR (15B) starts a delay. No byte is skipped | [V] source |

That CXRBPUT (step 4) is the same routine as RBPUT is [I]: TTPUT goes to RBPUT and TRTPUT goes
to CXRBPUT, and no CXRBPUT body was found.

## What the code says

- A 0 byte is not skipped anywhere in steps 3 to 6: it goes into the ring buffer and out to
  the terminal card [V for the source; I for L07].
- 200B: bit 7 is cleared twice (in TRTPUT and by 10MASK) unless the terminal is in 8-bit mode
  (5UMOD) and not in command state. So 200B normally goes out as 0. In 8-bit mode outside
  command state it goes out as 200B [V source].
- Nothing in this path depends on whether it is terminal 1 (the console) or another terminal,
  except through the datafield settings: TINFO's 5UMOD, 5CRDLY and 5ERRMSG, SCREEN, and the
  5SPLITDF bit [V source].
- 5SPLITDF terminals (`IN MICRO.COMMON (TERM & TAD)`, MONCALLS 113010) go another way, through
  TDRADDR and WDATA. That path was not read [OPEN].
- Step 2, the level-4 entry at 032355 in the L07 bytes, was not followed word by word [OPEN]. A
  skip of 0 could only be there or in the 5SPLITDF path.

## This does not agree with the lane-2 trace

sintranx's rule comes from a trace taken with `ND100X_INPUT_TRACE`. The code above sends a 0
byte to the card. Possible reasons, none checked:
- terminal 1 on lane 2 is a 5SPLITDF or other special datafield;
- the level-4 entry (step 2) drops it;
- the trace does not show bytes written to the console card at all. Its name says input. What it
  records was not read.
All three are [OPEN].

## Prediction for MON lane low's BACKGAMMON row

From the code above, all [I]:
- On a plain terminal other than 1, not in 8-bit mode: the 0 byte after `DLE 05` reaches the
  terminal card as 0.
- The same on terminal 1, unless terminal 1's datafield takes the 5SPLITDF path or the trace
  cannot see console output.
- A 200B byte reaches the card as 0, unless the terminal is in 8-bit mode outside command state.
- If the row shows the 0 on the other terminal but not on terminal 1, the difference is in
  terminal 1's datafield or in the trace, not in a rule about 0 bytes.

## For sintranx (not changed here)

By the code, dropping every 0 byte on every terminal is not what SINTRAN does. The current rule
should stay until the BACKGAMMON row is measured, because the lane-2 trace is the only
measurement. Clearing bit 7 when the terminal is not in 8-bit mode is SINTRAN behaviour [V source].
