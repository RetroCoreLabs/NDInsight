# MON 66B InBufferSpace (ISIZE): what the worker answers (L07)

66B always returns normally with the answer in A. Only a device whose data field asks for it gets a real count, from the remote-terminal
routine PISIZ; otherwise the answer is the constant 240B. [V] read in the bytes, [I] inferred, [OPEN] not read.

`MCTAB[66B] = 044203` = ISIZE (SYMBOL-1-LIST), read in 044-S3IDPIT. The worker is in `025-S3IRPIT` (RPIT, load
032000) [V]. OSIZE (67B) at 044231 is its mirror for output.

## Steps [V]

1. VDCSE 000374 (044203) fetches the device parameter. GZTRE 044276 (044204) finds the input data field.
2. If that fails (044205), or no field is found (X = 0, 044207): A = M[044274] = **000240**, then RET.
   - Whether this value means "no device" or is a default count is [OPEN]. It is the plain constant 240B.
3. Data field word 3 bit 15 set and bit 5 clear: DFXER 004475 with T = 16B, the error path (044215-044217).
4. Word 3 bit 5 set: XISWT 017622 (resident), then a jump to PISIZ 121035 (044224-044225).
   - XISWT switches the page mapping to the device's own driver area (it reads data field word 12, [I]).
   - So PISIZ's bytes are **not** the RPIT bytes at 121035 (those carry other labels).
5. Otherwise: A = 000240 again (044227, then 044254).
6. The answer goes to the caller's A (,B12), with a normal return through RET 010341.

Nothing in ISIZE itself counts bytes.

## PISIZ and BISIZ: the count for a remote terminal

- [V] `PISIZ` and `BISIZ` are SYMBOL-2-LIST names (121035, 121033). The carved resident image holds only zero words at 121024-121041, so the L07 bytes of this routine are not in the carved images.
- [V source] The NPL source is `SINTRAN/NPL-SOURCE/NPL/RP-P2-TAD.NPL`, section "B I S I Z  P I S I Z" (its listing addresses are 120675-121043, not the L07 ones, so it is a different build). It is the **TAD** routine: a terminal reached over the network (XMSG/COSMOS remote terminal), not the local terminal driver. Header comment: "ROUTINE CALLED FROM IBRSIZ/ISIZE ... TO FIND NUMBER OF CHARACTERS LEFT TO READ IN A TAD. IF TAD INPUT-BUFFER IS EMPTY, A REQUEST FOR ISIZE IS SENT TO PARTNER."
- [V source] What it does: if an input buffer is present and the current message is a data message, it returns the remaining byte count (REMBYT); otherwise it fetches the next message (GETMES), skips empty data messages, and returns the byte count of the first non-empty one. With no data, it sends an ISIZE request to the partner over the output datafield. Skip return: A = the count. Error: A = the error code.
- [V source] `BOSIZ` (OSIZE for a TAD): A = REMSIZ of the output datafield if a buffer is present.
- [I] So in ISIZE the `XISWT` + `PISIZ` branch is taken only for a TAD datafield (word 3 bit 5). A local terminal takes the other branches (word 3 bit 15 set: `DFXER` with T=16B; otherwise 240B). This has not been measured.
