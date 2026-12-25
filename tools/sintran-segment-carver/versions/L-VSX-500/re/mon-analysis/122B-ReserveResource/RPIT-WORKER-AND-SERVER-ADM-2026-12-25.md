# 122B ReserveResource and 123B ReleaseResource: the real workers (L07), and SERVER-ADM's call

Carve 2026-12-25. [V] read in the bytes, [I] inferred, [OPEN] not read.

## The workers are in RPIT, not in the command segment [V]

`MCTAB[122B] = 037103` (RESRV) and `MCTAB[123B] = 037156` (RELES), read in 044-S3IDPIT. Most monitor calls run in
RPIT, page table 10 (`../../../../LEVELS-AND-PAGE-TABLES.md`). The bytes at these addresses in segment
`025-S3IRPIT` (load 032000) are the workers. They match the SYMBOL-1-LIST names RESRV, PRSRV 037076, PRLS 037147,
RELES and WHERE 037213.

The 123B README in this tree read 037156 in 003-S3CP. That is the command segment, which holds other code at the
same address, so the "short stub through ALTOF" reading in my earlier report is withdrawn.

## Parameters [V]

| Call | Parameter fetch | Parameters, from the list A points at |
|---|---|---|
| RESRV (122B) | ER231 (resident 000366: T=3) | ,B20 device number, ,B21 input/output flag, ,B22 wait flag |
| RELES (123B) | ER233 (000370: T=2) | ,B20 device number, ,B21 input/output flag |

## Shared device lookup, 037056 [V]

1. If (device AND 177700) == 100B, so the device is 100B-177B (the file-number range), it goes to 037223: A = -1
   and a normal return.
2. Otherwise LOGPH 010376 turns the logical number into the input and output data fields (A and D).
3. Flag 0 takes the input field. Any other flag takes the output field. If the input field is 0, the output field is
   used as well.
4. Field 0, which means no such device: A = -1 and a normal return (037074, then 037223).

## RELES (123B), 037156 [V; field names I]

1. B is set to the data field (SWAP), and X to the caller's RT program (from 004007, I).
2. Data field word 0 is 0, meaning not reserved: it goes on to release (037170).
3. Word 0 is not 0 and word 1 is not the caller (someone else holds it): A = -1 (037166 to 037221).
4. The escape semaphore case, 037170-037202 (FSEMA 022157), is not decoded [OPEN].
5. Data field word 3 bit 14 is set: A = -1 (037204).
6. Otherwise BRELE 010610 releases it, the caller's A = 0, and RET.

**All answers are normal returns. A is 0 (released) or -1 (refused or unknown) [V]. No error text is printed in
RELES [V].**

## RESRV (122B), 037103 [V; meaning of the checks I]

1. It looks up the device as above.
2. A check (037111-037124): data field word 3 AND 3 is compared with word 17 of the caller's frame AND 3.
   - That this is a ring or privilege test is [I].
   - If the caller is lower: A = -1.
3. BRESE 010563 reserves (037126).
   - On a result of 0 or more, or with wait flag 0: A = that result, and RET.
   - Otherwise the program is queued (FREXQ, TOWQU, ANTIJ) and restarted later (RETST): it **waits** [I].

## SERVER-ADM's call [V, in SYSTEM's SERVER-ADM.PROG of the test root]

The call sits at P=000423, and a second one follows at 000430:

```
0413 LDA I 75        A = the device number from a program variable (its value not read)
0415 STA I ,X 74     list[0] = device          (X = 0)
0417 STZ I ,X 72     list[1] = 0  (input part)
0421 STZ I ,X 70     list[2] = 0  (do not wait)
0422 LDA 67          A = address of the list
0423 MON 122
0424 SAA 1 ... list[1] = 1 (output part)
0430 MON 122
```

- **The answer A is not tested.** It is overwritten straight after both calls [V].
- 0412 JAZ skips both calls when the variable (via M[0510]) is 0 [V].

## Predictions

- **SERVER-ADM:** both 122B calls return normally, and the program goes on whatever A holds.
- **123B:**
  - device not held by the caller but held by another program: A = -1;
  - device held by nobody: A = 0;
  - unknown device, or a number 100B-177B: A = -1;
  - IOflag 0 picks the input part, any other value the output part;
  - always a normal return.

M123A, already queued, checks these.

## Lane 2, boot 26: SERVER-ADM's two calls (MON lane low; read by lane 7 in `~/mlow-keep/b26-emulator.err` lines 64338-64341)

```
[GMON 122B] P=000424 A=000327 D=000001 T=000200 X=000002   ->  [GRET 122B] P+1 A=177777
[GMON 122B] P=000431 A=000327 D=000001 T=000200 X=000001   ->  [GRET 122B] P+1 A=177777
[GMON 71B]  P=000434 A=177777 D=000001 T=000001 X=000001   ->  [GRET 71B]  P+1 A=177777
```

- [V] Both calls take the normal return with **A = -1**. This confirms the prediction above: a normal return, and the program goes on (the 71B and 3B calls follow).
- [OPEN] Which A = -1 case it is. It could be an unknown device, a number in 100B-177B, the ring test, or BRESE refusing. The device number (list word 0, at 327B) is not in the trace. A lane-2 row that reads 327B-331B at the call would settle it.
- [I] 71B is entered with A = 177777, which is the second 122B's answer. So the code from 0432 to 0433 does not load A. That stretch was not read.
