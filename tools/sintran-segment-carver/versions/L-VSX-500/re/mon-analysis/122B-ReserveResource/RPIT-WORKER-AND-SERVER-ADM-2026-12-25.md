# MON 122B ReserveResource and 123B ReleaseResource: what the workers do (SINTRAN L07)

Both calls take a device number, find its data field, and answer in A. All answers are normal returns. SERVER-ADM is used as an
example of a program that reserves a device that does not exist.

[V] read in the bytes, or measured on SINTRAN III L on the nd100x emulator ("measured"). [I] inferred, [OPEN] not read.

## Where the workers are [V]

`MCTAB[122B] = 037103` (RESRV) and `MCTAB[123B] = 037156` (RELES), read in 044-S3IDPIT. Most monitor calls run in
RPIT, page table 10 (`../../../../LEVELS-AND-PAGE-TABLES.md`). The bytes at these addresses in segment
`025-S3IRPIT` (load 032000) are the workers. They match the SYMBOL-1-LIST names RESRV, PRSRV 037076, PRLS 037147,
RELES and WHERE 037213. The command segment 003-S3CP holds other code at the same addresses.

## Parameters [V]

| Call | Parameter fetch | Parameters, from the list A points at |
|---|---|---|
| RESRV (122B) | ER231 (resident 000366: T=3) | ,B20 device number, ,B21 input/output flag, ,B22 wait flag |
| RELES (123B) | ER233 (000370: T=2) | ,B20 device number, ,B21 input/output flag |

The list holds the **addresses** of the values [I: the fetch routine was not read; the measurements fit this].

## Shared device lookup, 037056 [V]

1. If (device AND 177700) == 100B, so the device is 100B-177B (the file-number range), it goes to 037223: A = -1
   and a normal return.
2. Otherwise LOGPH 010376 turns the logical number into the input and output data fields (A and D).
3. Flag 0 takes the input field. Any other flag takes the output field. If the input field is 0, the output field is
   used as well.
4. Field 0, which means no such device: A = -1 and a normal return (037074, then 037223).

### LOGPH 010376 [V bytes]

SINTRAN's own copy of the lookup, XLOGPH in NPL-SOURCE-2/NPL/12-EX-MRES-SINA.NPL, has the same layout
(`A+A+CNVRT(X)+1=:D`, then the double word at D):

```
010376-010401  group := device >> 6 ; index := device AND 77B (kept as 2*index in D)
010402-010404  group > 37B -> A = D = 0 (no device)
010405-010410  group 32B is treated as group 1
010413-010415  group 1 (100B-177B) -> its own branch at 010416
010427-010430  X := CNVRT(group), the table at CNVRT 004327 ; X = 0 -> A = D = 0
010431-010436  X := X + 2*index ; T := LOGDB (006620, the bank) ; A := word X+1 ; D := word X+2
               A = the input data field, D = the output data field
```

This is the system's logical-device table, the same for every program. For group 0 the table words are CNVRT(0) + 2*n + 1 and + 2.
No word of the program or of its terminal is read.

## RELES (123B), 037156 [V; field names I]

1. B is set to the data field (SWAP), and X to the caller's RT program (from 004007, I).
2. Data field word 0 is 0, meaning not reserved: it goes on to release (037170).
3. Word 0 is not 0 and word 1 is not the caller (someone else holds it): A = -1 (037166 to 037221).
4. The escape semaphore case, 037170-037202 (FSEMA 022157), is not decoded [OPEN].
5. Data field word 3 bit 14 is set: A = -1 (037204).
6. Otherwise BRELE 010610 releases it, the caller's A = 0, and RET.

So for 123B:
- held by nobody, or by the caller: A = 0;
- held by another program: A = -1;
- unknown device, or a number 100B-177B: A = -1.

No error text is printed in RELES [V].

## RESRV (122B), 037103 [V; meaning of the checks I]

1. It looks up the device as above.
2. The ring test, 037106-037124 (025-S3IRPIT):

```
037106 SWAP SB DA ; STA 037055      B := the data field, and the caller's frame pointer goes into 037055
037110 SAT 3 ; LDA ,B 3 ; AND T     A := data field word 3 AND 3
037113 if A = 3 then A := 2         (3 is treated as 2)
037116 D := X ; X := (037055)       X := the caller's frame
037120 T := A ; A := frame word 17 AND (037233) = AND 3
037123 SKP IF DA GRE ST             caller's value >= required -> go on to 037125
037124 JMP 037221                   otherwise: 037221 restores B, then 037223 A := -1, stored in ,B 12 (the caller's A)
```

   The call is refused with A = -1 when (caller's frame word 17 AND 3) < min(data field word 3 AND 3, 2). Both 2-bit values are
   rings [I], which is why a device can never ask for more than ring 2.
3. BRESE 010563 (resident; the pointer at 037234) reserves, called at 037126:

```
010563 LDA ,B 0 ; JAF 010574        data field word 0 not 0 -> taken
010565 free:  link the field into the caller's list (X+20), ,B 1 := X (owner), A := 0, EXIT
010574 taken: T := ,B 1 (owner); X = T -> A := 0 ; else A := -1 ; EXIT
```

4. 037126-037134: with a result of 0 or more, or with the wait flag 0, that result goes to the caller's A, and RET.
   With a result below 0 and a wait flag set, the program is queued (037137 onward: FREXQ, TOWQU, ANTIJ) and restarted later
   (RETST): it **waits** [I].

So for 122B:
- A = 0 when the device is free (it is then reserved for the caller) or the caller already holds it;
- A = -1 when the device has no data field, when (caller ring) < min(device ring, 2), or when another program holds the device and
  the wait flag is 0;
- with the wait flag set and the device held by another program, the caller is queued instead of refused.

Measured: device 0 gives A = -1; devices 1 and 44B reserve with A = 0. Which numbers have a data field depends on how the system was
generated. The caller's terminal plays no part.

## Example: SERVER-ADM [V]

SERVER-ADM:PROG (user SYSTEM) makes two calls, at P=000423 and 000430:

```
0413 LDA I 75        A = the device number from a program variable
0415 STA I ,X 74     list[0] = device          (X = 0)
0417 STZ I ,X 72     list[1] = 0  (input part)
0421 STZ I ,X 70     list[2] = 0  (do not wait)
0422 LDA 67          A = address of the list
0423 MON 122
0424 SAA 1 ... list[1] = 1 (output part)
0430 MON 122
```

- **The answer A is not tested.** It is overwritten straight after both calls. 0412 JAZ skips both calls when
  the variable (via M[0510]) is 0.
- Measured: both calls return at P+1 with A = 177777 (-1), and the program goes on. The list at 327B holds {000001, 000000, 000000},
  and the word at address 1 is 0, so the device number is **0**.
- Measured with a debugger: at 037067, just after LOGPH, A = 0 and D = 0; then 037223 stored the -1. The ring test and BRESE were not
  reached. So the -1 comes from the lookup: this system has no data field for device 0.
