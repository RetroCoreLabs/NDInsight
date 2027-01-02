# EXUC, the AFLAG bits and the ACCP registers of the ND-5000

Notes for those who emulate the ND-5000 microcode CPU or the ACCP: what is settled about the sneak cycle (EXUC), the AFLAG status word, the ACCP control decoder
and the mode register, and what the sources do not settle.

[V] = read in the microword, the firmware or the manual, or measured by running them on the RetroCore emulator - [D] = reasoned, not proved - [OPEN] = not known.

---

## 1. Five names that lead astray

| One would think | It is |
|---|---|
| `0x300F`/`0x4016`/`0x8013` = initialisation | the loopback test of the bus in the card's selftest |
| ACON `0x0007` = a read-arm | MASKAIBF |
| `0x795A` = a new start of the octobus | **STOPMIC** |
| `0x220000` = a polled serial port | **ACON**, a control decoder that is driven by writes |
| AFLAG bit 5 (`BM05`) goes to `TRAP_OCBAK` (the next label in the listing) | **`TRAP_OCBA`** |

---

## 2. Settled

| Item | Result |
|---|---|
| AFLAG bits 7/8 | inputs from the IMM/DMM memory management (MMS hardware), data and instruction fault. Nothing to do with the octobus `[V]` |
| `0x220000` command codes | **ACON**, the ACCP Control Decoder. The 17 codes used in the firmware are all in ND-05.020.01 table 9 `[V]` (except `0x08`, used by ENKICK, see [ACCP-OCTOBUS-COMMAND-TABLE-2026-08-02.md](ACCP-OCTOBUS-COMMAND-TABLE-2026-08-02.md)) |
| EXUC sneak target | the **jump field** (`ABS_ADDR`), whatever the sequence type - ND-05.022.1 section 7.4 `[V]` |
| Where AFLAG bits 5 and 6 go in `SCAN_ACCP` | bit 5 -> `TRAP_OCBA` @ 0o16550; bit 6 -> falls through to 0o16565 `[V]` |
| ACCP reply form | ack = `0x00`; nak = `FF`, Messnak code, two ASTS bytes `[V]` |
| `0x001131E2` | the selftest status word, read by the console summary `0xF1A4` and by `RTEST` `0x6632` `[V]` |

---

## 3. EXUC on a conditional word: the manual contradicts itself

ND-05.022.1 section 7.3.5 has rules for a conditional word with EXUC set: two execution cycles, EXCYC1 and EXCYC2, each of which may run another word. Rule 1 says that
EXCYC1 is run whenever the word sets EXUC, and does not say that it depends on the path taken. This does not agree with section 7.2 of the same manual: 91 places in the B30
control store are in conflict.

Tried on an emulator:

- With rule 1 as written, the loop counter is counted down twice per turn in `SHIFT_ROT` @0o17070 and the routine never ends. Running EXCYC1 only when the condition is false
  works there.
- EXCYC2 occurs in the code: 47 places in B30 and the same number in A30, and 3 times in one cold start (in the same start 39 sneak cycles ran, in 62,851 microcycles). With EXCYC2 taken as the word at EXCYC1's jump field, or as the word at EXCYC1's address + 1,
  instructions such as `DIV`, `LOOP` and `ENT`/`RET` went wrong. Neither reading is right as it stands.

What the hardware does is not known. It needs a real machine or a third source.

---

## 4. ATRAP, FATAL and the AOB read

The upper byte of the ACCP mode register MREG `[V]`: bit 7 OBACT, 6 AOBF, **5 FATAL**, **4 ATRAP**, 3 OMESS. The firmware writes it at `0x330000` with whole bytes, `0xD0` and
`0xF0` among them, and not only with bit instructions.

On the CPU side ATRAP is AFLAG bit 5, and FATAL is not an AFLAG bit: it is a value of the async trap word, see
[ANSWERS-ACCP-CPU-SEAM-CONTRACT-2026-08-04.md](ANSWERS-ACCP-CPU-SEAM-CONTRACT-2026-08-04.md).

**What a read of AOB clears is not settled.** ND-05.020.01 contradicts itself: the note to table 8 says that bits 8-15 are reset when AOB is read, while the
text names only AOBF and ATRAP. With the second reading, every delivery of `0xF0` followed by a read of AOB leaves FATAL set and ATRAP clear.

To set FATAL alone one can use the console command that loads the mode register (`Cmd31_LoadModeRegister` @ `0x945E`). It is the one command of its kind that does not check the flag
`0x1143AC`, "microprogram running". The prompt takes the number in the console's current base, which is 16 after a start and can be changed to 8 or 10: FATAL is 20 in base 16 and
40 in base 8. Typing 20 in base 8 sets ATRAP instead.

---

## 5. Not known

| Item | What would settle it |
|---|---|
| What sets each of AFLAG bits 5 and 6 in the hardware | the wiring from MREG to AFLAG |
| 7.3.5 rule 1 against 7.2 in ND-05.022.1 (91 places) | real hardware or a third source |
| Whether the ND-5000 microcode can reach `OCB_CLNUP` when words come through AOB with ATRAP but without OMESS, as the system parameters may at a start | running the microcode with that input |
