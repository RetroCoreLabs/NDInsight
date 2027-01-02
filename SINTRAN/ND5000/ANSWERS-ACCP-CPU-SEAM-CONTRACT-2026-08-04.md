# AFLAG, AOB and the trap signals: what the ND-5000 microcode does with the ACCP

Which bits of the status word AFLAG the microcode of the ND-5800 tests, where each test goes, how the ACCP's trap signals ATRAP and FATAL reach the CPU, and what happens
when the microcode reads AOB. Read from the microwords of the control store MICRO-5800-B30. **[V]** = read straight off a microword, **[D]** = derived from
the structure of the microwords, **[OPEN]** = the microcode does not settle it. Addresses are octal control-store addresses.

**To decode the tests:** the B30 has a **one-word condition delay**. The
`COND,MZRO` of a word tests the ALU flags left by the PREVIOUS word, not its own AND. Read without this rule, every test seems to belong to the
wrong bit.

`BMnn` is an OCTAL bit index: `BM05`=bit 5, `BM06`=bit 6, `BM07`=bit 7,
`BM10`=bit 8, `BM11`=bit 9, `BM12`=bit 10, `BM13`=bit 11, `BM14`=bit 12.

---

## 1. The AFLAG bits that the microcode tests [V]

AFLAG is read with `A,SPEC,AFLAG` (into SC13) and then bit-tested with `ALU,AND A,BMnn B,SC13`.

| AFLAG bit | BM (octal) | Meaning | Where tested | Dispatches to |
|---|---|---|---|---|
| 5  | BM05 | async trap | `SCAN_ACCP1` @016560, `ATRAP_CHK1` @016601 | SCAN: TRAP_OCBA @016550; ATRAP: **TRAP_ATRP1** @016614 |
| 6  | BM06 | other trap | `SCAN_ACCP2` @016562, `ATRAP_CHK2` @016604 | SCAN_ACCP3 / ATRAP_CHK3 dispatch |
| 7  | BM07 | data fault (IMM/DMM, MMS) | @012563 (after `TRAP_NDF`-area AFLAG read @012562) | data-fault path |
| 8  | BM10 | instruction fault | @012570 (`TRAP_NDF` @012567) | instruction-fault path |
| 9  | BM11 | AOBF (data from ACCP ready) | `ACCP_READ`/`ACCP_WAITI` spin @016371/016375 | spins until set, then reads AOB |
| 10 | BM12 | AIBF (data to ACCP not yet taken) | `ACCP_WRITE`/`ACCP_WAITO` spin @016402/016406 | spins until clear, then writes AIB |
| 11 | BM13 | power-fail | `SCAN_ACCP` @016555, `ATRAP_CHK` @016575 | TRAP_PWF |
| 12 | BM14 | OCB pending | `SCAN_ACCP` @016556, `ATRAP_CHK` @016576 | TRAP_OCBAK @016552 |

No other bit of AFLAG is tested.

### The two dispatchers, decoded (with the 1-word delay applied)

`SCAN_ACCP` @016554 - the scanner of the idle loop:
```
016554 SCAN_ACCP : A,SPEC,AFLAG -> SC13
016555           : AND BM13(11)                # result -> next word's COND
016556           : AND BM14(12)  C,SEQ MZRO?   # tests bit 11 -> set: 016557 -> TRAP_PWF
016560 SCAN_ACCP1: AND BM05(5)   C,SEQ MZRO?   # tests bit 12 -> set: 016561 -> TRAP_OCBAK
016562 SCAN_ACCP2: AND BM06(6)   C,SEQ MZRO?   # tests bit 5  -> set: 016563 -> TRAP_OCBA
016564 SCAN_ACCP3: XOR           C,SEQ MZRO?   # tests bit 6  -> set: dispatch; else DUMMY_2
```

`ATRAP_CHK` @016572 - the trap-check scanner (same AFLAG-in-SC13, different targets):
```
016575 : AND BM13(11)
016576 : AND BM14(12) C,SEQ MZRO?   # tests bit 11 -> TRAP_PWF (via 016577/016600)
016601 ATRAP_CHK1: AND BM05(5)  C,SEQ MZRO?   # tests bit 12 -> TRAP_OMESS1 (via 016602/016603)
016604 ATRAP_CHK2: AND BM06(6)  C,SEQ MZRO?   # tests bit 5  -> **TRAP_ATRP1** (via 016605/016606)
016607 ATRAP_CHK3: XOR          C,SEQ MZRO?   # tests bit 6  -> dispatch; else DUMMY_2
```

---

## 2. ATRAP and FATAL

### ATRAP is AFLAG bit 5 (BM05). [V]

`ATRAP_CHK1` @016601 tests AFLAG bit 5 and, when set, goes to **`TRAP_ATRP1` @016614**, which reads the async trap word
(`TRAP_ATRP2`/`TRAP_ATRPV` @016622/016623 do a `JMPREL` classify into `TRAP_NOTREC` etc.). That is the entry for an async trap from the ACCP.

Bit 5 is also tested in `SCAN_ACCP`, where it goes to `TRAP_OCBA` instead: the same bit, with another meaning in each place.

### FATAL is not an AFLAG bit [V]; it comes as a code in the trap word [D]

There is no `AND A,BMxx B,SC13` microword whose branch reaches `TRAP_FATAL`. `TRAP_FATAL` @012575
is reached from one place, @013217, which is one arm of the dispatch fan
013215/013217/013224/013235. The other three arms go to `TRAP_ACCP` @013313, which classifies the trap word from the ACCP. So FATAL is decoded from the
**contents of the async trap word**, delivered over AOB, and not from an AFLAG bit.

The ACCP raises ATRAP (AFLAG bit 5) for both an ordinary and a fatal async trap. The CPU enters TRAP_ATRP1, reads the trap word, and
`TRAP_ACCP` decides from that word.

On the ACCP side FATAL is a signal of its own, bit 13 of the mode register (ND-05.020.01 table 8). Where that signal goes in the CPU, and what sets AFLAG bit 6, is not
known.

---

## 3. When AFLAG is read [D]

`SCAN_ACCP` is entered from the IDLE loop and from the places where an instruction has sent something
(`IDLE_1` @024702, `SEND_112` @005212, @012627, @015440, @017462, @024702, @025502,
@025546). It looks, in this order, at **power-fail (bit 11), OCB (bit 12),
async trap (bit 5), other (bit 6)**, and otherwise goes to `DUMMY_2` (return to idle). Once the microprogram
runs, a raised AFLAG bit is seen at the next idle scan.

Nothing reads AFLAG before STARTMIC has started the microprogram. The ACCP can run its selftest before that without being seen by the CPU.

---

## 4. What a read of AOB clears [OPEN]

The normal AOB read is `ACCP_READ` @016371: wait for AOBF (bit 9), then
`016374: A,SPEC,AOB -> SC13 ; T,RETURN`. It returns without testing anything again.

ND-05.020.01 says two things: in table 8 that bits 8-15 of the ACCP's mode register are reset when the ND-5000 reads AOB, and in the text (pages 102 and 108) that AOBF and ATRAP
are. The microcode shows no sign of the wide reading, and nothing against the narrow one (only AOBF and ATRAP). It has no word that reads
AOB and then tests a trap bit again. The hardware schematic would settle it.

---

## 5. Microword addresses (MICRO-5800-B30, octal)

- AFLAG read: `A,SPEC,AFLAG` @016554 (SCAN_ACCP), @012562/@012567 (TRAP_NDF), @016372/@016376/@016403/
  @016407 (ACCP spin), @016400.
- Bit tests: 016555 BM13, 016556 BM14, 016560 BM05, 016562 BM06 (SCAN_ACCP); 016575 BM13, 016576 BM14,
  016601 BM05, 016604 BM06 (ATRAP_CHK); 012563 BM07, 012570 BM10 (fault scan).
- Trap targets: TRAP_PWF, TRAP_OCBAK @016552, TRAP_OCBA @016550, TRAP_ATRP1 @016614, TRAP_OMESS1,
  TRAP_FATAL @012575 (only from 013217 via TRAP_ACCP @013313 classifier).
- AOB read: `A,SPEC,AOB` @016374 (ACCP_READ, RETURN).
