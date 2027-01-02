# How a swapper message reaches the swapper: SWMESS and 5ACTSWAPPER

The resident ND-500 driver in the ND-100 hands work to the ND-500 swapper with two fields: the reason (`SWPST`) and the address of the message of the process that asks (`HSWPI`). This page follows that step for the function `MSWIN` (5), and shows what the driver does
not do: it never copies the body of the message, and it never fills in the function code. Both are set before, by the system monitor `030-S3SM5`; see
[CARVE-S3SM5-MSWIN-STAMP-AND-FILL-2026-07-21.md](CARVE-S3SM5-MSWIN-STAMP-AND-FILL-2026-07-21.md).

**Where it comes from.** NPL source `MP-P2-N500.NPL`, `RP-P2-N500.NPL`, `CC-P2-N500.NPL`, `XC-P2-N500.NPL` (`SINTRAN/NPL-SOURCE/NPL/`), the build listing `SINTRAN/NPL-SOURCE/s3vs-4.symb`, and the L07 symbol lists. Line numbers below are in `MP-P2-N500.NPL` unless another file is
named. `[V]` = read at the place given, `[I]` = inferred.

---

## 1. Two different fields that both hold 5

| Symbol | Value | Where | What |
|---|---|---|---|
| `3SWMESS` | 5 | `N500-SYMBOLS.SYMB.TXT:4595` | value of `MICFU` (word 6 of the message) that selects the handler `SWMESS` |
| `SWFUN` | word 7 | `:4986` | the swap function in the message |
| `MSWIN` | 5 | `:5680` | one value of `SWFUN` |
| `SWPST` | word 103B | `:3574` | the reason, in the swapper's own message `SWMSG` |

`MICFU=3SWMESS=5` and `SWFUN=MSWIN=5` are not the same 5. `[V]`

## 2. From the message to SWMESS `[V]`

- `:360` `N500C: X:=X.MESSBUFF=:5MMESSAGE`: the message that arrives is the process's `MESSBUFF`.
- `:388-390` the jump is on the message's `MICFU`.
- `:393-395` `N5XXC: A GOSW ... FAR MILLFU, SWMESS, EXAMD, DEPMD % 04-07`: entry 5 is `SWMESS`.
- `:428-430` `SWMESS` reads `SWFUN`:

| `SWFUN` | Lines | What happens |
|---|---|---|
| `MSWSTART` (7) | 431-463 | start the swapper |
| `MSWSWAIT` (20 = 24B) | 464-508 | restart and wait |
| every other value, `MSWIN` too | 509-511 | `*IOF ; CALL 5ACTSWAPPER ; GO TRACO` |

## 3. 5ACTSWAPPER passes on the reason and the address `[V]`

`5ACTSWAPPER` is at 144762B, lines 2857-2887:

| Line | What it does |
|---|---|
| 2857-2861 | makes a word address in shared memory of the message address (`A:=5MBBANK; CNVWADR; AD=:CMSGTOSW`) |
| 2862-2864 | goes on only when the swapper is free (`PSWWAIT`) |
| 2866 | `SWMSG.HSWPI` := address of the message |
| 2867 | `SWMSG.SWPFU` := `SWACTIVE` |
| 2875-2877 | when the message's `MICFU` is `3SWMESS`, take its `SWFUN` as reason; otherwise (2879) the trap number |
| 2883 | `SWMSG.SWPST` := the reason ("Save reason for activating swapper") |
| 2884-2887 | `NUMPA:=6`, `FUNCV:=0`, `KFLIP:=0`, `MICFU:=3MONCO`, then `CALL MCCO` restarts the swapper |

The 15 words of the body are not copied. The swapper fetches them itself from the address in `HSWPI`, with `RIOM`, into its buffer at 0x080240BC (`swapper/swapper-k01-handlers.md` section 5, function 5: entry 0x0800836C, worker 1000077534). If that memory is
zero, the swapper works on zeros `[I]`.

## 4. The resident code never writes these fields `[V]`

- `SWFUN` is only read (`*SWFUN@3 LDATX`): `:430`, `:973`, `:2877`; in the build listing `s3vs-4.symb` lines 58736, 59279, 61183 and 87532. There is no store in any `*.NPL` file.
- `MICFU` is written only with `3MONCO`, `3START`, `3TRACO`, `3RMED`, `3RMICV`, `3WMONCO` and `3RPREG`. `3SWMESS` is only tested: `:381`, `:972`, `:2876`, `RP-P2-N500.NPL:369`.

The source of `030-S3SM5` is not in this repository, so these searches do not cover it. That segment is where the two fields and the body are written.

## 5. Two paths that are not MSWIN `[V]`

- **MON 510B** (`SWMC`, `:2047-2051`) sets `TRAPN` in the message and not `SWFUN`, and does not set `MICFU` to `3SWMESS`. It takes the trap-number leg of `5ACTSWAPPER`.
- **No more work** (`EMPTY`, `:1060-1065`): when the swap queue is empty SINTRAN writes zero in `HSWPI` and the word after, and does not restart the swapper; it stays in `PSWWAIT`. So SINTRAN itself never hands over "reason 5" with no message behind it.

## 6. Not known

- Which fields a correct body for `MSWIN` must hold (segment number, descriptor and so on).
