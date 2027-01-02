# When does `*FA-SERVER` give a connection seat back?

The file server of COSMOS never gives a seat back itself. It closes the port of the conversation; the XMSG kernel sees a mark on that
port and tells XROUT, which owns the count. This page shows where that is in the two binaries:

- the file server: `Installation/Communication/COSMOS Basic/x/cos-fa-serv-e04.prog` (231,424 bytes), described in
  [Analysis/COS-FA-SERV-E04-Analysis.md](Analysis/COS-FA-SERV-E04-Analysis.md)
- the XMSG kernel: [carve/XMSG-KERNEL-L03_flat_be.bin](carve/XMSG-KERNEL-L03_flat_be.bin), with the addresses of
  [xmsg-kernel-l03-symbols-decoded.txt](xmsg-kernel-l03-symbols-decoded.txt)

All of it was read from the code, not measured. What a client has to send is in
[../CARVE-FA-SEAT-LEAK-2026-08-18.md](../CARVE-FA-SEAT-LEAK-2026-08-18.md).

## 1. The seat logic is not in the NPL sources

`XMPINFC`, `FA-SERVER`, `QFORM` and `XSGSP` have no hits in `SINTRAN/NPL-SOURCE/` or `SINTRAN/NPL-SOURCE-2/`. `XSNSP` is only defined,
in symbol tables:

```
NPL-SOURCE/SYMBOLS/J/SYMBOL-1-LIST.SYMB.TXT:2124     XSNSP=000121
NPL-SOURCE/SYMBOLS/K03/SYMBOL-1-LIST.SYMB.TXT:3005   XSNSP=000121
NPL-SOURCE/SYMBOLS/L07/XMSG-SYMBOL-LIST.SYMB.TXT:825 XSNSP=000121
NPL-SOURCE/SYMBOLS/L07/l07-kallsyms.txt:4776         0x51 T XSNSP
```

`000121` octal = `0x51` = 81. The file server and QFORM are a COSMOS product, not part of the SINTRAN kernel listing.

The carved SINTRAN segments do not hold the file server either: in the L-VSX-500 set, segment `073` is `S3IDMWD`, and the COSMOS
pieces are `130-CFT`, `132-CCT`, `135-XFTRAD`, `136-FSASG` and `137-COSPOOL`. The number that `LIST-REENTRANT` prints on a running
machine ("73B" on D100) is that machine's own.

## 2. The one place the server touches a seat count

### 2.1 How to find it: the service number is a byte in the letter

`fa_server_main` (0x0500) builds its XROUT name-registration letter like this - straight from the
disassembly at ram:0518-0531:

```
ram:0518: f1 01   SAA 0x1     ->  nd100_sbyt(1,    buf, 0)     byte 0
ram:051a: f1 45   SAA 0x45    ->  nd100_sbyt(0x45, buf, 1)     byte 1 = service
```

`0x45` = `000105` octal = **XSGNI**. So the service number is **byte 1 of the letter**, and it is

`XSNSP` would therefore appear as `f1 51`. Occurrences in the whole binary:

| Pattern | Meaning | Occurrences in the whole 231KB binary |
|---|---|---|
| `f1 45` | `SAA 0x45` = XSGNI | **1** (ram:051a, the registration letter - the control) |
| `f1 51` | `SAA 0x51` = XSNSP | **1** (ram:9fac) |

### 2.2 What is at ram:9fac

`ram:9f74`, now named **`xrout_send_xsnsp_letter`**. Real PLANC routine (`RADD SL, DX` prologue).

```
ram:9fa8: f1 07   SAA 0x7          )
ram:9fa9: c8 69   SWAP CLD SA, DD  )  array descriptor (buf, 0, 7) = an 8-byte letter
ram:9faa: 51 8e   LDT -0x72,B      )
ram:9fab: 34 06   STF 0x6,X        )
ram:9fac: f1 51   SAA 0x51            <-- XSNSP
ram:9fad: 0c 09   STA 0x9,X
ram:9fae: 49 89   LDA -0x77,B         <-- 4th argument
ram:9faf: 0c 0a   STA 0xa,X
ram:9fb0: ba 40   JPL 0x9ff0          -> letter_put_byte_pair_at_offset (0xa25a)
```

The callee `0xa25a` (here called `letter_put_byte_pair_at_offset`) rejects an odd byte offset (`RDIV ST` by 2, remainder non-zero ->
return -1), then:

```
ram:a26b: 49 89   LDA -0x77,B      ; the 0x51
ram:a26d: f3 01   SAX 0x1
ram:a26e: c5 80   SBYT             ; -> BYTE 1 of the word
ram:a26f: 49 8a   LDA -0x76,B      ; the 4th argument
ram:a271: f3 00   SAX 0x0
ram:a272: c5 80   SBYT             ; -> BYTE 0 of the word
```

So the letter is `byte1 = 0x51 = XSNSP`, `byte0 = <4th argument>`. The COSMOS Programmer Guide
ND-60.164.3 p.91 says of `XMPINFC`:

> `serialNumber` is put into byte 0 of the request sent to XROUT to allow the caller, who may have
> many requests outstanding at the same time, to recognize the reply.

Same layout: this is `XMPINFC`, built by hand and not through the PLANC library. The letter is then sent the ordinary way - `XFGET`
(pool word 0x9ff1 -> `xmsg_XFGET` @a0e6), `XFWRI` (0x9ff2 -> `xmsg_XFWRI` @a143), `XFSND`, with `XFREL` (0x9ff3 -> @a0fc) on the error
paths.

## 3. Who calls it

Every hop has a real PLANC prologue (`RADD SL, DX` / `COPY SL, DX`), the test described in `COS-FA-SERV-E04-Analysis.md` section 6.4.

```
fa_init_global_registries   0x3fee   [RADD SL, DX]   <-- INITIALISATION
  ram:400c  JPL pool 0x4045 -> 0x7d99               [COPY SL, DX]
    ram:7e03  JPL pool 0x7e27 -> 0x9245             [RADD SL, DX]
       (siblings for rec[2],rec[3],rec[4]: 0x8f7c, 0x90df, 0x91f6 - this is the rec[5] one)
      ram:92af and ram:9346 -> 0x8d74               [RADD SL, DX]
                              fa_xmpinfc_change_free_connections
        ram:8d88 -> 0x9f74    xrout_send_xsnsp_letter
```

**Both call sites pass the identical triple**, read straight off the disassembly:

```
ram:92a9: 4c 14   LDA 0x14,X    ; portNumber   = record[0x14]
ram:92ab: f1 01   SAA 0x1       ; extraConn    = +1
ram:92ad: f1 24   SAA 0x24      ; serialNumber = 0x24 (36)
ram:92af: ba 16   JPL 0x92c5    -> 0x8d74

ram:9340: 4c 14   LDA 0x14,X    ; portNumber   = record[0x14]
ram:9342: f1 01   SAA 0x1       ; extraConn    = +1
ram:9344: f1 24   SAA 0x24      ; serialNumber = 0x24 (36)
ram:9346: ba 07   JPL 0x934d    -> 0x8d74
```

`extraConn` is **+1**, never a bulk figure, at both sites. The first is guarded by `if (arg == 1)`
(ram:92a5-92a8); the second is not.

How sure each part is:

| Claim | Rests on | Strength |
|---|---|---|
| Exactly one place in the binary sends XSNSP | the `f1 51` byte search | proven |
| The letter is XMPINFC (byte1 = service, byte0 = serialNumber) | the instructions at `0xa25a` + the guide | proven |
| It is reached only from the start of the program | Ghidra's list of references; its function borders in 0x9cxx-0x9fxx are wrong, so it may have missed a caller | probable, not proven |

Ghidra shows one merged giant function from `0x9c25` through `0x9fxx`, with the letter of `ram:9fac` at its tail. That is the same
place, not a second one.

### 3.1 The routines that end a conversation do not reach it

- `xrout_send_xsnsp_letter` (0x9f74) has one caller: ram:8d88.
- `fa_xmpinfc_change_free_connections` (0x8d74) has two: ram:92af, ram:9346.
- Both are in 0x9245, whose only caller is ram:7e03, in the routine at 0x7d99, whose only caller is ram:400c, in
  `fa_init_global_registries`.

| Routine | Address | Reaches XSNSP? |
|---|---|---|
| `fa_release_all_session_entries` (file-entry-disconnect) | 0x27f4 | no |
| `fa_release_file_entry_op` | 0x34cd | no |
| `fa_close_file_decrement_ref` | 0x2f2d | no |
| `fa_delete_file_entry_op` | 0x34f8 | no |
| the request engine and its QFORM parsers | 0x8c5d family | no |

So the server uses `XMPINFC` at start-up, to publish its pool of seats. `START-SERVER 1` reports it as "No of FACs attached: 30".

## 4. A false function border at 0x7dcf

`FUN_ram_7dcf` decompiles into a readable routine that "zeroes a 21-word record and calls four sub-routines". It is not a function; it
begins in the middle of an expression:

```
ram:7dcf: 4c 03   LDA 0x3,X
ram:7dd0: a0 51   MPY *0x7e21
ram:7dd1: 61 92   ADD -0x6e,B
```

The real routine begins at **0x7d99** with `COPY SL, DX`. Taken as a function, 0x7dcf would make the seat call the tail of
`qform_read_tag_and_value`, which reads request bodies, and give the opposite answer.

## 5. What the server does at the end of a conversation

It closes the port. The loop at `ram:9c5a-9c70` walks the chain of conversations and closes the port of each record with the `XFCLS`
wrapper (`0x8da7`, through pool word `0x9c7f`). The port is `rec[0x14]`, the same field that the start-up path hands to XSNSP as
`portNumber`.

No `XSNSP` letter crosses the link: [the capture of two file writes](../captures/ND-TO-ND-WRITE-2026-08-10/) holds one frame addressed
to XROUT, the client's opening connect letter.

## 7. The mark on the port: `5PKOC`

### 7.1 The symbol file

`SINTRAN/XMSG/nd-files/XMSG-POFTABS-L03.SYMB` (ND parity text; decode with `b & 0x7F`, drop NULs) defines the port block and the bits
of its status word:

```
DISP 5PLEN=0                 % DEFINE THE STRUCTURE OF A PORT
       INTEGER XPCHN         % CHAIN FOR FREE OR PORTS FOR ONE PROCESS
       INTEGER XPSTA         % PORT STATUS WORD.
       ...
% BITS IN XPSTA
SYMBOL 5PKOC=0            % KICK XROUT ON CLOSE (SET BY XROUT)
SYMBOL 5PKIK=5            % XROUT/COSROUT has been kicked (only on routing ports)
SYMBOL 5PIMX=16           % IMMEDIATE EXEC OF CODE -> XPIMC ON CHAIN ATTEMPT
SYMBOL 5PACT=17           % PORT ACTIVE
```

**`5PKOC` = bit 0 of the port status word = "KICK XROUT ON CLOSE (SET BY XROUT)".** XROUT marks the
port itself when it spends a seat; the kernel honours the mark when the port closes.

(MAC numbers are octal, so `5PIMX=16` is bit 14 and `5PACT=17` is bit 15. `XPSTA` is word 1 of the
port block, which is why the code below reads `0x1,X`.)

### 7.2 The kernel code

`YCLOS = 131306` is the kernel's port-close routine; 131306 octal = `0xb2c6`. Its tail:

```
ram:b30c: 59 55   LDX 0x55,B        ; X = the port block
ram:b30d: 4c 01   LDA 0x1,X         ; A = XPSTA
ram:b30e: fa 85   BSKP ONE bit 0    ; 5PKOC - "kick XROUT on close"
ram:b30f: a8 02   JMP *0xb311       ; taken when 5PKOC is CLEAR: ordinary port, no kick
ram:b310: ba 17   JPL [pool 0xb327] ; pool word = 0xb330 = 131460 = YKROU   <== KICK XROUT
ram:b311: 59 55   LDX 0x55,B
ram:b312: 04 01   STZ 0x1,X         ; clear XPSTA
```

`131460` is **`YKROU`** in the kernel symbol list: kick XROUT.

Decoding `BSKP`: the bit field prints as `bit << 3`, and the sub-operation is `ZRO` below `0o200`, `ONE` at or above it:

| bytes | octal | sub | field | bit | lands on |
|---|---|---|---|---|---|
| `fa 85` | `175205` | ONE | `0o5` = 5 | `5>>3` = **0** | **5PKOC** |
| `fa 75` | `175165` | ZRO | `0o165` = 117 | `117>>3` = 14 | 5PIMX (`=16`octal) |
| `fa ad` | `175255` | ONE | `0o55` = 45 | `45>>3` = 5 | 5PKIK |

All three land on named bits of `XPSTA`.

### 7.3 The whole flow

1. The client sends its connect letter to the name `*FA-SERVER`.
2. XROUT decrements the free-connection counter and forwards the letter (COSMOS Programmer Guide). The seat is spent here.
3. XROUT sets `5PKOC` on the port.
4. The file server serves the conversation on that port.
5. The client sends `Release` (`0782`); the server answers `Close` (`07C0`) and closes the port.
6. `YCLOS` sees `5PKOC` and calls `YKROU`: the kernel kicks XROUT.
7. XROUT gives the seat back.

Step 3 rests on the comment in the symbol file, and step 7 was not read in XROUT's code; the count does go back up (measured with
`LIST-NAMES`). The guide does not describe this: `5PKOC` and `YKROU` are internal, and `XMPINFC` is the call for a program that wants
to change the count.
