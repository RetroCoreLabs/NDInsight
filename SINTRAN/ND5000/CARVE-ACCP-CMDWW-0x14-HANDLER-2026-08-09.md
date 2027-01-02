# ACCP command `0x14` = CMDWW (024B): write a control-store word

How the ACCP firmware (`Installation/Communication/OctobusAccp/eprom/octo.bin`, MC68000) carries out octobus command `0x14`, the command LOCSD of ND-05.020.01 section 5.3.17.
The command that reads is [`0x16`](CARVE-ACCP-CMDRW-0x16-HANDLER-2026-08-09.md). All commands:
[CARVE-ACCP-E2-P1-COMMAND-BYTE-MAP-2026-08-08.md](CARVE-ACCP-E2-P1-COMMAND-BYTE-MAP-2026-08-08.md).

## Result

**Command byte `0x14` is `CMDWW` (`0o24`).** Bound authoritatively from `N500-SYMBOLS.SYMB`
(`CMDWW=000024`) — the same source that named CMRUN/CMMIC/CMSTO. The 68000 handler is a
**checksummed 8-halfword ("word") WRITE into the control-store staging buffer at `0x1144F0`**.

It sits in the coherent `0x13–0x16` word-transfer cluster:
`CMWWC 0o23` (0x13), **`CMDWW 0o24` (0x14)**, `CMRWC`/`CMADR` `0o25` (0x15), `CMDRW 0o26` (0x16).
"DWW" expansion is **[INFERRED]** "Data/Double Write Word" (its read twin `CMDRW`=0x16 supports the
write/read pairing); the letters are not expanded in any source I have, so the NAME is `CMDWW`, not
a guessed long form.

## Evidence — the handler (octo.bin, verified in Ghidra 2026-08-09)

Arm at `0x4EDC` reads exactly `cmpi.b #0x14,D0` (matches the carved arm map — confirms the loaded
`octo.bin` image lines up with the carve). Body `0x4EE4`–`0x4FBF`, ending `bra.w 0x6878` (dispatcher
return):

```
4EE4  jsr 0x6FFA            ; read one 16-bit word from the ND-100 message  [6FFA not yet decompiled]
4EEC  move.w D0,(0x52,A6)   ; save it as the first parameter (local @0x52)
4EF0  clr.l (0x64,A6)       ; i = 0
loop (4EF4):
4EF4  jsr 0x6FFA            ; read next word
4EFC  D1 = i; asl.l #1      ; word index -> byte offset
4F02  lea 0x1144F0,A0
4F08  move.w D0,(A0,D1)     ; buffer[i] = word            <-- the 8-halfword / 128-bit staging buffer
4F12  D3 = @0x50 (running sum); add buffer[i]; store back ; checksum accumulator
4F22  i++
4F26  cmpi.l #7,D4; bne loop ; i = 0..7  (8 data halfwords)
4F2E  jsr 0x6FFA            ; read the 9th word (the checksum word)
4F36  @0x50 = @0x50 + word  ; fold checksum word into the sum
4F3E  clr.w 0x1144EC ; clr.w 0x1144EA
4F4A  tst.w 0x1143AC        ; mode flag
4F50  beq 4F74              ; flag==0 -> normal path
      (flag!=0): D0=0xFF; jsr 0x6986 (x2); jsr 0x6A64; -> done   [alternate/abort path]
4F74  andi.l #0xFFFF,D0; tst.l D0
4F7C  beq 4F9E              ; checksum sum==0 -> success
      (sum!=0): D0=0xFF jsr 0x6986; D0=4 jsr 0x6986; jsr 0x6A64  ; NAK code 4 = checksum error
4F9E  D0 = @0x52 (first param); jsr 0x73B2   ; act on the loaded word  [address out, then WCS = write]
4FA8  tst.w 0x113138; bne 4F9E                ; wait/ready spin
4FB2  D0 = 0; jsr 0x6986                       ; ACK code 0 = success
4FBC  bra.w 0x6878         ; back to dispatcher
```

Cross-checks:
- `0x1144F0` is the **same 8-halfword staging buffer** the start/stop-microprogram read-back verify
  walks (`cmpi.w #0x0100,(0x0,A0,D0)` at `0x1144F0`) — so this cluster stages 128-bit words there.
- `0x6986` is the reply-byte sender (0xFF = nak marker, then a code; 0 = ack) — same convention
  `AccpCommandChannelTests` already proved for ALIVE (`FF 07 …`).
- Termination `bra.w 0x6878` is the shared dispatcher exit.

## Verified vs inferred

- **[V]** `0x14 = CMDWW = 0o24` (N500-SYMBOLS.SYMB). Arm at `0x4EDC`. Handler reads 8 halfwords +
  1 checksum word into `0x1144F0`, validates `sum & 0xFFFF == 0`, NAKs code 4 on mismatch, ACKs 0 on
  success, uses the `0x1143AC` mode flag for an alternate path.
- **[V]** `0x73B2` takes the first parameter as the control-store address, shifts it out with `0x76E6`, shifts the eight halfwords out with `0x7776`, and gives ACON
  command `0x0006` = WCS, write control store (`0x73D2`).
- **[INFERRED]** the long form of "DWW".
