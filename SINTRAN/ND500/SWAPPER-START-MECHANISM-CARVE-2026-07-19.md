# How the ND-500 swapper is loaded and started

The swapper is an ordinary ND-500 program. SINTRAN III L loads it from disc into memory and starts it with a message, on the ND-500 and on the ND-5000 alike. This page gives the steps, and the calls that look like a start of the swapper but are not.

**Where it comes from.** The system monitor `030-S3SM5` (`tools/sintran-segment-carver/versions/L-VSX-500/re/030-S3SM5.dis`), NPL source `MP-P2-N500.NPL`, and the symbols in `SINTRAN/NPL-SOURCE/SYMBOLS/L07/N500-SYMBOLS.SYMB.TXT`. Addresses are octal. `[V]` = read at the place given. The NPL source is of another revision
than the L07 code, so its addresses are not L07 addresses.

---

## 1. Loading `[V]`

| Step | Where |
|---|---|
| `LOAD-SWAPPER` = MON 60B function 7B, `SWLOD` -> `LDSWA` | `143551`-`143621` (`N500-SYMBOLS.SYMB.TXT:5096`) |
| already loaded? bit 3 of the done mask | `143564 BSKP ZRO 30 DA` |
| `PLSWA` | `144212` |
| open the file (MON 50B) | `144014` |
| for each part: MON 131B (ABSTR), a disc transfer straight to memory | loop `143647` -> `144117`, call at `144155` |
| memory pages from MON 61B (FIXC5) | `144676`, `144730` |

There is no IOX and no message to the ND-500 in this path. That is why the swapper in memory is the same, byte for byte, as its file (`swapper/SWAPPER-K01.PSEG`, 38161 bytes).

`> Loading Control Store` and `> Loading Swapper` are two steps (0 and 3) of one start-up routine, `500IN` at `075150`. Each has its own bit in the done mask; all done is `217B`. So both texts are printed on the same machine. The first is the microprogram of the CPU, the second is this program.

`LDSWA` does not look at the CPU type. Other steps do: `(CPUAVAILABLE & 7) == 3` means ND-5000 (`SAMSON`), for example at `052235`, where an ND-5000 goes to `153154` and a classic ND-500 to `052313`.

## 2. Starting `[V]`

`START-SWAPPER` = MON 60B function 54B, `STSWP` -> `RUNSW` (`163621`, `N500-SYMBOLS.SYMB.TXT:4708`) -> a message with swap function `MSWSTART` (7). The driver handles it in `SWMESS`, `MP-P2-N500.NPL:428-459`:

- `133642 IF A=MSWSTART THEN`
- `133661 3START; *MICFU@3 STATX`: `MICFU` := 23B
- `133663 5SWPROC; *SENDE@3 STATX; 5RECE@3 STATX`: sender and receiver are the swapper process
- `133671 A:=300; *AAX 5PRIO... STATX`: priority 300
- `133674 CPUNO ...`: the CPU number
- `133742 SWME1: CALL XACTRDY; CALL LOWACT500`: activate the ND-500

On the 3022, `ACT50` (`MP-P2-N500.NPL:3086-3092`) then writes the message address and the control register, and the microcode fetches the message and starts the process. On an ND-5000 it is a write of `X5ACT`.

On the classic ND-500 the registers of the swapper, P among them, are sent before in a message with MICFU 21B (`3WREG`). The B30 microcode of the ND-5800 has no function 21B (`MSG_ILLEG`) and takes the registers from the context block in memory; see
[CARVE-SWAPPER-CONTEXT-BLOCK-BUILDER-2026-07-20.md](CARVE-SWAPPER-CONTEXT-BLOCK-BUILDER-2026-07-20.md).

## 3. The swapper as a process `[V]`

- It is process 0, `5SWPROC`, with the name `5SWAP` (`MP-P2-N500.NPL:447 IF X:="5SWAP"=CURPROG THEN`).
- Priority 300 (`:439`), not time-sliced (`:445 X.PSTAT BZERO SLICE`).
- Its message is at `5SWPROC*55MESSIZE + SWMSG` (`:3015`, `:3030`). `55MESSIZE` = 200B words (`N500-SYMBOLS.SYMB.TXT:277`).

## 4. What is not a start of the swapper `[V]`

- **MON 510B** `SWMC` (`142153B`) puts a code in the message and calls `5ACTSWAPPER`: it gives work to a swapper that already runs.
- **MON 60B function 76B** `ITOSWP` copies a message body to the swapper's buffer.
- **MICFU 22B** `P0START` (`MP-P2-N500.NPL:618-627`) puts the **watchdog** message in the queue and activates the ND-500 again.

## 5. For an emulator

- The swapper is run by the ND-500 CPU like any other program; nothing special has to stand in for it.
- On a classic ND-500 the whole register block of message 21B must be used at the start, not only P.
- The microcode version and the CPU model that SINTRAN asks for must be those of the loaded control store; otherwise it says "Wrong microprogram" (`EWRON = 002203B`, [CARVE-ANSWER-OCTOBUS-WRONG-MICROPROGRAM-2026-07-19.md](../ND5000/CARVE-ANSWER-OCTOBUS-WRONG-MICROPROGRAM-2026-07-19.md)).

What happens after the start: [ND500-D4-RUN-BLOCKER-FINDING-2026-07-19.md](ND500-D4-RUN-BLOCKER-FINDING-2026-07-19.md) and [swapper/swapper-k01-deep-analysis.md](swapper/swapper-k01-deep-analysis.md).
