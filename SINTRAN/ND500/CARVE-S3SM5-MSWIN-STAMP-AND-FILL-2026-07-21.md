# The swapper messages that the system monitor 030-S3SM5 builds

The system monitor for the ND-500 (segment `030-S3SM5` of SINTRAN III L) writes the messages for the ND-500 swapper: the function for the interface (`MICFU` = `3SWMESS` = 5), the swap function (`SWFUN`) and the body. This page gives the two places where it does
that, and how the segment must be disassembled.

**Where it comes from.** `tools/sintran-segment-carver/versions/L-VSX-500/segments/030-S3SM5.bin`, the listing `re/030-S3SM5.dis` beside it, and the symbols in `SINTRAN/NPL-SOURCE/SYMBOLS/L07/N500-SYMBOLS.SYMB.TXT`. The source of this segment is not in the repository. `[V]` = read in the
bytes, `[I]` = inferred. Addresses are octal word addresses; the segment is loaded at 040000B.

---

## 1. The segment is ND-100 code `[V]`

`030-S3SM5` runs in the ND-100: it loads and runs the ND-500 swapper and serves ND-500 monitor calls. It is 16-bit, word-addressed code. An ND-500 disassembler gives garbage.

The `.bin` is big-endian and `nd100-dis` wants little-endian, so the two bytes of each word must be swapped first:

```
python3 -c 'd=open("030-S3SM5.bin","rb").read(); o=bytearray(len(d))
for i in range(0,len(d)-1,2): o[i]=d[i+1]; o[i+1]=d[i]
open("s3sm5.le.bin","wb").write(o)'
nd100-dis -a -o -b 040000 s3sm5.le.bin
```

- Word address = file word + 040000B, so file byte = 2 * (address - 040000B). A check: `VERSI` at 0x4005 is the text `88. 8.17`, `REVIS` at 0x400A is `L00`.
- The listing is made straight through. The code is PLANC with texts (ended by `'`) and pointers between the instructions; those places come out as nonsense instructions. Read only from a true instruction start.
- After a call, `JPL I`, a pointer word often follows that prints as `RAND 0 0` (144400).

Texts that show what the segment does (byte offsets in the `.bin`):

```
0x00C92  "$Swapper in use on another CPU'"
0x071BF  "\"$> Loading Swapper'"
0x0605C  "...(SYSTEM)SWAPPER.PROCESS-SEGM..."
0x160C2  "(SYSTEM)SWAPPER.EXTRA-DATA-SEGMENT-2'"
0x16E29  "$Swapper debug mode set: use \"go\" to restart Swapper'"
```

## 2. Fields `[V]`

```
MICFU = 000006   (word 6 of the message - the function for the interface)
SWFUN = 000007   (word 7 - the swap function)
3SWME = 000005   (3SWMESS - the MICFU value that selects the handler SWMESS)
MSWIN = 000005   (a swap function)
MSWSW = 000024   (MSWSWAIT - a swap function)
SWPST = 000103   HSWPI = 000104   (fields of the swapper's own message SWMSG)
```

`MICFU` = 5 and `SWFUN` = 5 are two different fields.

## 3. The short message: function from the caller `[V]`

062665B-062701B (file bytes 0x4B6A-0x4B83):

```
062665  044717   LDA ,B -61          ; gate variable
062666  131003   JAZ  -> 062671      ; if [B-61]==0 use the passed SWFUN
062667  044024   LDA 24              ; else A := word at 062713B = 002140B
062670  124020   JMP  -> 062710
062671  044701   LDA ,B -77          ; A := caller SWFUN  (=MSWIN=5 for swap-in)
062672  054711   LDX ,B -67          ; X := MESSAGE-BUFFER BASE
062673  006007   STA ,X 7            ; msg.SWFUN (offset 7) := A
062674  170401   SAA 1
062675  006002   STA ,X 2            ; msg body offset 2 := 1
062676  044472   LDA ,B 72
062677  006004   STA ,X 4            ; msg body offset 4 := [B+72]
062700  170405   SAA 5               ; A := 5 = 3SWMESS
062701  006006   STA ,X 6            ; msg.MICFU (offset 6) := 3SWMESS(5)
```

`SWFUN` comes from the caller in `[B-77]`; for a swap-in that is `MSWIN` = 5 `[I]`. When `[B-61]` is not zero the routine leaves with 2140B in `[B-77]` and builds no message. (`LDA 24` is relative to P: it loads the word at 062713B, it is not the number 24B.)

## 4. The full message: MSWSWAIT `[V]`

104054B-104110B (file bytes 0x9058-0x9091), with the same message address `LDX ,B -67` at 104054B:

```
104055  026352   LDD ,X -26
104056  022110   STD ,X 110          ; body double @110
104057  170401   SAA 1
104060  006016   STA ,X 16           ; body @16
104061  046354   LDA ,X -24
104063  046351   LDA ,X -27
104064  022112   STD ,X 112          ; body double @112
104066  006017   STA ,X 17           ; body @17
104067  002013   STZ ,X 13           ; body @13 := 0
104070  002014   STZ ,X 14
104071  002015   STZ ,X 15
104072  002010   STZ ,X 10
104073  002011   STZ ,X 11
104074  170423   SAA 23
104075  006012   STA ,X 12           ; body @12 := 23B
104076  170405   SAA 5
104077  006006   STA ,X 6            ; msg.MICFU (offset 6) := 3SWMESS(5)
104100  170424   SAA 24
104101  006007   STA ,X 7            ; msg.SWFUN (offset 7) := 24B (MSWSWAIT=20)
104102  170401   SAA 1
104103  006002   STA ,X 2            ; body @2 := 1
104104  044720   LDA ,B -60
104105  006003   STA ,X 3            ; body @3 := [B-60]
104106  044400   LDA ,B 0
104107  006004   STA ,X 4            ; body @4 := [B+0]
```

A second way in, 104111B-104116B, puts `[X-26]` in word 10 and 1 in word 11 and then goes on at 104074B.

`MICFU` is always the literal 5. `SWFUN` is the variable `[B-77]` in the short message and the literal 24B here.

That words 6 and 7 of this buffer are `MICFU` and `SWFUN` follows from their numbers and values; no symbol in the segment says so `[I]`.

## 5. SWPST and MON 377B `[V]`

```
106003  054711   LDX ,B -67
106004  046103   LDA ,X 103          ; A := SWMSG.SWPST
106005  146116   RADD CLD SD DT
106006  153377   MON 377
```

## 6. Not known

- The start address and the callers of the two routines.
- Whether the buffer in `[B-67]` is the one whose address SINTRAN later puts in `SWMSG.HSWPI` (`5ACTSWAPPER`, see [CARVE-MSWIN-MESSAGE-SENDER-2026-07-21.md](CARVE-MSWIN-MESSAGE-SENDER-2026-07-21.md)). The fields fit.
- Whether `MICFU` = `3SWMESS` is also written by microcode for other messages.
