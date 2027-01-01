# Why ESCAPE can do nothing while a program repeats MON 323B

MON 323B turns escape off while it works, and turns it on again when it finishes. When the call has to wait, it never reaches the
part that turns it on again, so ESCAPE stays off although the program never asked for that. Two programs where ESCAPE did nothing,
seen on SINTRAN III L on the nd100x emulator: TF-UTIL-N09 and ID-UTIL-B04N. They loop on MON 34B, 33B, 27B and 323B and never call
71B or 72B, the calls that turn escape off and on.

[V] = read in the source or the decompile. [I] = read from the code, not measured. [OPEN] = not known.

## Where ESCAPE is checked

1. **The level-12 input driver:** for every character it reads, it calls ESCAPE unless the
   terminal is in a special mode (`IF T:=DFLAG NBIT 5SPEC AND T NBIT 5CTRLO THEN CALL ESCAPE; GO
   NXCHR`, MP-P2-TERM-DRIV.NPL 054751). The same call is at 057646, 061616 and 065020 for the
   other input drivers [V source].
2. **The resident routine ESCAP=007050** (L07 decompile, kernel-browser/npl/L07/
   resident-SINTRAN-DATA_commoncode.json):
   ```
   007064  IF DM12 BIT 15 THEN EXITA
   ```
   DM12 is the word at datafield offset -12, which is DFLAG (DFLAG=177766). Bit 15 (octal) is
   5IESC (5IESC=000015), so the line reads `IF DFLAG BIT 5IESC THEN EXITA` [V, from the decompile
   and the L07 symbols].
   - With 5IESC set, ESCAP returns at once.
   - Without it, it goes on to the break handling, which sets bits in word D42 and goes to
     XCLNU.
   That the EXITA return leaves the character as a plain character and starts no break is
   [I].

So ESCAPE is ignored whenever the terminal's input datafield has 5IESC set in DFLAG.

## Who sets 5IESC when the program never calls 71B

In the version-L source only these places set or clear it [V source, searched]:
- SPLRE, the 323B worker (RP-P2-SEGADM.NPL 071072): `X.TTIFIELD.DFLAG=:SVDFLAG BONE 5IESC
  =:X.DFLAG`, commented "DISABLE ESCAPE AND REMEMBER ESCAPE STATE".
- ESPLRE (071043): puts the saved state back when 323B finishes.
- The TAD code (MP-P2-TAD.NPL, RP-P2-TAD.NPL): the remote terminal side.
- RP-P2-1.NPL 072177 clears it in STESCAPE.

README.md in this folder shows what happens when the call waits:
- 323B leaves through M61RE with P moved back onto the MON 323, so the call runs again later.
- The restore at 071043 is never reached.
- The new call saves "escape already off" and later puts back "off".
- Counted in one run of the program PG-BATCH-2-K66: 295 sets and 45 clears.

## What follows for a program that repeats 323B [I]

- Each time the call waits and runs again (the M61RE way), 5IESC is left set.
- From the first such wait on, ESCAP returns at once for every ESCAPE typed, and no break
  happens.
- 34B, 33B and 27B play no part: the source has no other place that sets 5IESC.
- A 323B that finishes normally gives escape back. This fits the program WP-SPOL-N09, which was stopped by ESCAPE with
  `USER BREAK AT 304B`, just after its MON 323 at 303B.

An emulator of the monitor call should therefore ignore ESCAPE while a 323B is waiting to run again, and give the saved state back
only when the 323B finishes.

Not known [OPEN]:
- That the 323B of TF-UTIL-N09 and ID-UTIL-B04N in fact takes the wait way was not seen directly. The sign would be
  5IESC (bit 13 decimal) set in DFLAG of the terminal's input datafield while the program loops.
- What 27B, the other waiting call, does to the program's state; it was not read.
