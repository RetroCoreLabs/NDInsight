# 66B (ISIZE) worker in L07: what it answers

Carve 2026-12-25. [V] read in the bytes, [I] inferred, [OPEN] not read.

`MCTAB[66B] = 044203` = ISIZE (SYMBOL-1-LIST), read in 044-S3IDPIT. The worker is in `025-S3IRPIT` (RPIT, load
032000) [V]. OSIZE (67B) at 044231 is its mirror for output.

## Steps [V]

1. VDCSE 000374 (044203) fetches the device parameter. GZTRE 044276 (044204) finds the input data field.
2. If that fails (044205), or no field is found (X = 0, 044207): A = M[044274] = **000240**, then RET.
   - Whether this value means "no device" or is a default count is [OPEN]. It is the plain constant 240B.
3. Data field word 3 bit 15 set and bit 5 clear: DFXER 004475 with T = 16B, the error path (044215-044217).
4. Word 3 bit 5 set: XISWT 017622 (resident), then a jump to PISIZ 121035 (044224-044225).
   - XISWT switches the page mapping to the device's own driver area (it reads data field word 12, [I]).
   - So PISIZ's bytes are **not** the RPIT bytes at 121035 (those carry other labels). PISIZ is [OPEN].
5. Otherwise: A = 000240 again (044227, then 044254).
6. The answer goes to the caller's A (,B12), with a normal return through RET 010341.

## Prediction for boot 21's M66T rows

- **On terminal input the count comes from PISIZ, in the terminal driver's own page area, which this carve did not
  reach [OPEN].** So there is no byte-level prediction for "0 with no key waiting, n with n keys waiting".
- What is known [V]:
  - The call always returns normally with the answer in A.
  - Nothing in ISIZE itself counts bytes.
  - A device without the bit-5 routine gets the fixed 240B.
- That a terminal data field has bit 5 set is [I]. It must have, or 66B could not count typed keys at all.
