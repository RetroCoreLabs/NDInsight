# Who writes the ND-500 swap file?

Three places in SINTRAN III L that could write the first contents of the ND-500 swap file, and what the code shows: none of them does so by itself. Every disc transfer to and from the swap file is asked for by the swapper, which also says if it is a read or a write.

**Where it comes from.** The system monitor `030-S3SM5` (`tools/sintran-segment-carver/versions/L-VSX-500/re/030-S3SM5.dis`) and NPL source `MP-P2-N500.NPL`. `[V]` = read at the place given. Addresses are octal.

---

## 1. `DEFINE-SWAP-FILE` only opens and closes the file `[V]`

`FUNCS[046] = SWFDE @ 156207`. Its monitor calls:

```
156241  MON 50   OpenFile
156333  MON 43   CloseFile
```

There is no `RFILE` and no `WFILE`. The command checks and registers the file. In the operating procedure it comes after `create-file swap-file-0:swap`, so neither step writes a page.

## 2. The system monitor has one place that writes files `[V]`

`MON 120` (WriteToFile) is found once in the 49152 words of `030-S3SM5`, at `113240`. It is in a routine for both directions, and the caller says which:

```
113230  LDA ,B -200        direction
113231  JAF 5   -> 113236
113232  RADD CLD SX DA
113233  ADD 21
113234  MON 117            ReadFromFile     <- [B-200] = 0
113235  JMP 4   -> 113241
113236  RADD CLD SX DA
113237  ADD 15
113240  MON 120            WriteToFile      <- [B-200] not 0
```

Whether any caller uses it with the swap file is not known.

## 3. The swapper chooses read or write `[V]`

`LSWPAGE` (`MP-P2-N500.NPL:136112`, comment `% Disk I/O`) handles the page requests of the swapper:

```
136115  11=:L; SWMSG+"SWPINFO"=:D; 5MBBANK; T:="XSDUNIT"; *MOVPA
        % Move parameters from swmsg to par.array for 5swap
136136  IF XABSFUNC/\77=60 THEN XABSFUNC+6=:XABSFUNC FI
```

`XABSFUNC`, the function code for the disc, comes out of the swapper's own message (`SWMSG` + `SWPINFO`). SINTRAN changes it for a faster disc transfer and carries it out; it does not decide between read and write.

In a run on an emulator the first request had `XABSFUNC` = 60B: a read of the first page of a new swap file.

## 4. Not known

- Which step writes a page of a domain to the swap file before the swapper reads it, or why the tables of the swapper say that a page is there. The tables are set up when the domain is placed; see `SGLOA` in [SGLOA-SEGMENT-PLACE-CARVED-2026-08-03.md](SGLOA-SEGMENT-PLACE-CARVED-2026-08-03.md).
- Whether a real machine reads that page of a new swap file at the first start.
