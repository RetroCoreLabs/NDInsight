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

## Lane 2, boot 29: SERVER-ADM's list (MON lane low's dump; read by lane 7 from WSL `~/mlow-keep/b29-dump122.bin`, D space, and `b29-emulator.err` lines 13017-13020)

- [V] At the first 122B (P=000424) the list at 327B holds **{000001, 000000, 000000}**: device 1, the input part, and do not wait. The next words, 332B-333B, are 000000 and 000014. The second call (P=000431) uses the same list with word 1 set to 1, the output part, per the code at 0424 above (not dumped there).
- [V] Both calls again return P+1 with A = 177777.
- So the -1 is not the "100B-177B" case and not "no such device": device 1 is the program's own terminal (logical device 1), and it ran from the console in this boot. Of the cases in the carve above, two are left:
  - (a) the privilege test at 037111-037124, where data field word 3 AND 3 is compared with the caller's frame word 17 AND 3;
  - (b) BRESE 010563 giving a result below 0 with the wait flag 0, which makes A = that result.
- [I] (b) fits best. The terminal is already reserved, by the terminal's own background program, so a reserve with no wait gives -1. NOT VALIDATED: BRESE's body and the data field words were not read.
- For sintranx: 122B on device 1 with wait 0, for the input and for the output part, returns P+1 with A = -1 on real SINTRAN.

## The two refusal cases, read in full (lane 7, 2026-12-25)

### The privilege test, 037106-037124 (025-S3IRPIT) [V bytes]

```
037106 SWAP SB DA ; STA 037055      B := the data field, and the caller's frame pointer goes into 037055
037110 SAT 3 ; LDA ,B 3 ; AND T     A := data field word 3 AND 3
037113 if A = 3 then A := 2         (3 is treated as 2)
037116 D := X ; X := (037055)       X := the caller's frame
037120 T := A ; A := frame word 17 AND (037233) = AND 3
037123 SKP IF DA GRE ST             caller's value >= required -> go on to 037125
037124 JMP 037221                   otherwise: 037221 restores B, then 037223 A := -1, stored in ,B 12 (the caller's A)
```

- [V] So the call is refused with A = -1 when (caller's frame word 17 AND 3) < min(data field word 3 AND 3, 2). [I] Both 2-bit values are rings, which is why a device can never ask for more than ring 2.

### BRESE, 010563 (resident) [V bytes; the pointer at 037234 holds 010563]

```
010563 LDA ,B 0 ; JAF 010574        data field word 0 not 0 -> taken
010565 free:  link the field into the caller's list (X+20), ,B 1 := X (owner), A := 0, EXIT
010574 taken: T := ,B 1 (owner); X = T -> A := 0 ; else A := -1 ; EXIT
```

- [V] BRESE gives -1 **only when the device is reserved by another program**. If the caller already holds it, the answer is 0.
- [V] 037126-037134: with A >= 0, or with the wait flag (,X 22) equal to 0, BRESE's answer goes to the caller's A. With A < 0 and a wait flag set, the program is queued (037137 onward).

### Which one refused SERVER-ADM

- [V] Both refusals give the same thing to the caller: P+1 and A = -1, with no other register changed. The boot 26 and 29 traces cannot tell them apart.
- [OPEN] Deciding needs the console data field's words 0, 1 and 3 and the caller's frame word 17 at the call. They are system memory, so they are not in the program dump `b29-dump122.bin`.
  - BRESE refusing would need the console reserved by another program, not by SERVER-ADM itself.
  - The privilege test refusing would need the console's word 3 to ask for a higher ring than SERVER-ADM runs on.
- **Rule for sintranx: either way the result is the same.** On real SINTRAN, 122B on the own terminal (device 1) with no wait returns P+1 with A = -1 in this set-up. In general:
  - A = -1 when (caller ring) < min(device ring, 2), or when another program holds the device and the wait flag is 0;
  - A = 0 when the device is free (it is then reserved for the caller) or the caller already holds it;
  - with a wait flag set, the caller is queued instead of refused.

## Lane 2, boot 47 (debugger, MON lane low): the ring test was not reached

- [V, MON lane low] BRESE 010563 stopped three times, with X = 014671 and B = 042373. On the stop that was stepped, ,B 0 was 0 and the free path ran (A = 0), which agrees with the reading above. **037123 never stopped**, and both of SERVER-ADM's 122B calls still returned A = -1.
- [V symbols] X = 014671 is outside the RT description table (RTSTA 004020 to RTEND 004323, 26B words each). [I] Those BRESE stops came from another caller. From 122B, BRESE is called at 037126, so L = 037127.
- [I] So SERVER-ADM's -1 most likely comes from the device lookup, through 037074 to 037223, with LOGPH giving no data field for device 1 (A = 0 and D = 0).
  - LOGPH 010376 has its own branch for device 1 (010413-010426). It reads the field through the caller's RT description in X, which is M[004007], loaded at 037104.
  - NOT VALIDATED. The next check: breakpoints at RPIT 037067 (A and D just after LOGPH) and 037223 (the -1 store).

## Lane 2, boot 49: the -1 is the device lookup. What LOGPH reads (lane 7, 2026-12-25)

[V, MON lane low] With the right page-table condition (RPIT, PCR & 074000 = 040000):
- 037103 stopped: PCR 041606, B = 327B, T = 200B.
- At 037067, just after LOGPH: **A = 0 and D = 0**.
- Next, 037223 stored the -1. 037123 (the ring test) and BRESE were not reached.

**Correction to the boot 47 section:** the branch at 010413-010426 is not a special case for device 1. It is the branch for **group 1**, the numbers 100B-177B. LOGPH does not use the caller's RT description for device 1.

LOGPH 010376 [V bytes; layout confirmed by SINTRAN's own copy of the lookup, XLOGPH in NPL-SOURCE-2/NPL/12-EX-MRES-SINA.NPL (`A+A+CNVRT(X)+1=:D`, then the double word at D)]:

```
010376-010401  group := device >> 6 ; index := device AND 77B (kept as 2*index in D)
010402-010404  group > 37B -> A = D = 0 (no device)
010405-010410  group 32B is treated as group 1
010413-010415  group 1 (100B-177B) -> its own branch at 010416
010427-010430  X := CNVRT(group), the table at CNVRT 004327 ; X = 0 -> A = D = 0
010431-010436  X := X + 2*index ; T := LOGDB (006620, the bank) ; A := word X+1 ; D := word X+2
               A = the input data field, D = the output data field
```

- For **device 1**: group 0, index 1. The pair is read at **CNVRT(0) + 3 and CNVRT(0) + 4** in bank LOGDB. That is the system's logical-device table, the same for every program. No word of the program or of its terminal is read.
- [V boot 49] On lane 2's base8 system, that pair is 0 and 0. Logical device 1 has no data field in the table, so RESRV gives **P+1 and A = -1 for device 1, for any caller**.
- [I] So the -1 does not depend on whether a program has a terminal. Device 1 is not in the logical-device table of this generated system. Each program's terminal is reached in other ways, not through 122B's lookup.
- **Rule for ndmonlib:** 122B looks up the device number in the system's logical-device table. A number with no data field there (on base8, device 1) gives P+1 with A = -1. Do not map device 1 to the caller's terminal for 122B.
- [OPEN] Which other numbers of group 0 have fields on base8. A dump of CNVRT(0) onward in bank LOGDB would give the whole table.

## Correction: the device was 0, not 1 (2026-12-25)

- MON lane low: "device 1" in the boot 49 notes came from D = 1. D is the part (input/output), not the device. ndmonlib's lane-2 probes MRSV, MRSW and MRSX measured device 0 giving -1, and devices 1 and 44B reserving with A = 0.
- [V dump] `b29-dump122.bin` D space: the list at 327B is {000001, 000000, 000000}, and **D[1] = 000000**, D[0] = 113004. [I] The parameter list holds the **addresses** of the values. The parameter fetch ER231/GET3 000366 has not been read; the probes' results fit this reading. So SERVER-ADM's device number is the word at address 1, which is **0**.
- So the sections above that say "device 1" are wrong about the number. Read them as device 0. What holds: the -1 comes from LOGPH finding no data field, and for group 0 the table words are CNVRT(0) + 2*n + 1 and + 2. On base8, device 0 has no entry, while devices 1 and 44B do (MON lane low's probes).
- **Rule for ndmonlib:** a device number with no data field in the system's logical-device table gives P+1 with A = -1. On base8 that includes device 0. The caller's terminal plays no part.
