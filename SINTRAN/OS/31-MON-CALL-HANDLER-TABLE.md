# MON call handler table - SINTRAN III version L07

Every monitor call number, with the handler the L07 system really jumps to. All ND numbers are
**octal** (base 8) unless marked "decimal". "MON 317" in this file means `MON 317B`.

## How to read this table

A monitor call enters SINTRAN on **level 14** (`ENT14`). The level-14 code takes the call number
from the `MON` instruction, keeps only the low 8 bits, and jumps through a 256-word table called
**`GOTAB`**. There are then three kinds of slot:

1. **Fast slot (`M1`, `M2`, ... `M377`).** The slot points at a two-word stub that loads a routine
   word and jumps to `IOB14` (`071660`). `IOB14` writes that word into the P register of **level 4**
   and starts level 4. The real work runs on level 4.
2. **`MFELL` slot (`072114`).** `MFELL` copies the call number into the X register of **level 2**
   (the monitor level), puts `CALLP` (`032201`) into the P register of level 2, and starts level 2.
   On level 2 the handler is then taken from a second table, **`MCTAB`** (`005620`), one word per call
   number. For these calls the "Handler" column is `MCTAB[n]`. **Level 2 only passes the call on:** most
   handlers then run on **level 1**, in the page table given by a third table, `MPPTA`. See
   [35-MON-CALL-LEVEL-AND-PAGE-TABLE.md](35-MON-CALL-LEVEL-AND-PAGE-TABLE.md) for the level and page table of every call.
3. **`MONERR` slot (`072163`).** Illegal call: `T=:A; CALL 9ERR(#00); GO FAR ABOR`.
4. One slot, **200**, points straight at `XMSGY` (`007516`), the XMSG entry.

Columns:

| Column | Meaning |
|--------|---------|
| MON | call number, octal |
| Manual name | the `name:` field of [Developer/MON/calls/](../../Developer/MON/calls/) `<n>B_*.yaml`; `-` = no YAML for this number |
| GOTAB[n] | the word read from the carved bytes at `071233 + n` |
| MCTAB[n] | the word read from the carved bytes at `005620 + n`; `0` = empty slot. Shown for every slot, but only `MFELL` slots use it |
| Handler symbol | the L07 symbol(s) whose value equals the handler address. File in brackets: S1 = SYMBOL-1-LIST, S2 = SYMBOL-2-LIST, FS = FILSYS-SYMBOLS, N5 = N500-SYMBOLS, XM = XMSG-SYMBOL-LIST, RT = RTLO-SYMBOLS. Symbols keep only 5 characters; two names on one row are two names with the same value (one of them can be an unrelated name from another table) |
| Address | the handler address, octal |
| Non-zero code at the address in | which of six carved page-table images hold a non-zero word at that address (see note E). This is **not** proof of where the handler lives |
| Level | the level the call is on straight after level 14 hands it on (**not** where the handler runs: see [35-MON-CALL-LEVEL-AND-PAGE-TABLE.md](35-MON-CALL-LEVEL-AND-PAGE-TABLE.md)), read from the bytes of `MFELL` / `IOB14` (note F) |
| NPL source | a label in [SINTRAN/NPL-SOURCE/NPL/](../NPL-SOURCE/NPL/) whose name starts with the 5-character symbol. **This source is another SINTRAN revision, not L07**, and the match is by name only. `+n more` = more labels with the same 5-character start |
| Analysis folder | the per-call folder under `tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/`, if one exists. Those folders were **not** used to fill any cell here, and several of them are known to be wrong (see "What contradicts other documents") |

Notes used in the table:

- **(A)** `072163` has no L07 symbol of its own (the L07 tables give `OPSCR` and `LAPRO` for that value;
  both are names from other address spaces). It is named `MONERR` because the NPL source `GOTAB`
  ([MP-P2-2.NPL:184-215](../NPL-SOURCE/NPL/MP-P2-2.NPL)) has `MONERR` in exactly these 20 slots, and the
  L07 bytes have the same shape: `072163 146165` (`T=:A`), `072164 135075` (`JPL I` through the
  word at `072261` = `012210` = `9ERR` in SYMBOL-1-LIST).
- **(B)** The stub names `M1` ... `M377` are not in the L07 symbol tables. They are the names the NPL
  source gives the same slots. What is read from L07 bytes: each stub is `LDA` + `JMP`, and every
  `JMP` lands on `071660` (for example `071634 124024` = `JMP *+24` = `071660`). `M377` (`071657`)
  is one word, `LDA`, and runs straight on into `071660`.
- **(C)** Source line of the stub label in the other revision.
- **(D)** Numbers 400 and up cannot reach `GOTAB` or `MCTAB`: the level-14 code masks the number
  with `377` (the constant at `072266` is `000377`). These are ND-500 calls; their dispatch inside
  the ND-500 monitor was not decoded for this file.
- **(E)** Images checked: RPIT = `025-S3IRPIT`, MPIT = `026-S3IMPIT`, IPIT = `066-S3IIPIT`,
  5PIT = `050-S3I5PIT`, S3FS = `006-S3FS`, S3CP = `003-S3CP`. Most addresses are non-zero in
  several images at once, because the same address is used by many segments (overlays). Which
  page table is active when the handler runs is in [35-MON-CALL-LEVEL-AND-PAGE-TABLE.md](35-MON-CALL-LEVEL-AND-PAGE-TABLE.md).
  A handler name from FILSYS-SYMBOLS (FS) tells that the symbol is in the file system's symbol
  list; it was not checked further.
- **(F)** Read from L07 bytes. `IRW` = `153400 + level*10 + register` (register 2 = P, 7 = X, 0 = status).
  `MFELL` at `072114`: `146165`, `153427` (`IRW` level 2, X), `044043` (`LDA` of `072161` = `032201` =
  `CALLP`), `153422` (`IRW` level 2, P), `170404` (`SAA 4`, bit 2), `150306` (`MST PID`),
  `150307` (`MST PIE`), `125014` (`JMP` to `RET14`). `IOB14` at `071660`: `153442` (`IRW` level 4, P),
  `170401`, `153440` (`IRW` level 4, status), `170420` (`SAA 20`, bit 4), `150306` (`MST PID`),
  `125014`. "Monitor level = level 2" agrees with [LEVELS-AND-PAGE-TABLES.md](../../tools/sintran-segment-carver/LEVELS-AND-PAGE-TABLES.md).
  What happens after `CALLP` (a change to level 1 and a page-table switch) is decoded in [35-MON-CALL-LEVEL-AND-PAGE-TABLE.md](35-MON-CALL-LEVEL-AND-PAGE-TABLE.md).

## How it was made (re-run it)

Inputs, all in this repository:

- `tools/sintran-segment-carver/versions/L-VSX-500/segments/026-S3IMPIT.bin` (load address `032000`)
  and `044-S3IDPIT.bin` (load address `004000`), big-endian words. Byte offset of a word =
  `(address - load address) * 2`.
- `SINTRAN/NPL-SOURCE/SYMBOLS/L07/*.SYMB.TXT` (`name=octal`).

Steps:

1. **Find `GOTAB`.** In `026-S3IMPIT` the dispatch is `072256 057020` (`LDX I ,X 20`, reads the
   pointer word at `072276`) and `072260 126000` (`JMP ,X`). The pointer word `072276` holds
   `071233` (= `MGOTA` in SYMBOL-1-LIST). The mask constant at `072266` is `000377`.
2. **Read `GOTAB`**: 256 words at `071233`, byte offset `(071233 - 032000) * 2` = 32054 decimal.
   **Check it** against three known slots before use: slot 0 = `072114` (`MFELL`),
   slot 1 = `071633` (`M1`), slot 2 = `071635` (`M2`). All three match.
   Result: 224 slots `MFELL`, 20 slots `MONERR` (`072163`), 11 stubs to `IOB14`, 1 slot `XMSGY`.
3. **Read `MCTAB`**: 256 words at `005620` (= `MCTAB` and `9MCTA` in SYMBOL-1-LIST) in
   `044-S3IDPIT`, byte offset `(005620 - 004000) * 2` = 1824 decimal. **Check it**: slot 5 =
   `102021` (`RDISK`), slot 144 = `026354` (`MAGTP`), slot 317 = `050701` (`UECOM`), slot 60 =
   `030416` (`N500M`). All match. Result: 216 non-zero slots, every one equal to an L07 symbol value.
4. **Resolve** each address against every L07 symbol file (exact value match). The value 0 is never
   resolved (hundreds of data offsets have value 0).
5. **Search the NPL source** for a label (`NAME:` after the address column or after `;`) equal to the
   symbol, or starting with it when the symbol is 5 characters long.
6. Python, about 100 lines; no other tool. Hand check of one slot (`1824 + 2*207` decimal, 207 = `317` octal):
   `dd if=044-S3IDPIT.bin bs=1 skip=2238 count=2 | od -An -tx1` gives `51 c1` = `050701`.

## Counts

| | Calls |
|---|---|
| `MFELL` slot with a non-zero `MCTAB` word (handler resolved to an L07 symbol) | 206 |
| Fast slot to level 4 via `IOB14` (stub address read; stub name from source only) | 11 |
| `XMSGY` (slot 200, resolved in SYMBOL-1-LIST) | 1 |
| `MONERR` - illegal call (address read; name from source only) | 20 |
| `MFELL` slot with `MCTAB` = 0 - handler **not known** | 18 |
| Numbers 400 and up from the manual YAMLs - handler **not known** | 46 |

## The table

| MON | Manual name | GOTAB[n] | MCTAB[n] | Handler symbol | Address | Non-zero code at the address in | Level | NPL source (other revision) | Analysis folder |
|-----|-------------|----------|----------|----------------|---------|---------------------------------|-------|-----------------------------|-----------------|
| 0 | ExitFromProgram | `072114` MFELL | `032673` | PRTEX (S1), RTEXT (S1) | `032673` | RPIT MPIT 5PIT S3FS S3CP | 14, then 2 (MFELL) | not found | [0B-ExitFromProgram](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/0B-ExitFromProgram/README.md) |
| 1 | InByte | `071633` | `026576` | M1 (B) -> IOB14 `071660` | `071633` | MPIT | 14, then 4 (IOB14) | `M1` [MP-P2-2.NPL:231](../NPL-SOURCE/NPL/MP-P2-2.NPL) (C) | [1B-InByte](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/1B-InByte/README.md) |
| 2 | OutByte | `071635` | `026600` | M2 (B) -> IOB14 `071660` | `071635` | MPIT | 14, then 4 (IOB14) | `M2` [MP-P2-2.NPL:232](../NPL-SOURCE/NPL/MP-P2-2.NPL) (C) | [2B-OutByte](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/2B-OutByte/README.md) |
| 3 | SetEcho | `072114` MFELL | `044540` | ECHOM (S1) | `044540` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [3B-SetEcho](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/3B-SetEcho/README.md) |
| 4 | SetBreak | `072114` MFELL | `044425` | BRKM (S1) | `044425` | RPIT MPIT IPIT S3FS | 14, then 2 (MFELL) | not found | [4B-SetBreak](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/4B-SetBreak/README.md) |
| 5 | ReadScratchFile | `072114` MFELL | `102021` | RDISK (FS) | `102021` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `RDISK` [PH-P2-OPPSTART.NPL:710](../NPL-SOURCE/NPL/PH-P2-OPPSTART.NPL) | [005B-ReadScratchFile](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/005B-ReadScratchFile/README.md) |
| 6 | WriteScratchFile | `072114` MFELL | `102023` | WDISK (FS) | `102023` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `WDISK` [PH-P2-OPPSTART.NPL:712](../NPL-SOURCE/NPL/PH-P2-OPPSTART.NPL) | [006B-WriteScratchFile](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/006B-WriteScratchFile/README.md) |
| 7 | ReadBlock | `072114` MFELL | `026572` | XRPAG (FS) | `026572` | S3FS | 14, then 2 (MFELL) | not found | [7B-ReadBlock](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/7B-ReadBlock/README.md) |
| 10 | WriteBlock | `072114` MFELL | `026574` | XWPAG (FS) | `026574` | 5PIT S3FS | 14, then 2 (MFELL) | not found | [10B-WriteBlock](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/10B-WriteBlock/README.md) |
| 11 | GetBasicTime | `072114` MFELL | `040747` | TIME (S1) | `040747` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [11B-GetBasicTime](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/11B-GetBasicTime/README.md) |
| 12 | SetCommandBuffer | `072114` MFELL | `050666` | SETOL (S1) | `050666` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [12B-SetCommandBuffer](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/12B-SetCommandBuffer/README.md) |
| 13 | ClearInBuffer | `072114` MFELL | `044120` | CIBUF (S1) | `044120` | RPIT MPIT IPIT S3FS | 14, then 2 (MFELL) | not found | [013B-ClearInBuffer](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/013B-ClearInBuffer/README.md) |
| 14 | ClearOutBuffer | `072114` MFELL | `044125` | COBUF (S1) | `044125` | RPIT MPIT IPIT S3FS | 14, then 2 (MFELL) | not found | [014B-ClearOutBuffer](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/014B-ClearOutBuffer/README.md) |
| 15 | SETUP | `072114` MFELL | `103417` | SETUP (FS) | `103417` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [015B-Undocumented](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/015B-Undocumented/README.md) |
| 16 | GetTerminalType | `072114` MFELL | `044630` | MGTTY (S1) | `044630` | RPIT MPIT IPIT S3FS | 14, then 2 (MFELL) | not found | [16B-GetTerminalType](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/16B-GetTerminalType/README.md) |
| 17 | SetTerminalType | `072114` MFELL | `044626` | MSTTY (S1) | `044626` | RPIT MPIT IPIT S3FS | 14, then 2 (MFELL) | not found | [17B-SetTerminalType](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/17B-SetTerminalType/README.md) |
| 20 | WCI | `072114` MFELL | `103463` | WCI (FS) | `103463` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 21 | InUpTo8Bytes | `071637` | `033734` | M21 (B) -> IOB14 `071660` | `071637` | MPIT | 14, then 4 (IOB14) | `M21` [MP-P2-2.NPL:233](../NPL-SOURCE/NPL/MP-P2-2.NPL) (C) | - |
| 22 | OutUpTo8Bytes | `071641` | `033557` | M22 (B) -> IOB14 `071660` | `071641` | MPIT | 14, then 4 (IOB14) | `M22` [MP-P2-2.NPL:234](../NPL-SOURCE/NPL/MP-P2-2.NPL) (C) | - |
| 23 | In8Bytes | `071643` | `033736` | M23 (B) -> IOB14 `071660` | `071643` | MPIT | 14, then 4 (IOB14) | `M23` [MP-P2-2.NPL:235](../NPL-SOURCE/NPL/MP-P2-2.NPL) (C) | - |
| 24 | Out8Bytes | `071645` | `033561` | M24 (B) -> IOB14 `071660` | `071645` | MPIT | 14, then 4 (IOB14) | `M24` [MP-P2-2.NPL:236](../NPL-SOURCE/NPL/MP-P2-2.NPL) (C) | - |
| 25 | SetPosition | `072114` MFELL | `103602` | SETW (FS) | `103602` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 26 | GetLastByte | `072114` MFELL | `045112` | LSTC (S1) | `045112` | RPIT MPIT IPIT S3FS | 14, then 2 (MFELL) | not found | - |
| 27 | GetRTDescr | `072114` MFELL | `037404` | RDSC (S1) | `037404` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 30 | GetOwnRTAddress | `072114` MFELL | `072036` | GTRT (S2) | `072036` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | `GTRT` [RP-P2-1.NPL:34](../NPL-SOURCE/NPL/RP-P2-1.NPL) | [30B-GetOwnRTAddress](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/30B-GetOwnRTAddress/README.md) |
| 31 | IOInstruction | `072114` MFELL | `045037` | 3BACK (RT), EXIOX (S1) | `045037` | RPIT MPIT IPIT S3FS | 14, then 2 (MFELL) | not found | - |
| 32 | OutMessage | `072114` MFELL | `102453` | MSG (S2) | `102453` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `MSG` [RP-P2-MONCALLS.NPL:1305](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | [32B-OutMessage](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/32B-OutMessage/README.md) |
| 33 | AltPageTable | `072114` MFELL | `037246` | MALTN (S1) | `037246` | RPIT MPIT 5PIT S3FS S3CP | 14, then 2 (MFELL) | not found | [33B-AltPageTable](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/33B-AltPageTable/README.md) |
| 34 | NormalPageTable | `072114` MFELL | `037313` | MALTF (S1) | `037313` | RPIT MPIT IPIT 5PIT S3FS S3CP | 14, then 2 (MFELL) | not found | [34B-NormalPageTable](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/34B-NormalPageTable/README.md) |
| 35 | OutNumber | `072114` MFELL | `051377` | IOUT (S1) | `051377` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 36 | NoWaitSwitch | `072114` MFELL | `044743` | NOWAI (S1) | `044743` | RPIT MPIT IPIT S3FS | 14, then 2 (MFELL) | not found | - |
| 37 | ReadADChannel | `072114` MFELL | `0` | not known (MCTAB slot is 0) | - | - | 14, then 2 (MFELL) | - | - |
| 40 | CloseSpoolingFile | `072114` MFELL | `067572` | SPCLO (FS) | `067572` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 41 | ReadObjectEntry | `072114` MFELL | `104035` | MROBJ (FS) | `104035` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [41B-ReadObjectEntry](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/41B-ReadObjectEntry/README.md) |
| 42 | OpenFromBuffer | `072114` MFELL | `103037` | OLDOP (FS) | `103037` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [042B-Undocumented](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/042B-Undocumented/README.md) |
| 43 | CloseFile | `072114` MFELL | `103355` | CLOFI (FS) | `103355` | S3FS S3CP | 14, then 2 (MFELL) | `CLOFI` [RP-P2-ACCRT.NPL:241](../NPL-SOURCE/NPL/RP-P2-ACCRT.NPL) | [43B-CloseFile](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/43B-CloseFile/README.md) |
| 44 | GetUserEntry | `072114` MFELL | `105010` | MRUSE (FS) | `105010` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [44B-GetUserEntry](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/44B-GetUserEntry/README.md) |
| 45 | GetTypeRing | `072114` MFELL | `002235` | BDBRK (S1) | `002235` | none | 14, then 2 (MFELL) | not found | [045B-DefineBreakpoint](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/045B-DefineBreakpoint/README.md) |
| 46 | GetBreakpointInfo | `072114` MFELL | `002245` | BGBRK (S1) | `002245` | none | 14, then 2 (MFELL) | not found | - |
| 47 | SetBreakpoint | `072114` MFELL | `002274` | BSBRK (S1) | `002274` | none | 14, then 2 (MFELL) | not found | - |
| 50 | OpenFile | `072114` MFELL | `103034` | OPFIL (FS) | `103034` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [50B-OpenFile](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/50B-OpenFile/README.md) |
| 51 | DMACBreakpoint | `072114` MFELL | `014263` | GBRKD (S1) | `014263` | none | 14, then 2 (MFELL) | not found | [051B-DMACBreakpoint](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/051B-DMACBreakpoint/README.md) |
| 52 | TerminalMode | `072114` MFELL | `046535` | MTERM (S1) | `046535` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [52B-TerminalMode](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/52B-TerminalMode/README.md) |
| 53 | GetSegmentEntry | `072114` MFELL | `040232` | MRSEG (S1) | `040232` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [53B-GetSegmentEntry](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/53B-GetSegmentEntry/README.md) |
| 54 | DeleteFile | `072114` MFELL | `106063` | MDLFI (FS) | `106063` | RPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [54B-DeleteFile](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/54B-DeleteFile/README.md) |
| 55 | GetSpoolingEntry | `072114` MFELL | `106212` | RSPQE (FS) | `106212` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 56 | SetUserParam | `072114` MFELL | `102363` | MPASE (S2) | `102363` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `MPASET` [RP-P2-MONCALLS.NPL:1253](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | [56B-SetUserParam](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/56B-SetUserParam/README.md) |
| 57 | GetUserParam | `072114` MFELL | `102365` | MPAGE (S2) | `102365` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `MPAGET` [RP-P2-MONCALLS.NPL:1254](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | [57B-GetUserParam](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/57B-GetUserParam/README.md) |
| 60 | N500M | `072114` MFELL | `030416` | N500M (S2) | `030416` | 5PIT S3FS S3CP | 14, then 2 (MFELL) | `N500M` [5P-P2-MON60.NPL:1143](../NPL-SOURCE/NPL/5P-P2-MON60.NPL) | [60B-N500M](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/60B-N500M/README.md) |
| 61 | MemoryAllocation | `072114` MFELL | `076540` | FIXC5 (S2) | `076540` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | `FIXC500` [RP-P2-MONCALLS.NPL:276](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | - |
| 62 | GetBytesInFile | `072114` MFELL | `103767` | RMAX (FS) | `103767` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [62B-GetBytesInFile](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/62B-GetBytesInFile/README.md) |
| 63 | In4x2Bytes | `071647` | `033740` | M63 (B) -> IOB14 `071660` | `071647` | MPIT | 14, then 4 (IOB14) | `M63` [MP-P2-2.NPL:237](../NPL-SOURCE/NPL/MP-P2-2.NPL) (C) | - |
| 64 | WarningMessage | `072114` MFELL | `016714` | ERMSG (S1) | `016714` | none | 14, then 2 (MFELL) | not found | [64B-WarningMessage](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/64B-WarningMessage/README.md) |
| 65 | ErrorMessage | `072114` MFELL | `016716` | QERMS (S1) | `016716` | none | 14, then 2 (MFELL) | not found | [65B-ErrorMessage](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/65B-ErrorMessage/README.md) |
| 66 | InBufferSpace | `072114` MFELL | `044203` | ISIZE (S1) | `044203` | RPIT IPIT S3FS | 14, then 2 (MFELL) | not found | [66B-InBufferSpace](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/66B-InBufferSpace/README.md) |
| 67 | OutBufferSpace | `072114` MFELL | `044231` | OSIZE (S1) | `044231` | RPIT MPIT IPIT S3FS | 14, then 2 (MFELL) | not found | [067B-OutBufferSpace](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/067B-OutBufferSpace/README.md) |
| 70 | CallCommand | `072114` MFELL | `050673` | COMSB (S1) | `050673` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 71 | DisableEscape | `072114` MFELL | `047020` | MCDES (S1) | `047020` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [71B-DisableEscape](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/71B-DisableEscape/README.md) |
| 72 | EnableEscape | `072114` MFELL | `047022` | MCEES (S1) | `047022` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [72B-EnableEscape](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/72B-EnableEscape/README.md) |
| 73 | SetMaxBytes | `072114` MFELL | `103706` | SMAX (FS) | `103706` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [73B-SetMaxBytes](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/73B-SetMaxBytes/README.md) |
| 74 | SetStartByte | `072114` MFELL | `103720` | SETBY (FS) | `103720` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [074B-SetStartByte](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/074B-SetStartByte/README.md) |
| 75 | GetStartByte | `072114` MFELL | `104005` | REABT (FS) | `104005` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [075B-GetStartByte](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/075B-GetStartByte/README.md) |
| 76 | SetBlockSize | `072114` MFELL | `103752` | SBSIZ (FS) | `103752` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [76B-SetBlockSize](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/76B-SetBlockSize/README.md) |
| 77 | SetStartBlock | `072114` MFELL | `103735` | SETBC (FS) | `103735` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [77B-SetStartBlock](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/77B-SetStartBlock/README.md) |
| 100 | StartRTProgram | `072114` MFELL | `036620` | 7DGEY (RT), RT (S1) | `036620` | RPIT MPIT IPIT 5PIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 101 | DelayStart | `072114` MFELL | `040470` | SET (S1) | `040470` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 102 | StartupTime | `072114` MFELL | `040527` | LUSTX (S1), ABSET (S1) | `040527` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 103 | StartupInterval | `072114` MFELL | `040444` | INTV (S1) | `040444` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 104 | SuspendProgram | `072114` MFELL | `040645` | HOLD (S1) | `040645` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [104B-SuspendProgram](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/104B-SuspendProgram/README.md) |
| 105 | StopRTProgram | `072114` MFELL | `036721` | ABORT (S1) | `036721` | RPIT MPIT IPIT 5PIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 106 | StartOnInterrupt | `072114` MFELL | `046373` | CONCT (S1) | `046373` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 107 | NoInterruptStart | `072114` MFELL | `046470` | DSCNT (S1) | `046470` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 110 | SetRTPriority | `072114` MFELL | `036634` | PRIOR (S1) | `036634` | RPIT MPIT IPIT 5PIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 111 | SetClock | `072114` MFELL | `041147` | UPDAT (S1) | `041147` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 112 | AdjustClock | `072114` MFELL | `041037` | CLADJ (S1) | `041037` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 113 | GetCurrentTime | `072114` MFELL | `040756` | CLOCK (S1) | `040756` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [113B-GetCurrentTime](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/113B-GetCurrentTime/README.md) |
| 114 | GetTimeUsed | `072114` MFELL | `041303` | TUSED (S1) | `041303` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [114B-GetTimeUsed](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/114B-GetTimeUsed/README.md) |
| 115 | FixScattered | `072114` MFELL | `067130` | MOFIX (S2) | `067130` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | `MOFIX` [RP-P2-SEGADM.NPL:251](../NPL-SOURCE/NPL/RP-P2-SEGADM.NPL) | - |
| 116 | UnfixSegment | `072114` MFELL | `067341` | MUNFI (S2) | `067341` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | `MUNFIX` [RP-P2-SEGADM.NPL:297](../NPL-SOURCE/NPL/RP-P2-SEGADM.NPL) | - |
| 117 | ReadFromFile | `072114` MFELL | `026405` | XRFIL (FS) | `026405` | 5PIT S3FS | 14, then 2 (MFELL) | not found | [117B-ReadFromFile](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/117B-ReadFromFile/README.md) |
| 120 | WriteToFile | `072114` MFELL | `026407` | XWFIL (FS) | `026407` | 5PIT S3FS | 14, then 2 (MFELL) | not found | [120B-WriteToFile](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/120B-WriteToFile/README.md) |
| 121 | AwaitFileTransfer | `072114` MFELL | `043717` | ABL1 (RT), WAITF (S1) | `043717` | RPIT MPIT S3FS | 14, then 2 (MFELL) | not found | [121B-AwaitFileTransfer](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/121B-AwaitFileTransfer/README.md) |
| 122 | ReserveResource | `072114` MFELL | `037103` | RESRV (S1) | `037103` | RPIT MPIT IPIT 5PIT S3FS S3CP | 14, then 2 (MFELL) | not found | [122B-ReserveResource](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/122B-ReserveResource/README.md) |
| 123 | ReleaseResource | `072114` MFELL | `037156` | RELES (S1) | `037156` | RPIT MPIT IPIT 5PIT S3FS S3CP | 14, then 2 (MFELL) | not found | [123B-ReleaseResource](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/123B-ReleaseResource/README.md) |
| 124 | ForceReserve | `072114` MFELL | `037076` | PRSRV (S1) | `037076` | RPIT MPIT IPIT 5PIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 125 | ForceRelease | `072114` MFELL | `037147` | PRLS (S1) | `037147` | RPIT MPIT IPIT 5PIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 126 | ExactDelayStart | `072114` MFELL | `040477` | DSET (S1) | `040477` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 127 | ExactStartup | `072114` MFELL | `040611` | M4CRT (N5), DABST (S1) | `040611` | RPIT MPIT IPIT S3FS | 14, then 2 (MFELL) | not found | - |
| 130 | ExactInterval | `072114` MFELL | `040453` | DINTV (S1) | `040453` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 131 | DataTransfer | `072114` MFELL | `034026` | X163T (S1), ABSTR (S1) | `034026` | RPIT MPIT IPIT 5PIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 132 | JumpToSegment | `072114` MFELL | `066355` | MCALL (S2) | `066355` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | `MCALL` [RP-P2-SEGADM.NPL:43](../NPL-SOURCE/NPL/RP-P2-SEGADM.NPL) | - |
| 133 | ExitFromSegment | `072114` MFELL | `066410` | MEXIT (S2) | `066410` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | `MEXIT` [RP-P2-SEGADM.NPL:57](../NPL-SOURCE/NPL/RP-P2-SEGADM.NPL) | - |
| 134 | ExitRTProgram | `072114` MFELL | `032673` | PRTEX (S1), RTEXT (S1) | `032673` | RPIT MPIT 5PIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 135 | WaitForRestart | `072114` MFELL | `032650` | RTWT (S1) | `032650` | RPIT MPIT 5PIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 136 | EnableRTStart | `072114` MFELL | `072045` | RTON (S2) | `072045` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | `RTON` [RP-P2-1.NPL:45](../NPL-SOURCE/NPL/RP-P2-1.NPL) | - |
| 137 | DisableRTStart | `072114` MFELL | `072052` | RTOFF (S2) | `072052` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | `RTOFF` [RP-P2-1.NPL:46](../NPL-SOURCE/NPL/RP-P2-1.NPL) | - |
| 140 | ReservationInfo | `072114` MFELL | `037213` | WHERE (S1) | `037213` | RPIT MPIT IPIT 5PIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 141 | DeviceControl | `072114` MFELL | `044021` | IOSET (S1) | `044021` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 142 | ToErrorDevice | `072114` MFELL | `071776` | ERRMO (S2) | `071776` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | `ERRMON` [RP-P2-1.NPL:20](../NPL-SOURCE/NPL/RP-P2-1.NPL) | [142B-ToErrorDevice](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/142B-ToErrorDevice/README.md) |
| 143 | ExecutionInfo | `072114` MFELL | `051430` | RSIO (S1) | `051430` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [143B-ExecutionInfo](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/143B-ExecutionInfo/README.md) |
| 144 | DeviceFunction | `072114` MFELL | `026354` | MAGTP (FS) | `026354` | 5PIT S3FS | 14, then 2 (MFELL) | not found | [144B-DeviceFunction](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/144B-DeviceFunction/README.md) |
| 145 | - | `072114` MFELL | `0` | not known (MCTAB slot is 0) | - | - | 14, then 2 (MFELL) | - | - |
| 146 | PrivInstruction | `072114` MFELL | `113027` | IPRIV (S2) | `113027` | RPIT S3FS S3CP | 14, then 2 (MFELL) | `IPRIV` [RP-P2-MONCALLS.NPL:3556](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | - |
| 147 | CAMACFunction | `072114` MFELL | `113064` | CAMAC (S2) | `113064` | RPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 150 | CAMACGLRegister | `072114` MFELL | `113134` | GL (S2) | `113134` | RPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 151 | GetRTAddress | `072114` MFELL | `041426` | GRTDA (S1) | `041426` | RPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 152 | GetRTName | `072114` MFELL | `041745` | WMSBA (S1), GRTNA (S1) | `041745` | RPIT MPIT IPIT S3FS | 14, then 2 (MFELL) | not found | [152B-GetRTName](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/152B-GetRTName/README.md) |
| 153 | CAMACIOInstruction | `072114` MFELL | `113154` | IOXN (S2) | `113154` | RPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 154 | AssignCAMACLAM | `072114` MFELL | `113166` | ASSIG (S2) | `113166` | RPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 155 | GraphicFunction | `072114` MFELL | `0` | not known (MCTAB slot is 0) | - | - | 14, then 2 (MFELL) | - | [155B-GraphicFunction](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/155B-GraphicFunction/README.md) |
| 156 | - | `072114` MFELL | `113241` | BCNAF (S2) | `113241` | RPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 157 | SegmentToPageTable | `072114` MFELL | `067764` | ENTSG (S2) | `067764` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | `ENTSG` [RP-P2-SEGADM.NPL:451](../NPL-SOURCE/NPL/RP-P2-SEGADM.NPL) | [157B-SegmentToPageTable](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/157B-SegmentToPageTable/README.md) |
| 160 | FixContiguous | `072114` MFELL | `076342` | FIXC (S2) | `076342` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | `FIXC` [RP-P2-MONCALLS.NPL:37](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | - |
| 161 | InString | `072114` MFELL | `112430` | 3INST (S2) | `112430` | RPIT S3FS S3CP | 14, then 2 (MFELL) | `3INSTR` [RP-P2-MONCALLS.NPL:3462](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | - |
| 162 | OutString | `072114` MFELL | `112671` | 3OUTS (S2) | `112671` | RPIT S3FS S3CP | 14, then 2 (MFELL) | `3OUTST` [RP-P2-MONCALLS.NPL:3522](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | [162B-OutString](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/162B-OutString/README.md) |
| 163 | AwaitRequest | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 164 | SaveSegment | `072114` MFELL | `071537` | WSEG (S2) | `071537` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | `WSEG` [RP-P2-SEGADM.NPL:990](../NPL-SOURCE/NPL/RP-P2-SEGADM.NPL) | - |
| 165 | GetInRegisters | `072114` MFELL | `0` | not known (MCTAB slot is 0) | - | - | 14, then 2 (MFELL) | - | - |
| 166 | SetOutRegisters | `072114` MFELL | `0` | not known (MCTAB slot is 0) | - | - | 14, then 2 (MFELL) | - | - |
| 167 | AttachSegment | `072114` MFELL | `067623` | REENT (S2) | `067623` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | `REENT` [RP-P2-SEGADM.NPL:356](../NPL-SOURCE/NPL/RP-P2-SEGADM.NPL) | - |
| 170 | UserDef0 | `072114` MFELL | `113321` | US0X (S2), US0 (S2) | `113321` | RPIT S3FS S3CP | 14, then 2 (MFELL) | `US0X` [RP-P2-MONCALLS.NPL:3723](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | [170B-UserDef0](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/170B-UserDef0/README.md) |
| 171 | UserDef1 | `072114` MFELL | `113452` | TPFR1 (S2), TPFRS (S2), US1X (S2), US1 (S2) | `113452` | RPIT S3FS S3CP | 14, then 2 (MFELL) | `US1X` [RP-P2-MONCALLS.NPL:3793](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | [171B-UserDef1](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/171B-UserDef1/README.md) |
| 172 | UserDef2 | `072114` MFELL | `113610` | US2X (S2), US2 (S2) | `113610` | RPIT S3FS S3CP | 14, then 2 (MFELL) | `US2X` [RP-P2-MONCALLS.NPL:3851](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | [172B-UserDef2](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/172B-UserDef2/README.md) |
| 173 | UserDef3 | `072114` MFELL | `113704` | US3X (S2), US3 (S2) | `113704` | RPIT S3FS S3CP | 14, then 2 (MFELL) | `US3X` [RP-P2-MONCALLS.NPL:3907](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | [173B-UserDef3](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/173B-UserDef3/README.md) |
| 174 | UserDef4 | `072114` MFELL | `113770` | US4X (S2), US4 (S2) | `113770` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `US4X` [RP-P2-MONCALLS.NPL:3976](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | [174B-UserDef4](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/174B-UserDef4/README.md) |
| 175 | UserDef5 | `072114` MFELL | `0` | not known (MCTAB slot is 0) | - | - | 14, then 2 (MFELL) | - | [175B-UserDef5](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/175B-UserDef5/README.md) |
| 176 | UserDef6 | `072114` MFELL | `0` | not known (MCTAB slot is 0) | - | - | 14, then 2 (MFELL) | - | [176B-UserDef6](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/176B-UserDef6/README.md) |
| 177 | UserDef7 | `072114` MFELL | `0` | not known (MCTAB slot is 0) | - | - | 14, then 2 (MFELL) | - | [177B-UserDef7](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/177B-UserDef7/README.md) |
| 200 | XMSGFunction | `007516` | `0` | XMSGY (S1) | `007516` | none | 14 (direct jump; next level not decoded here) | not found | [200B-XMSGFunction](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/200B-XMSGFunction/README.md) |
| 201 | HDLCfunction | `072114` MFELL | `102566` | XTLX (S2) | `102566` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `XTLX` [RP-P2-MONCALLS.NPL:1397](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | [201B-HDLCfunction](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/201B-HDLCfunction/README.md) |
| 202 | - | `072114` MFELL | `0` | not known (MCTAB slot is 0) | - | - | 14, then 2 (MFELL) | - | - |
| 203 | - | `072114` MFELL | `0` | not known (MCTAB slot is 0) | - | - | 14, then 2 (MFELL) | - | - |
| 204 | - | `072114` MFELL | `104554` | BRPNT (S2), DUBUF (XM) | `104554` | RPIT S3FS S3CP | 14, then 2 (MFELL) | `BRPNT` [RP-P2-MONCALLS.NPL:1965](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | - |
| 205 | - | `072114` MFELL | `105075` | DEBUG (S2) | `105075` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `DEBUGGER` [RP-P2-MONCALLS.NPL:2043](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | - |
| 206 | TerminationHandling | `072114` MFELL | `102265` | EDTRM (S2) | `102265` | RPIT S3FS S3CP | 14, then 2 (MFELL) | `EDTRM` [RP-P2-MONCALLS.NPL:1203](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | - |
| 207 | GetErrorInfo | `072114` MFELL | `102413` | RERRP (S2) | `102413` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `RERRP` [RP-P2-MONCALLS.NPL:1285](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | - |
| 210 | - | `072114` MFELL | `0` | not known (MCTAB slot is 0) | - | - | 14, then 2 (MFELL) | - | - |
| 211 | - | `072114` MFELL | `0` | not known (MCTAB slot is 0) | - | - | 14, then 2 (MFELL) | - | - |
| 212 | ReentrantSegment | `072114` MFELL | `0` | not known (MCTAB slot is 0) | - | - | 14, then 2 (MFELL) | - | - |
| 213 | GetDirUserIndexes | `072114` MFELL | `105012` | MUIDI (FS) | `105012` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [213B-GetDirUserIndexes](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/213B-GetDirUserIndexes/README.md) |
| 214 | GetUserName | `072114` MFELL | `105301` | GUSNA (FS) | `105301` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [214B-GetUserName](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/214B-GetUserName/README.md) |
| 215 | GetObjectEntry | `072114` MFELL | `104037` | DROBJ (FS) | `104037` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [215B-GetObjectEntry](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/215B-GetObjectEntry/README.md) |
| 216 | SetObjectEntry | `072114` MFELL | `104410` | DWOBJ (FS), IDHM2 (S2) | `104410` | MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [216B-SetObjectEntry](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/216B-SetObjectEntry/README.md) |
| 217 | GetAllFileIndexes | `072114` MFELL | `105432` | GUIOI (FS) | `105432` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [217B-GetAllFileIndexes](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/217B-GetAllFileIndexes/README.md) |
| 220 | DirectOpen | `072114` MFELL | `103026` | DOPEN (FS) | `103026` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [220B-DirectOpen](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/220B-DirectOpen/README.md) |
| 221 | CreateFile | `072114` MFELL | `105562` | CRALF (FS) | `105562` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [221B-CreateFile](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/221B-CreateFile/README.md) |
| 222 | GetAddressArea | `072114` MFELL | `051453` | RINDX (FS), GBGSZ (S1) | `051453` | MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 223 | - | `072114` MFELL | `0` | not known (MCTAB slot is 0) | - | - | 14, then 2 (MFELL) | - | - |
| 224 | - | `072114` MFELL | `0` | not known (MCTAB slot is 0) | - | - | 14, then 2 (MFELL) | - | - |
| 225 | - | `072114` MFELL | `0` | not known (MCTAB slot is 0) | - | - | 14, then 2 (MFELL) | - | - |
| 226 | - | `072114` MFELL | `0` | not known (MCTAB slot is 0) | - | - | 14, then 2 (MFELL) | - | - |
| 227 | SetEscLocalChars | `072114` MFELL | `047070` | LAOB3 (N5), MSDAE (S1) | `047070` | RPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 230 | GetEscLocalChars | `072114` MFELL | `047072` | MGDAE (S1), SERVE (S1) | `047072` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 231 | ExpandFile | `072114` MFELL | `105555` | EXPFI (FS) | `105555` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [231B-ExpandFile](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/231B-ExpandFile/README.md) |
| 232 | RenameFile | `072114` MFELL | `106060` | MRNFI (FS) | `106060` | RPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [232B-RenameFile](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/232B-RenameFile/README.md) |
| 233 | SetTemporaryFile | `072114` MFELL | `106052` | STEFI (FS) | `106052` | RPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [233B-SetTemporaryFile](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/233B-SetTemporaryFile/README.md) |
| 234 | SetPeripheralName | `072114` MFELL | `106055` | SPEFI (FS) | `106055` | RPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [234B-SetPeripheralName](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/234B-SetPeripheralName/README.md) |
| 235 | ScratchOpen | `072114` MFELL | `103031` | SCROP (FS), ENSTA (S2) | `103031` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [235B-ScratchOpen](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/235B-ScratchOpen/README.md) |
| 236 | SetPermanentOpen | `072114` MFELL | `103353` | SPERM (FS) | `103353` | RPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [236B-SetPermanentOpen](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/236B-SetPermanentOpen/README.md) |
| 237 | SetFileAccess | `072114` MFELL | `105552` | SFACC (FS) | `105552` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [237B-SetFileAccess](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/237B-SetFileAccess/README.md) |
| 240 | AppendSpooling | `072114` MFELL | `106307` | APSPF (FS) | `106307` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 241 | NewUser | `072114` MFELL | `106377` | SUSCN (FS) | `106377` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [241B-NewUser](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/241B-NewUser/README.md) |
| 242 | OldUser | `072114` MFELL | `106562` | RUSCN (FS) | `106562` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [242B-OldUser](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/242B-OldUser/README.md) |
| 243 | GetDirNameIndex | `072114` MFELL | `106734` | FDINA (FS), GPXRM (S2) | `106734` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [243B-GetDirNameIndex](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/243B-GetDirNameIndex/README.md) |
| 244 | GetDirEntry | `072114` MFELL | `107111` | GDIEN (FS) | `107111` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [244B-GetDirEntry](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/244B-GetDirEntry/README.md) |
| 245 | GetNameEntry | `072114` MFELL | `107114` | GNAEN (FS) | `107114` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [245B-GetNameEntry](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/245B-GetNameEntry/README.md) |
| 246 | ReserveDir | `072114` MFELL | `107401` | RESDI (FS) | `107401` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [246B-ReserveDir](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/246B-ReserveDir/README.md) |
| 247 | ReleaseDir | `072114` MFELL | `107403` | RELDI (FS) | `107403` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [247B-ReleaseDir](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/247B-ReleaseDir/README.md) |
| 250 | GetDefaultDir | `072114` MFELL | `106732` | FDFDI (FS) | `106732` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [250B-GetDefaultDir](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/250B-GetDefaultDir/README.md) |
| 251 | CopyPage | `072114` MFELL | `110050` | COPAG (FS), SWEHS (S2) | `110050` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [251B-CopyPage](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/251B-CopyPage/README.md) |
| 252 | BackupClose | `072114` MFELL | `103350` | BCLOS (FS) | `103350` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [252B-BackupClose](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/252B-BackupClose/README.md) |
| 253 | NewFileVersion | `072114` MFELL | `105560` | CRALN (FS) | `105560` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [253B-NewFileVersion](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/253B-NewFileVersion/README.md) |
| 254 | GetErrorDevice | `072114` MFELL | `102525` | GERDV (S2) | `102525` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `GERDV` [RP-P2-MONCALLS.NPL:1335](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | [254B-GetErrorDevice](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/254B-GetErrorDevice/README.md) |
| 255 | PIOCFunction | `072114` MFELL | `114120` | PIOCM (S2) | `114120` | RPIT S3FS S3CP | 14, then 2 (MFELL) | `PIOCM` [RP-P2-PIOC.NPL:39](../NPL-SOURCE/NPL/RP-P2-PIOC.NPL) | [255B-PIOCFunction](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/255B-PIOCFunction/README.md) |
| 256 | FullFileName | `072114` MFELL | `111015` | DEABF (FS) | `111015` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [256B-FullFileName](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/256B-FullFileName/README.md) |
| 257 | OpenFileInfo | `072114` MFELL | `111212` | FOPFN (FS), ALLRT (S2) | `111212` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [257B-OpenFileInfo](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/257B-OpenFileInfo/README.md) |
| 260 | UserControl | `072114` MFELL | `047120` | USCNT (S1) | `047120` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [260B-UserControl](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/260B-UserControl/README.md) |
| 261 | SystemControl | `072114` MFELL | `047125` | SYCNT (S1) | `047125` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 262 | GetSystemInfo | `072114` MFELL | `063022` | CPUST (FS) | `063022` | RPIT MPIT IPIT S3FS | 14, then 2 (MFELL) | not found | [262B-GetSystemInfo](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/262B-GetSystemInfo/README.md) |
| 263 | GetDeviceType | `072114` MFELL | `107104` | GDEVT (S2) | `107104` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `GDEVTY` [RP-P2-MONCALLS.NPL:2608](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | [263B-GetDeviceType](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/263B-GetDeviceType/README.md) |
| 264 | ND500ReadFile | `072114` MFELL | `026375` | 500RF (FS) | `026375` | 5PIT S3FS | 14, then 2 (MFELL) | not found | [264B-ND500ReadFile](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/264B-ND500ReadFile/README.md) |
| 265 | ND500WriteFile | `072114` MFELL | `026401` | 500WF (FS) | `026401` | 5PIT S3FS | 14, then 2 (MFELL) | not found | [265B-ND500WriteFile](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/265B-ND500WriteFile/README.md) |
| 266 | ND500MagTape | `072114` MFELL | `026351` | 500MT (FS) | `026351` | 5PIT S3FS | 14, then 2 (MFELL) | not found | [266B-ND500MagTape](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/266B-ND500MagTape/README.md) |
| 267 | TimeOut | `072114` MFELL | `040713` | TMOUT (S1) | `040713` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 270 | ReadDiskPage | `072114` MFELL | `107447` | RDPAG (FS) | `107447` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [270B-ReadDiskPage](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/270B-ReadDiskPage/README.md) |
| 271 | WriteDiskPage | `072114` MFELL | `107451` | WDPAG (FS) | `107451` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [271B-WriteDiskPage](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/271B-WriteDiskPage/README.md) |
| 272 | DeletePage | `072114` MFELL | `110472` | DELPG (FS) | `110472` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [272B-DeletePage](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/272B-DeletePage/README.md) |
| 273 | GetFileName | `072114` MFELL | `111013` | MGFIL (FS) | `111013` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [273B-GetFileName](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/273B-GetFileName/README.md) |
| 274 | GetFileIndexes | `072114` MFELL | `111210` | FOBJN (FS), MNLOG (S2) | `111210` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [274B-GetFileIndexes](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/274B-GetFileIndexes/README.md) |
| 275 | SetTerminalName | `072114` MFELL | `106043` | SETTF (FS), ECHOM (N5) | `106043` | RPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [275B-SetTerminalName](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/275B-SetTerminalName/README.md) |
| 276 | EnableLocal | `072114` MFELL | `110420` | ELOFU (S2) | `110420` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `ELOFU` [RP-P2-MONCALLS.NPL:2881](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | - |
| 277 | DisableLocal | `072114` MFELL | `110422` | DLOFU (S2) | `110422` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `DLOFU` [RP-P2-MONCALLS.NPL:2882](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | - |
| 300 | SetEscapeHandling | `072114` MFELL | `110471` | EUSEL (S2) | `110471` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `EUSEL` [RP-P2-MONCALLS.NPL:2908](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | - |
| 301 | StopEscapeHandling | `072114` MFELL | `110473` | DUSEL (S2) | `110473` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `DUSEL` [RP-P2-MONCALLS.NPL:2909](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | - |
| 302 | OnEscLocalFunction | `072114` MFELL | `110302` | ELON (S2) | `110302` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `ELON` [RP-P2-MONCALLS.NPL:2835](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | - |
| 303 | OffEscLocalFunction | `072114` MFELL | `110362` | ELOFF (S2) | `110362` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `ELOFF` [RP-P2-MONCALLS.NPL:2862](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | - |
| 304 | SendSIBASMessage | `072114` MFELL | `103675` | MAPSI (S2) | `103675` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `MAPSIB` [RP-P2-MONCALLS.NPL:1745](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | [304B-SendSIBASMessage](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/304B-SendSIBASMessage/README.md) |
| 305 | GetSIBASMessage | `072114` MFELL | `104221` | MSIBB (S2) | `104221` | RPIT S3FS S3CP | 14, then 2 (MFELL) | `MSIBB` [RP-P2-MONCALLS.NPL:1822](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | [305B-GetSIBASMessage](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/305B-GetSIBASMessage/README.md) |
| 306 | GetTerminalMode | `072114` MFELL | `046716` | GTMOD (S1) | `046716` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [306B-GetTerminalMode](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/306B-GetTerminalMode/README.md) |
| 307 | TerminalNoWait | `072114` MFELL | `044746` | TNOWA (S1) | `044746` | RPIT IPIT S3FS | 14, then 2 (MFELL) | not found | - |
| 310 | In8AndFlag | `071651` | `0` | M310 (B) -> IOB14 `071660` | `071651` | MPIT | 14, then 4 (IOB14) | `M310` [MP-P2-2.NPL:238](../NPL-SOURCE/NPL/MP-P2-2.NPL) (C) | - |
| 311 | WriteDirEntry | `072114` MFELL | `107106` | WDIEN (FS) | `107106` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [311B-WriteDirEntry](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/311B-WriteDirEntry/README.md) |
| 312 | CheckMonCall | `072114` MFELL | `032600` | MOINF (S1) | `032600` | RPIT MPIT 5PIT S3FS S3CP | 14, then 2 (MFELL) | not found | [312B-CheckMonCall](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/312B-CheckMonCall/README.md) |
| 313 | InBufferState | `072114` MFELL | `110543` | IBRSI (S2) | `110543` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `IBRSIZ` [RP-P2-MONCALLS.NPL:2941](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | [313B-InBufferState](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/313B-InBufferState/README.md) |
| 314 | DefaultRemoteSystem | `072114` MFELL | `111501` | SDRUS (FS) | `111501` | RPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [314B-DefaultRemoteSystem](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/314B-DefaultRemoteSystem/README.md) |
| 315 | LAMUFunction | `072114` MFELL | `064224` | GETSY (N5), MLAMU (S1) | `064224` | RPIT MPIT IPIT S3FS | 14, then 2 (MFELL) | not found | [315B-LAMUFunction](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/315B-LAMUFunction/README.md) |
| 316 | SetRemoteAccess | `072114` MFELL | `027530` | SLRMO (FS) | `027530` | 5PIT S3FS | 14, then 2 (MFELL) | not found | [316B-SetRemoteAccess](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/316B-SetRemoteAccess/README.md) |
| 317 | ExecuteCommand | `072114` MFELL | `050701` | UECOM (S1) | `050701` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [317B-ExecuteCommand](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/317B-ExecuteCommand/README.md) |
| 320 | UELogin | `072114` MFELL | `050726` | UELOG (S1) | `050726` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [320B-UELogin](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/320B-UELogin/README.md) |
| 321 | UEAdministrator | `072114` MFELL | `065453` | UEADM (S1) | `065453` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [321B-UEAdministrator](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/321B-UEAdministrator/README.md) |
| 322 | GetSegmentNo | `072114` MFELL | `041424` | GSGNO (S1), SP09J (S2) | `041424` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | `SP09J` [IP-P2-SEGADM.NPL:1693](../NPL-SOURCE/NPL/IP-P2-SEGADM.NPL) | [322B-GetSegmentNo](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/322B-GetSegmentNo/README.md) |
| 323 | SegmentOverlay | `072114` MFELL | `071066` | SPLRE (S2) | `071066` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | `SPLRE` [RP-P2-SEGADM.NPL:874](../NPL-SOURCE/NPL/RP-P2-SEGADM.NPL) | - |
| 324 | OctobusFunction | `072114` MFELL | `0` | not known (MCTAB slot is 0) | - | - | 14, then 2 (MFELL) | - | [324B-OctobusFunction](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/324B-OctobusFunction/README.md) |
| 325 | BatchModeEcho | `072114` MFELL | `051476` | MBECH (S1) | `051476` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 326 | LogInStart | `072114` MFELL | `106465` | MLOGI (S2) | `106465` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `MLOGIN` [RP-P2-MONCALLS.NPL:2415](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | - |
| 327 | FileSystemFunction | `072114` MFELL | `111563` | MFFSC (FS) | `111563` | RPIT S3FS | 14, then 2 (MFELL) | not found | [327B-FileSystemFunction](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/327B-FileSystemFunction/README.md) |
| 330 | TerminalStatus | `072114` MFELL | `122606` | TRTER (S1), P67R1 (S2) | `122606` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `P67R1` [MP-P2-PERF-CODE.NPL:1977](../NPL-SOURCE/NPL/MP-P2-PERF-CODE.NPL) | - |
| 331 | DiskMirroring | `072114` MFELL | `132567` | MSYSU (S2) | `132567` | RPIT S3FS | 14, then 2 (MFELL) | `MSYSU` [RP-P2-MSYSU.NPL:16](../NPL-SOURCE/NPL/RP-P2-MSYSU.NPL) | [331B-DiskMirroring](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/331B-DiskMirroring/README.md) |
| 332 | TerminalLineInfo | `072114` MFELL | `106715` | TREPP (S2) | `106715` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `TREPP` [RP-P2-MONCALLS.NPL:2529](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | - |
| 333 | DMAFunction | `072114` MFELL | `110770` | UDMA (S2) | `110770` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `UDMA` [RP-P2-MONCALLS.NPL:3041](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | [333B-DMAFunction](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/333B-DMAFunction/README.md) |
| 334 | GetErrorMessage | `072114` MFELL | `107273` | GETXM (S2) | `107273` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `GETXM` [RP-P2-MONCALLS.NPL:2663](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | [334B-GetErrorMessage](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/334B-GetErrorMessage/README.md) |
| 335 | TransferData | `072114` MFELL | `110066` | DOPEN (N5), SCROP (N5), OPEN (N5), EXABS (S2) | `110066` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `EXABS` [RP-P2-MONCALLS.NPL:2789](../NPL-SOURCE/NPL/RP-P2-MONCALLS.NPL) | - |
| 336 | Terminal | `072114` MFELL | `051745` | IOMTY (S1) | `051745` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [336B-Terminal](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/336B-Terminal/README.md) |
| 337 | ChangeSegment | `072114` MFELL | `067043` | SPCHG (S2), MTG14 (S2) | `067043` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | `SPCHG` [RP-P2-SEGADM.NPL:223](../NPL-SOURCE/NPL/RP-P2-SEGADM.NPL) | - |
| 340 | ReadSystemRecord | `072114` MFELL | `037745` | RSREC (S1) | `037745` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 341 | SegmentFunction | `072114` MFELL | `066463` | SGMTY (S2) | `066463` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | `SGMTY` [RP-P2-SEGADM.NPL:91](../NPL-SOURCE/NPL/RP-P2-SEGADM.NPL) | - |
| 342 | UELAMUFunction | `072114` MFELL | `123534` | MNADP (S2) | `123534` | RPIT MPIT S3FS | 14, then 2 (MFELL) | `MNADP` [RP-P2-MON-ADP.NPL:59](../NPL-SOURCE/NPL/RP-P2-MON-ADP.NPL) | - |
| 343 | Configuration | `072114` MFELL | `125205` | MNCFG (S2) | `125205` | RPIT MPIT S3FS | 14, then 2 (MFELL) | `MNCFG` [RP-P2-CONFG.NPL:220](../NPL-SOURCE/NPL/RP-P2-CONFG.NPL) | - |
| 344 | Performance | `072114` MFELL | `116417` | MOPER (S2) | `116417` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | `MOPERFORMANCE` [MP-P2-PERF-CODE.NPL:685](../NPL-SOURCE/NPL/MP-P2-PERF-CODE.NPL) | - |
| 345 | MTAFunction | `072114` MFELL | `064636` | MTSTA (S2) | `064636` | RPIT MPIT IPIT S3FS | 14, then 2 (MFELL) | `MTSTART` [MP-P2-TERM-DRIV.NPL:2151](../NPL-SOURCE/NPL/MP-P2-TERM-DRIV.NPL) | [345B-MTAFunction](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/345B-MTAFunction/README.md) |
| 346 | - | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 347 | NucleusFunction | `072114` MFELL | `047072` | MGDAE (S1), SERVE (S1) | `047072` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | [347B-GetEscLocalChars](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/347B-GetEscLocalChars/README.md) |
| 350 | ReadWriteSegment | `072114` MFELL | `047205` | RWLSG (S1) | `047205` | RPIT MPIT IPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 351 | OpenFileByIndex | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 352 | EventSystem | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 353 | - | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 354 | - | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 355 | - | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 356 | - | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 357 | - | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 360 | - | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 361 | - | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 362 | - | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 363 | - | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 364 | - | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 365 | - | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 366 | - | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 367 | - | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 370 | - | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 371 | - | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 372 | - | `072163` MONERR (A) | `0` | MONERR - illegal call (A) | `072163` | MPIT | 14 (then abort) | `MONERR` [MP-P2-2.NPL:361](../NPL-SOURCE/NPL/MP-P2-2.NPL) | - |
| 373 | - | `071653` | `047337` | M373 (B) -> IOB14 `071660` | `071653` | MPIT | 14, then 4 (IOB14) | `M373` [MP-P2-2.NPL:239](../NPL-SOURCE/NPL/MP-P2-2.NPL) (C) | - |
| 374 | - | `072114` MFELL | `107434` | 500RD (FS) | `107434` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 375 | - | `072114` MFELL | `107436` | 500WD (FS) | `107436` | RPIT MPIT S3FS S3CP | 14, then 2 (MFELL) | not found | - |
| 376 | - | `071655` | `032340` | M376 (B) -> IOB14 `071660` | `071655` | MPIT | 14, then 4 (IOB14) | `M376` [MP-P2-2.NPL:240](../NPL-SOURCE/NPL/MP-P2-2.NPL) (C) | - |
| 377 | - | `071657` | `032347` | M377 (B) -> IOB14 `071660` | `071657` | MPIT | 14, then 4 (IOB14) | `M377` [MP-P2-2.NPL:241](../NPL-SOURCE/NPL/MP-P2-2.NPL) (C) | - |
| 400 | ErrorReturn | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | - |
| 401 | DisAssemble | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | - |
| 402 | GetInputFlags | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | - |
| 403 | SetOutputFlags | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | - |
| 404 | FixIOArea | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | - |
| 405 | SwitchUserBreak | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [405B-SwitchUserBreak](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/405B-SwitchUserBreak/README.md) |
| 406 | AccessRTCommon | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | - |
| 407 | GetStopInfo | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | - |
| 410 | FixInMemory | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [410B-FixInMemory](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/410B-FixInMemory/README.md) |
| 411 | MemoryUnfix | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [411B-MemoryUnfix](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/411B-MemoryUnfix/README.md) |
| 412 | FileAsSegment | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [412B-FileAsSegment](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/412B-FileAsSegment/README.md) |
| 413 | FileNotAsSegment | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [413B-FileNotAsSegment](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/413B-FileNotAsSegment/README.md) |
| 414 | BCNAFCAMAC | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | - |
| 415 | BCNAF1CAMAC | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | - |
| 416 | SaveND500Segment | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [416B-SaveND500Segment](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/416B-SaveND500Segment/README.md) |
| 417 | MaxPagesInMemory | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [417B-MaxPagesInMemory](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/417B-MaxPagesInMemory/README.md) |
| 420 | GetUserRegisters | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [420B-GetUserRegisters](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/420B-GetUserRegisters/README.md) |
| 421 | GetActiveSegment | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | - |
| 422 | GetScratchSegment | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [422B-GetScratchSegment](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/422B-GetScratchSegment/README.md) |
| 423 | CopyCapability | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [423B-CopyCapability](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/423B-CopyCapability/README.md) |
| 424 | ClearCapability | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | - |
| 425 | SetProcessName | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [425B-SetProcessName](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/425B-SetProcessName/README.md) |
| 426 | GetProcessNo | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [426B-GetProcessNo](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/426B-GetProcessNo/README.md) |
| 427 | GetOwnProcessInfo | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [427B-GetOwnProcessInfo](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/427B-GetOwnProcessInfo/README.md) |
| 430 | TranslateAddress | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | - |
| 431 | AwaitTransfer | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | - |
| 432 | SIBASFunction | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [432B-SIBASFunction](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/432B-SIBASFunction/README.md) |
| 435 | ForceTrap | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | - |
| 436 | SetND500Param | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [436B-SetND500Param](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/436B-SetND500Param/README.md) |
| 437 | GetND500Param | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [437B-GetND500Param](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/437B-GetND500Param/README.md) |
| 440 | Attach500Segment | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | - |
| 441 | PlaceSegment | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | - |
| 500 | StartProcess | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [500B-StartProcess](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/500B-StartProcess/README.md) |
| 501 | StopProcess | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [501B-StopProcess](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/501B-StopProcess/README.md) |
| 502 | SwitchProcess | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | - |
| 503 | InputString | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [503B-InputString](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/503B-InputString/README.md) |
| 504 | OutputString | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [504B-OutputString](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/504B-OutputString/README.md) |
| 505 | GetTrapReason | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [505B-GetTrapReason](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/505B-GetTrapReason/README.md) |
| 506 | AnswerSIBAS | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [506B-AnswerSIBAS](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/506B-AnswerSIBAS/README.md) |
| 507 | SetProcessPriority | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | - |
| 510 | CallSwapper | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [510B-CallSwapper](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/510B-CallSwapper/README.md) |
| 511 | DVIO | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [511B-DVIO](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/511B-DVIO/README.md) |
| 512 | XMSGCallA | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [512B-XMSGCallA](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/512B-XMSGCallA/README.md) |
| 513 | XMSGCallB | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [513B-XMSGCallB](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/513B-XMSGCallB/README.md) |
| 514 | ND500TimeOut | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [514B-ND500TimeOut](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/514B-ND500TimeOut/README.md) |
| 515 | MultipleDataTransfer | not in GOTAB (D) | not in MCTAB (D) | not known | not known | not known | not known | - | [515B-MultipleDataTransfer](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/515B-MultipleDataTransfer/README.md) |

## What contradicts other documents

Each line below was checked against the L07 bytes read for this file.

- [23-MON-CALL-DISPATCH-DEVELOPER-GUIDE.md](23-MON-CALL-DISPATCH-DEVELOPER-GUIDE.md) line 455 says
  `GOTAB(310B) = XMSGY`. The bytes say `GOTAB[310]` = `071651`, a stub to `IOB14` (the source calls it
  `M310`), and `XMSGY` (`007516`) is in slot **200**.
- Same file, line 456, and the flowchart at line 324: a `MFELL` slot is shown as "illegal / undefined,
  level 14 -> abort". `MFELL` is the normal route for 224 calls: it hands the call to level 2 and
  `MCTAB`. Illegal calls go to `MONERR` (`072163`).
- Same file, lines 287-291: the slot labels are one too low. `071254` is slot 21 (not 20), holding
  `071637` (`M21`); `071260` is slot 25, not 24 (slot 24 holds `071645`, `M24`).
- Same file, lines 462-465 and line 805: calls 300, 347 and 350 "exceed 255, so they cannot be plain
  `GOTAB` indices". `377` octal is 255 decimal, so 300-377 are ordinary `GOTAB` slots. In L07 slots
  300, 347 and 350 are `MFELL`, and `MCTAB[347]` = `047072` (`MGDAE`).
- [14-MONITOR-KERNEL-MONCALLS.md](14-MONITOR-KERNEL-MONCALLS.md) lines 333-340 and 1443-1450: `MFELL`
  = "Illegal", `M1`/`M2` = "Read file"/"Write file", `M21`-`M24` = "File operation", `M63` = "Create
  segment". The bytes show `M1`, `M2`, `M21`-`M24`, `M63` are stubs to level 4 (`IOB14`), and the
  manual names are InByte, OutByte, InUpTo8Bytes, OutUpTo8Bytes, In8Bytes, Out8Bytes, In4x2Bytes.
  The same lists leave out the 20 `MONERR` slots.
- The `sintran-carving` skill (outside this repository) gives "`MCTAB`: `MON 200B -> XMSG 007516B`"
  as a check slot. `MCTAB[200]` is `0`; `007516` is `GOTAB[200]`.
- [410B-FixInMemory/README.md](../../tools/sintran-segment-carver/versions/L-VSX-500/re/mon-analysis/410B-FixInMemory/README.md)
  lines 25 and 49 read "GOTAB[410]" out of `SINTRAN-DATA_commoncode` at `071643`. That is not the
  `GOTAB` (the real one is in `026-S3IMPIT`), and no number above 377 can index it (mask `000377`).

## What is not known

- **The 18 `MFELL` calls with `MCTAB[n]` = 0** (37, 145, 155, 165, 166, 175, 176, 177, 202, 203,
  210, 211, 212, 223, 224, 225, 226, 324): what `CALLP` does with an empty slot was not decoded, so their outcome is not
  known.
- **The 46 calls numbered 400 and up**: they do not pass through `GOTAB` or `MCTAB`. Their dispatch
  inside the ND-500 monitor was not read for this file.
- **MON 60 (`N500M`, `030416`)** is resolved here only as far as `MCTAB`. It has its own sub-function
  dispatch; that second table was not read for this file.
- **Which segment and page table each `MCTAB` handler runs in.** The address is known; the segment is
  not, because many carved segments use the same addresses. `CALLP` (`032201`), which picks the
  page table and calls the handler, was not decoded here.
- **The level after `CALLP`.** Level 2 is where `MFELL` sends the call; whether a handler then moves
  to another level was not checked.
- **What `XMSGY` does next** (it is entered by a direct jump on level 14).
- **The `MCTAB` words in fast and `MONERR` slots** (10 of them are non-zero, for example
  `MCTAB[1]` = `026576` `YFGET`): the level-14 path does not read them; what else reads them was
  not checked.
- **147 handlers have no matching NPL label** in the source tree (that source is another revision and
  does not hold every segment).
