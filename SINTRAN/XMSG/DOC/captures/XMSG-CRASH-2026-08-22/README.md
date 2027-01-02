# XMSG crash on D100: console log and memory dumps

XMSG L03 on an emulated ND-100 (D100, RetroCore emulator) stopped with a fatal error, several times, always with the same code at the
same address. This folder holds the console log of four of the stops and two of the three dump files of the last one. The error
comes from the routine that takes a link down, `ZLKIL`: the HDLC link interface gave an error back.

| file | what it is |
| --- | --- |
| `XMSGDUMP-A-segments33-34.bin` | segments 33 and 34, the kernel and its data - 129024 bytes, 63 pages |
| `XMSGDUMP-T-tables.bin` | the XMSG table area - 38912 bytes, 19 pages |
| `d100-console-errors.log` | D100's error device; the times in brackets are the PC's clock |

The third file, `XMSGDUMP-B` (the buffer pool), is not here. Both dumps are big-endian 16-bit words.

## The error

```
08.15.25  ERROR 46 IN DUMMY AT 34360; XMSG FATAL ERROR - INTERNAL ERROR OR INCONSISTENCY
          XMSG ERROR CODE:      27; PHYSICAL ADDRESS:  141204
08.15.27  ** XROUT: XMSG segments, tables and buffer dumped to files **
```

**Code 27 is octal: 23 decimal, `XXHER`, "Error in HDLC Driver or interface to it"** (`SINTRAN/XMSG/nd-files/XMSG-VALUES-M.SYMB` line 352;
that file holds decimal numbers, with the list of crash codes in lines 330-385). It is easy to read it as decimal 27, `XXNER`, "Network
gateway error". The dump settles it:

- XMSG saves the reason and the address of a crash in its basefield, in `XCRAR` (word 000023) and `XCRAP` (word 000024)
  (`SINTRAN/NPL-SOURCE/SYMBOLS/L07/XMSG-SYMBOL-LIST.SYMB.TXT`). The basefield starts at word 120200 of `XMSGDUMP-A`. Word 120223 holds
  `000027` and word 120224 holds `141204`, both octal.
- Word 141204 of the same dump is the code word of the crash call itself:

```
141200  135057   JPL I   -> 142677  XHLIF      HDLC link interface
141201  044415   LDA 15,B
141202  131003   JAZ     -> 141205             zero: go on
141203  135055   JPL I   -> 132165  ZCRAS      crash
141204  000027                                 the code: XXHER
```

The names are those of the L03 kernel, [xmsg-kernel-l03-symbols-decoded.txt](../../COSMOS-RE/xmsg-kernel-l03-symbols-decoded.txt), where
`ZLKIL` is 141105 and the next routine, `ZGKIL`, 141275. So the call is in `ZLKIL`. That it means "link kill" is read from the name
(the link states in `XMSG-POFTABS-L03.SYMB` line 495 have `XLKIL=5`). A word number in `XMSGDUMP-A` is the address in these lists.

What the HDLC interface complained about is not known.

The other lines on the console:

- `ERROR 46 IN DUMMY AT 34360` is SINTRAN's report; `DUMMY` is the RT program it was charged to. `34360` is not an address in these
  dumps (word 34360 of `XMSGDUMP-A` is zero).
- `ERROR 53 IN XROUT AT 21661; USER ERROR SUBERROR: 36` comes after the kernel has stopped. 36 is here decimal: XROUT prints its text
  beside it, *"XMSG startup error: Not loaded correctly with RT loader"* (`XXNLD=36`).
- `COSPO`, `FSART`, `TADAD` and `XMFIDO` stop because XMSG is gone.

## What came before the four stops

| # | stop | what preceded it | gap |
|---|---|---|---|
| 1 | 23:38:51 | a 6400-byte push completed | ~30 s |
| 2 | 23:58:36 | a 133KB push, peer went silent mid-transfer | during |
| 3 | 00:28:47 | a 133KB push completed cleanly | 4 min 38 s |
| 4 | 00:43:00 | a 224KB listing pull completed | ~3-6 min |

A push sends a file to D100, a pull fetches one; both over the HDLC link LUN 1362B, from a node in software on Windows. The common
factor is a file transfer, in either direction and of any size. A node that made one transfer took its link down at the end, and the
console shows `** XROUT: Link restarted, LUN 1362B **` between the transfers. That fits an error in taking a link down; what made the
stop come at once in one case and after minutes in another is not known.

`X-C LIST-NETWORK-SERVERS,,` on the machine gave an empty list: no Ethernet server was running.

## What the table dump shows

`LIST-UTILIZATION` reports `Size of physical tables: 19 pages`, and the file is 19456 words = 19 pages: it is the whole physical table
area. 1163 words are not zero.

```
page  0 : 452     the message table (37 entries x 17 words)
page  1..3 : 0    the rest of the 256-entry message table, unused
page  4..9 : 536  a 9-word table with a free list
page 10..11: 0
page 12..13: 175  the five receive frames (313 words each, mostly empty payload)
page 14..18: 0
```

(The numbers after the colon are words that are not zero.)

### The message table: words 0..~640, 17 words an entry

Exactly 37 entries carry data, which is `Message table ... Max used 37` on the same machine. All words of page 0 that are not zero lie
inside these entries.

```
entry  0 @    0: 0000 8660 0064 06F5 0064 06F5 0000 0000 0008 0005 50D1 0004 0004 0000 D6C0 0000 E060
entry  1 @   17: 0000 9610 0064 0569 0064 0490 0000 0000 0108 0005 4C61 0006 0006 0000 D65A D65A E044
```

`0064` is 100, D100's own system number. It is twice in every entry, as a from/to pair would be on a local message.

### The receive frame table: words 12289.., 313 words an entry, five entries

The entries begin at 12289, 12602, 12915, 13228 and 13541. That matches `Receive Frame table ... 20 limit, 5 max used, 5 in use`, and
313 words = 626 bytes: the longest LAPB information field, 622, and a small header. They hold XMSG frames:

```
frame 0 @ 12289: 013F 4E1F 0003 0064 4E1F 01C3 0001 8EA2 2100 9600 0064 06F5
frame 1 @ 12602: 092A 2113 000E 0064 4E1F 0152 0008 8F01 2100 9600 0064 06F5
frame 2 @ 12915: 0901 4E1F 000E 0064 4E1F 01C5 000A 8E8C 2100 8284 0064 06F5
```

`4E1F` is 19999, the node on Windows, `0064` is D100. `2113` is the XMSG header word at the front of a frame. `8EA2`, `8F01` and
`8E8C` are where the header checksum belongs.

### A 9-word table with an unbroken free list: words 4435..9766

```
offset 6145 = 180A      6154 = 1813      6163 = 181C      6172 = 1825  ...
       (=6154)               (=6163)           (=6172)          (=6181)
```

The first word of each entry holds the offset of the next one (`0x180A` is 6154). There is no break, no loop back and no wild value.
Which table it is has not been settled: the 768-entry name table is the only one big enough, but the count does not come out exactly.

The 6 words at word 4961 are not explained.

## What the segment dump shows

42.6% of `XMSGDUMP-A` is not zero:

```
pages  0..9   ~1000 non-zero per page   code
pages 11..29    39-40 per page          a 26-word table with an unbroken free list
pages 34..58  mixed, much of it dense   more code and data
```

The 26-word table has the same kind of free list:

```
offset 15376 = 3C2A (=15402)    15402 = 3C44 (=15428)    15428 = 3C5E (=15454)  ...
```

It runs from word 11268 to 29988, about 720 entries. That is near the 768-entry name table with 13 in use, but the count does not come
out exactly, so this is not settled either.

The task (11 in use), port (13), name (13), system (2), friend (5) and link (1) tables are in use on the running machine and not in
the table dump.

**XMSG had not run out of anything**: five of 20 receive frames were in use, every `LIST-UTILIZATION` taken before the stops was far
from its limits, and both free lists are whole.

## Getting such a dump

- The fatal error is printed on the error device. `@GET-ERROR-DEVICE` tells which terminal that is (`1` is the console), and
  `@SET-ERROR-DEVICE 39` moves it to terminal 39.
- `X-C: LIST-DUMP-FILES` says *"No dump files defined"* until `X-C: DEFINE-DUMP-FILES` is given. XROUT then writes `XMSGDUMP-A`,
  `XMSGDUMP-T` and `XMSGDUMP-B` at every crash, over the old ones.
- To copy them, the whole destination goes inside the quotes, type included:
  `COPY-FILE "XMSGDMPT1:DATA",(PACK-ONE:RT)XMSGDUMP-T:DATA`. `"XMSGDMPT1":DATA` is refused with `ILLEGAL CHARACTER IN PARAMETER`.
- A name of 14 characters, such as `(RT)XMSGDUMP-T` or `XMSGDMPT1:DATA`, could not be fetched by a file transfer; 13 characters could.
