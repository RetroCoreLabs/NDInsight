# Adding Your Own Monitor Call: MON 175B on SINTRAN III/VSX L07

How to add a user-written monitor call to the SINTRAN kernel, using number **175B** (UserDef5, US5).
All numbers are octal unless marked otherwise.

**Status, 2026-12-02: NOT YET RUN ON A MACHINE.** The table addresses and contents were read from the
carved L07 image, and the seven words of the routine were checked with `nd100-dis`. Section 8 lists
what is and is not proven.

## 1. Why 175B

SINTRAN reserves 170B-177B for user-written calls. Most are already used:

| MON | State in the carved K, L and M images |
|---|---|
| 170B-174B | Taken: MCTAB has a routine for each. The kernel source (a different revision) shows buffer pool calls. COSMOS X.25 uses 170B-173B (GETF, PUTF, GETQ, PUTQ) |
| **175B** | **Free: MCTAB is 0.** No product file or kernel code that calls it was found |
| 176B | MCTAB is 0, but the ND-500 system monitor executes `MON 176` at `133267` in `030-S3SM5`, in the code for 415B (CAMAC) |
| 177B | MCTAB is 0, but the Telex product installs its own call here: [ND-10732](../../Installation/Software/ND-10732/README.md) |

**TPS** is Norsk Data's Transaction Processing System. The name is also used for the kernel option
that adds the buffer pool calls. The manuals reserve numbers for it: one says 170B-175B, another says
170B-177B. Whether the TPS product itself installs anything at 175B is **not known**. If you run the
TPS product, do not use this range.

## 2. The four tables

The K release information (section 4.1.1) says `*DEFINE-USER-MONITOR-CALL` is removed in the VSX
version, so the tables are patched by hand. MCTAB, MPPTAB and TMCTAB are in the system data segment
(DPIT, the page table for system data). GOTAB is in MPIT, the page table for monitor code.

| Table | Purpose | L07 start | Entry for 175B | Now | Set to |
|---|---|---|---|---|---|
| MCTAB | address of the routine, 1 word per call | `005620` | `006015` | `000000` | `141265` |
| TMCTAB | who may call and how, 1 byte per call | `005420` | `005516`, low byte | `001` | `016` |
| MPPTAB | page table the routine is in, 1 byte per call | `006220` | `006316`, low byte | `010` (RPIT) | no change |
| GOTAB | first jump, level 14, 1 word per call | `071233` | `071430` | `MFELL` (`072114`) | no change |

The high byte of `005516` and `006316` belongs to 174B. Keep it.

Call types that matter here (VSX System Documentation, section 5.9):

| Type | RT programs | Background programs |
|---|---|---|
| 1 | allowed (XMCAL) | only from ring 2 or 3 (BMCAL) |
| 16 | allowed (XMCAL) | allowed (BXCAL) |

## 3. The routine

The routine goes in RPIT, the page table for resident code. Word `32` of the save segment holds the
first free RPIT address, `141265` in L07. That agrees with the carved RPIT: zero from there to its end.

This test routine returns the caller's A + 1:

| Address | Word | Instruction | Meaning |
|---|---|---|---|
| `141265` | `135005` | `JPL I (GET0` | get the caller's registers; B points at the working field |
| `141266` | `044412` | `LDA ,B ZAREG` | load the caller's A |
| `141267` | `172401` | `AAA 1` | **your code goes here** |
| `141270` | `004412` | `STA ,B ZAREG` | A returned to the caller |
| `141271` | `125002` | `JMP I (RET` | leave the call |
| `141272` | `000374` | address word | GET0 |
| `141273` | `010341` | address word | RET |

The kernel's own 170B routine reaches the same GET0 and RET through its own address words
(`113436` holds `000374`, `113443` holds `010341`).

Caller's registers in the working field, from the L07 symbol list:

| Offset from B | 7 | 10 | 11 | 12 | 13 | 14 | 15 | 16 |
|---|---|---|---|---|---|---|---|---|
| Register | P | X | T | A | D | L | ZSREG (not checked) | B |

- Change these words to return values.
- For a skip return, the 170B routine adds 1 to the saved P: `MIN ,B 7`.

## 4. Check the pack first

Back up the pack. Log in as SYSTEM, run `@DMAC` and look at these words without changing them:

| Segment | Address | Must show |
|---|---|---|
| `S3SAVE` | `32` | `141265` |
| `S3SRPIT` | `141265`-`141273` | `000000` in every word |
| `S3SDPIT` | `6015` | `000000` |
| `S3SDPIT` | `5516` | `000401` |
| `S3SDPIT` | `6316` | `004010` |

**If any word differs, stop.** The pack is another build or has been patched already.

## 5. Patch

DMAC prints the old contents itself. Type the values only.

```
@DMAC
)CLEAR
)CLOAD S3SRPIT
141265/ 135005     % JPL I (GET0
141266/ 044412     % LDA ,B ZAREG
141267/ 172401     % AAA 1
141270/ 004412     % STA ,B ZAREG
141271/ 125002     % JMP I (RET
141272/ 000374     % address of GET0
141273/ 010341     % address of RET
)CLOAD S3SDPIT
6015/ 141265       % MCTAB
5516/ 000416       % TMCTAB: 174B stays 1, 175B becomes 16
)CLOAD S3SAVE
32/ 141274         % new first free word
)9EXIT
@COLD-START
```

These are the save copies. The cold start copies them into use.

**Test:** in a MAC program, `SAA 5` then `MON 175`. A must be 6 afterwards.

## 6. A longer routine

- Move the two address words to after your code.
- Fix the displacements in `135005` and `125002` to point at them.
- Set `S3SAVE` word `32` to the first word after the routine.
- Stay at or below `141777`, the end of the page already in use. Later pages were not checked.

## 7. Undo

Put back `S3SDPIT` `6015/ 000000` and `5516/ 000401`, zero `S3SRPIT` `141265`-`141273`, set `S3SAVE`
word `32` back to `141265`, and cold start. Reset word `32` only if nothing was added after the routine.

## 8. What is proven

| Claim | State |
|---|---|
| L07 table contents, free address, zeros at `141265`, the GET0 and RET address words | Read from the carved image |
| The seven words decode as shown | Checked with `nd100-dis` |
| 175B empty in K, L and M | MCTAB read in all three. GOTAB confirmed for L and M only: the carved K GOTAB did not match its symbol address |
| Meaning of the types, 170B-177B reserved | ND manuals |
| Segment names `S3SAVE`, `S3SRPIT`, `S3SDPIT` accepted by DMAC | UNVERIFIED on an L pack. From ND's patch log and the K example, which prints `S3D9PIT` (read here as an OCR error for `S3SDPIT`) |
| The patch works | **UNVERIFIED: not run** |
| Calling 175B from an ND-500 program | Not examined |
| K and M | Different addresses. Do not use the L07 ones |

## 9. Sources

- [K release information](../../SINTRAN/Release-Documentation/ND-60230-5-EN%20SINTRAN%20III%20-%20Release%20Information%20-%20K-version.md), section 4.1.1: the tables, and ND's DMAC example for MON 170
- [VSX System Documentation](../../Reference-Manuals/ND-820023-1-EN%20SINTRAN%20III-VSX%20System%20Documentation.md), sections 5.2 and 5.9: tables and call types
- [SINTRAN III Reference Manual](../../Reference-Manuals/ND-60.128.5%20EN%20SINTRAN%20III%20Reference%20Manual.md), `*DEFINE-USER-MONITOR-CALL`
- [CPU number and type on disk](../../SINTRAN/OS/28-CPU-NUMBER-AND-TYPE-ON-DISK.md), section 3.2: ND's own patch log
- [COSMOS X.25 Option Operator's Guide](../../Operations/Cosmos/ND-30.034.01%20COSMOS%20X.25%20Option%20Operator's%20Guide.md): TPS calls and 170B-173B
- [MON call index, L07](../../tools/sintran-segment-carver/versions/L-VSX-500/re/MON-CALL-INDEX.md): the carved MCTAB
- [L07 symbols](../../SINTRAN/NPL-SOURCE/SYMBOLS/L07/SYMBOL-1-LIST.SYMB.TXT)
- [175B_UserDef5.yaml](calls/175B_UserDef5.yaml): the manual text for this call

The folders `170B-UserDef0` to `177B-UserDef7` under the L07 `mon-analysis` say the dispatch table ends
at 161B. That is wrong: they read the table from the wrong carved image.
