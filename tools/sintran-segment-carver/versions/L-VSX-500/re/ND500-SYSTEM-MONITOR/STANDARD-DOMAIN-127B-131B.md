# MON 60B functions 127B (define standard domain) and 131B (delete standard domain): the ND-100 side

Read 2026-12-25 in the NPL source `SINTRAN/NPL-SOURCE/NPL/5P-P2-MON60.NPL` (the MON 60 / N500M part). [V] = read
in that source, [I] inferred, [OPEN] not known. That this source matches the L07 image word for word was NOT
checked against the carved bytes.

## What the ND-100 side does [V]

| Function | Pre-phase (before the ND-500 monitor) | Post-phase |
|---|---|---|
| 127B DEFINE STANDARD DOMAIN (IDFSYDOM 033512; 161B INDFSYDOM, the new domain format, is the same code) | `A:=5P1; T:=4000; CALL FRUSMOVE`: copies **4000B bytes** (2048 bytes) from the caller's parameter 1 into the MON 60 buffer, then 5NOPAR | RET5 (table 034654, entry 127) |
| 131B DELETE STANDARD DOMAIN (IDLSYDOM 031643, shared with 130B start, 007, 046, 047, 067, 071) | `A:=5P1; T:=200; CALL FRUSMOVE`: copies **200B bytes** (128 bytes) of the name from parameter 1, then 5NOPAR | RET5 (table 034664, entry 131) |

- FRUSMOVE takes a **byte** count in T and copies (T+1)/2 words (027617) [V].
- The ND-100 side **does not look at the name at all**. There is no scan for `'` and no length check. It copies a
  fixed block and passes it on [V].
- 5NOPAR (034337) works out the process number and hands the function to the ND-500 system monitor [V, from the
  label's first line; the rest not read].

## So, for MON lane low's two questions

- **127B, the name field:** the 14-character rule, and what ends a name with no `'`, are **not on the ND-100 side**.
  They are in the ND-500 system monitor, which reads the 2048-byte block [I from the above]. Where the name lies
  in the block and how long the field is can't be read here [OPEN]. The block layout is in the kernel-browser
  STDNA records (segment 20B): names up to 20 bytes, records 23B words apart (see the instruction lane's helper).
  That this is the same layout as the 127B input block is NOT VALIDATED.
- **131B, found or not found:** the answer is made by the ND-500 monitor too. The ND-100 rules that apply [V]:
  - an error found on the ND-100 side goes through ERET (031357): A := the error code (saved in ZAREG), **P+1**;
  - a function the ND-100 side finishes itself goes through 5OKRET (035744): A := 0 and a **skip** (`MIN ZPREG`).
  - After the ND-500 monitor, RET5 (035704) does not set A or the skip itself [V], so the answer is whatever the
    ND-500 side put in the saved registers [I]. Which error number "No such Standard Domain" is: [OPEN].
- [I] The text "ND-500(0) error: No such Standard Domain" is printed by the program that made the call, from the
  error code it got back. The ND-100 MON 60 code has no such text.

## What would settle it

A lane-2 debugger read is still needed for the exact A and the return point of 131B (found and not found), and for
the 127B block. Or the carve of the ND-500 system monitor's own 127B/131B code, which is ND-500 code and not in
this ND-100 listing.
