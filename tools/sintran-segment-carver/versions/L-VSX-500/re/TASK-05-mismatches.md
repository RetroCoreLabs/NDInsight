# Where monitor-call code lives in SINTRAN L07, and wrong assumptions about it

Common assumptions about 31 little-known monitor calls, each with what the bytes, the source or the manual say.
The parameter contracts are in [TASK-05-results.md](TASK-05-results.md). All MON numbers are octal; addresses
written 0o or with no mark are octal too. NPL = the source in `SINTRAN/NPL-SOURCE/NPL/`, a different revision of SINTRAN.

## A. Where the code lives

| # | Assumption | What is there | Evidence |
|---|----------------------------|---------|----------|
| A1 | The MON dispatch and `GOTAB` are in `116-S3SERWD.bin`, base 0x600, `GOTAB` at octal 071233 | **Wrong.** `116-S3SERWD.bin` is watchdog / error-message **data**, not code. Octal 071233 there is the ASCII string `"...ctobus Message Device input queue"`, not a jump table. The real `GOTAB` is at 071233 in the PIT image `017-S3SMPIT` / `026-S3IMPIT`, and the monitor-call table is `MCTAB` (section G). | 63% of `116-S3SERWD` words are printable ASCII; control-flow density <2% per 1KW (real code = 15-30%). |
| A2 | These handlers are in no carved `.bin`, so they must be read from a running machine | **Mostly wrong.** Most can be read **from disk**: find which carved segment overlays the address (the PIT-overlay model). | ND-500 handlers resolved to `S3MPIT` (`026-S3IMPIT.bin`); ND-100 304/313 to `S3RPIT` (`025-S3IRPIT.bin`); described in `EXTRACTING-RESIDENT-CODE.md` 7.6/7.7. |
| A3 | The NPL source matches this L image | **Wrong revision.** Symbol addresses differ from the NPL address column by a uniform offset (ND-500 block +0o200, DEBUGGER/BRPNT block +0o101). Behaviour matches, exact bytes do not. | e.g. `DVIO`=0o141027 (L07) vs 0o140627 (NPL); `GERRC`=0o141633 vs 0o141433. |
| A4 | One symbol has one address: `OSIZE=111254`, `MAGTP=114707`, `GTYPR=107550`, `REABT=112250` (SYMBOL-1-LIST) | **Two contexts.** Several symbols exist twice (a resident copy and an overlay copy). The real bodies: `OSIZE=044231` (resident common), `MAGTP=026354` and `GTYPR=113312` (in `006-S3FS.bin`). The 45/304/313 addresses are in **SYMBOL-2-LIST**, not SYMBOL-1-LIST. | `MCTAB[67B]` = 044231, `MCTAB[144B]` = 026354. |

## B. Call names

| # | Name sometimes given | Correct | Evidence |

## B. Wrong call identities / names

| # | Friend's label | Correct | Evidence |
|---|----------------|---------|----------|
| B1 | 304 = **Performance** (from the manual's alphabetical table) | 304B = **SendSIBASMessage** (`MAPS1B`/`MAPSIB`). Performance is **344B** (`PERF0`/`MOPERFORMANCE`). The manual's "Performance 304B" row is an OCR/table error. | numeric internal-use table + handler `MAPSIB` @`RP-P2-MONCALLS.NPL:1745`. |
| B2 | 505 = **GetTrapReason** | Source name is **GERRC = "get error code"** (used after a programmed trap). The behaviour matches (it returns the trap error code), so the manual name is not wrong in effect - just not the internal name. | `MP-P2-N500.NPL:1933` header "GET ERROR CODE". |
| B3 | 510 = "switch context" | 510B = **CallSwapper** (`SWMC` = "monitor call to the swapper"), NOT switch-context. | header `MP-P2-N500.NPL:2042`; body `CALL 5ACTSWAPPER`. |
| B4 | 512 = "XMSG for ND-500", 513 = "used by convert-domain-a03" (two different things) | 512B/513B are **A5XMSG/B5XMSG - ONE shared handler body**, no branch on the MON number. A-vs-B is a caller-side buffer-passing convention (B carries a data buffer). | single `SUBR A5XMSG,B5XMSG`; both labels on one instruction; byte-verified in `S3MPIT` (shared entry 0o142253). |
| B5 | 511 = "DVIO, combines DVINST 503 / DVOUTS 504" | **Right**: the L handler shares its output body with NOUTSTR(504) and its input body with NINSTR(503). | `S3MPIT` disasm of DVIO @0o141027. |

## C. Behaviour

| # | Assumption | What it does | Evidence |
|---|--------------------------|---------|----------|
| C1 | MON 327 (FSMTY) **function 2 = number of bytes in the command buffer** | **Wrong.** Func 2 returns the **block size of an open file, in WORDS**. | manual FSMTY table + decoded `006-S3FS.bin` handler. |
| C2 | MON 75 (REABT) works for **file 0** (command buffer) | **Uncertain / likely no.** No static file-0 special-case found; manual restricts to sequential mass-storage files. | not checked on a running system. |

## D. Assumptions that are right

| # | Assumption | Evidence |
|---|---------------------|--------|
| D1 | MON 45 as an ND-500 call (GTYPR) works like **MON 327 function 4** | FSMTY func 4 is serviced by `GTYPR`. |
| D2 | MON 120 (WFILE) block=0/bytes=0 is a **seek** | It seeks, but to **block boundaries only**, and to **any** block (not just 0). Arbitrary byte offsets need MON 74. |
| D3 | 511/512/513 are ND-500 calls, not directly coded in the ND-100 listing | They are ND-500 level-12 handlers, in the `S3MPIT` overlay (not the flat ND-100 image). |

## E. Not resolved

| # | Call | What is known |
|---|------|---------|
| E1 | 15B | Undocumented in the manual. Worker `MCTAB[15B]` = `SETUP` 103417 (`006-S3FS`). Its purpose is not known. |
| E2 | 42B | Undocumented in the manual. Worker `MCTAB[42B]` = `OLDOP` 103037 (`006-S3FS`). Whether it was carried over from TSS cannot be read from source. |
| E3 | 51B | "SINTRAN version of DBRK". Worker `MCTAB[51B]` = `GBRKD` 014263, below the load base of `003-S3CP`; which image holds the body is not settled. (`VDMAC` is a false match - a HW-interrupt routine.) |
| E4 | All ND-500 calls in S3SM5 (400B-440B) | The call table in `030-S3SM5` starts at word `040041B`, not at byte `0x60`. With the wrong start every call gets the worker of the call 17B higher (410B gets `MO427`, 413B gets `MO432`), and 425/426/427B look empty. They are not: `MO425` = 135154B, `MO426` = 135235B, `MO427` = 135341B. |
| E5 | 410B, routine-map offset 0xBAE1 | **Defective slot** - the raw vector value 0xBAE1 lands 4 bytes inside an ASCII error string; true code entry is +5 at 0xBAE6 (confidence MEDIUM-HIGH). |

## G. The dispatch tables: GOTAB and MCTAB

Read from the bytes. The full path is in `SINTRAN/CARVING-HANDOFF.md` section 3a.

1. **`GOTAB` (071233B) is the level-14 fast-path table**, in the PIT image `017-S3SMPIT` / `026-S3IMPIT`. It is indexed
   directly by the MON number. 224 of its 256 words are `MFELL` 072114B; the other 32 are fast handlers
   (`GOTAB[1]` = 071633, `[2]` = 071635, `[200B]` = 007516, `[310B]` = 071651). `GOTAB[13B]`, `[14B]`, `[15B]`, `[42B]`,
   `[45B]` and `[51B]` are all `MFELL`.
2. **`MCTAB` (005620B) is the monitor-call table**, in `044-S3IDPIT`, one word per MON number. `MFELL` switches to the
   monitor level, and the worker is `MCTAB[N]`: `[13B]` = 044120, `[14B]` = 044125, `[15B]` = 103417, `[42B]` = 103037,
   `[45B]` = 002235, `[51B]` = 014263, `[304B]` = 103675, `[313B]` = 110543, `[327B]` = 111563.
3. **The words at 071233B in `resident/SINTRAN-DATA_commoncode.bin` are not `GOTAB`**: word 0 is 000000 and word 1 is
   120303B. They look like a table (`[13B]` = 120454, `[15B]` = 120501, `[45B]` = 121075, `[51B]` = 121147) and lead to a
   regular block at 120303B-122506B in `025-S3IRPIT.bin`. That block does not serve these monitor calls.
