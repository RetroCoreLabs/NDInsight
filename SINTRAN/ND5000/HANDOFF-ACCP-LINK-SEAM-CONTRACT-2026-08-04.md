# How the ACCP writes and reads the ND-5000 control store, and starts the microprogram

The sequences in the ACCP firmware (`Installation/Communication/OctobusAccp/eprom/octo.bin`, card ND-324716), and the start/stop test that the card makes of the
microprogram. The registers and command words are explained in
[HANDOFF-ACCP-CONTROL-STORE-MODEL-CORRECTED-2026-08-04.md](HANDOFF-ACCP-CONTROL-STORE-MODEL-CORRECTED-2026-08-04.md). Addresses are ROM addresses unless
marked. [V] = read in the ROM or in ND-05.020.01, or seen with the firmware running in the RetroCore emulator of the card.

---

## 1. Registers, not commands

The octobus commands of the ACCP (`CMSYSPAR`, `RTEST`, `ALIVE`, `LPARP`, `VPARP` ...) are one message in and one reply out. The link from the ACCP to the control store is
not like that. It is a register and shift protocol, with no request and reply:

| Address | Role |
|---|---|
| `0x220000` | ACON, the control decoder. Clocks and commands are both values written here |
| `0x330000` / `0x330001` | the mode register MREG, upper and lower byte |
| `0x440000` / `0x550000` | the 32-bit data pair, AOB/AIB and ASR/APR; `0x550000` is also the port the microword is shifted through |
| `0x660000` | status register ASTS, upper byte; bit 0 is CSERR, 0 = control store error |

---

## 2. Three operations [V]

**Write the control store**, `0x73B2`:

```
73be  jsr     0x76E6               ; the address into MAR
73c4  jsr     0x7776               ; shift the 128-bit microword OUT, into MISR
73ca  move.w  #0x3010,(0x220000)
73d2  move.w  #0x0006,(0x220000)   ; WCS, write control store
73da  move.w  #0x0010,(0x220000)
```

**Read the control store**, `0x741E`:

```
742e  jsr     0x76E6               ; the address into MAR
7434  bset    #2,(0x001144EE)      ; -> 0x330000, AECS on
7446  move.w  #0x0018,(0x00220000) ; AMIRCK: the addressed word into MIR
744e  btst    #0,(0x00660000)      ; CSERR?
7484  bclr    #2,(0x001144EE)      ; AECS off
7496  jsr     0x775A               ; MIR into MISR, and shift it IN to the buffer
```

`0x764E` is the same for the control cache: it has no address, sets bit 1 (AECC) instead of bit 2, and looks at another level word (`0x0011455C` instead of `0x00114560`).

**Load MIR**, `0x773E`:

```
7746  jsr     0x7776               ; shift the 128-bit microword OUT
774c  move.w  #0x2018,(0x220000)   ; MISR into MIR
```

The card's own `MIR test` and `Start/stop microprogram test` use it, 284 times in one start of the card in the emulator. It has no address and does not
touch the control store. An emulator that treats `0x2018` as a write to the control store overwrites address 0 with each of them. Nothing fails, because the read-back
reads the same place, but the control store is wrong.

The console command `LOAD-CONTROL-STORE` calls `0x73B2` (at `0x8CE4`), then `0x741E` (at `0x8CF8`), and compares the eight words.

A 32-bit word written to the data pair `0x440000`/`0x550000` must be held and can be read back: `0x71F8` sends one through the buses of the CPU and compares it in the
bus test.

---

## 3. Start and stop of the microprogram [V]

`0x78CA` starts and `0x795A` stops. `0x7A66` and `0x7A84` call them and set or clear the flag `0x001143AC`, "microprogram running". The octobus command STARTMIC
(`0x36`) calls `0x78CA` too (at `0x5610`). `0x78B2` waits for bit 4 of `0x660000`, which is STOP, the microprogrammed stop.

```
78ca  4e56 ffe8      link A6,#-0x18
78d2  3d40 0014      move.w D0,(0x14,A6)          ; the start ADDRESS
78d6  6100 fe0e      bsr 0x76E6                   ; the address into MAR
78da  1039 001144EF  move.b (0x001144EF).l,D0
78e2  0881 0001      bclr #1,D1
78e6  13c1 00330001  move.b D1,(0x00330001).l     ; SLOW on
78ec  1439 001144EE  move.b (0x001144EE).l,D2
78f2  08c2 0002      bset #2,D2
78f6  13c2 00330000  move.b D2,(0x00330000).l     ; AECS on
78fc  33fc 0017 0022 0000   move.w #0x0017,(0x00220000)   ; ARMI: the first microword into MIR
7904  33fc 0015 0022 0000   move.w #0x0015,(0x00220000)   ; ARMA: the next address into MAR
790c  13f9 001144EE 00330000    ; AECS off
7916  0000 005c      ori.b #0x5C,D0               ; AMODE off, MRUN, ORESEN, MR off
791a/7920                                         ; copy and 0x330001 updated
7926  0c79 5400 001131F8   cmpi.w #0x5400,(CPU model)   ; ND-5400 and ND-5500: also clear FAST and SLOW (bits 0 and 1)
```

Stop clears MRUN, and then AMODE (bit 2, active at 0), which gives the buses to the ACCP. This is what ND-05.020.01 sections 5.3.23 and 5.3.24 say.

---

## 4. The start/stop microprogram test, and "failed at CSA: 00FFH" [V]

On an emulator where the microprogram does not really run, the card prints

```
Start/stop microprogram test abc failed at CSA: 00FFH
```

**The number `00FF` means nothing.** It is a constant in the ROM, stored just before the message is printed:

```
cd78  4eb9 0000775A   jsr 0x775A                  ; read MIR into the buffer
cd7e  700c            moveq #12,D0
cd80  41f9 001144F0   lea 0x001144F0,A0           ; the 128-bit microword buffer
cd86  0c70 0100 0800  cmpi.w #0x0100,(0x00,A0,D0.l)   ; buffer word[6] must be 0x0100
cd8c  6700 00a4       beq  0xCE32                 ; ... and that is the PASS path
cd90  2256            movea.l (A6),A1             ; failure: build the print argument block
cd92  45f9 001144F0   lea 0x001144F0,A2
cd98  234a 0014       move.l A2,(0x14,A1)         ; point it at the buffer
cd9c  42a9 0018       clr.l (0x18,A1)
cda0  7207            moveq #7,D1
cda2  2341 001c       move.l D1,(0x1C,A1)         ; 8 words to dump
cda6  337c 00ff 0020  move.w #0x00FF,(0x20,A1)    ; <-- the "CSA" value, an IMMEDIATE
cdac  6100 f300       bsr  0xC0AE                 ; the failure printer
```

**The test passes when word 6 of the buffer at `0x001144F0` reads `0x0100`** after the microprogram has been started (`0x7A66`), waited for
(`0x78B2`) and stopped (`0x7A84`), and MIR has been read. Nothing else is compared. So the emulated ND-5000 must really run from the given control-store address.

The same message is also printed by a test at `0xBE22`-`0xC05A`, which loads the MIR and reads it back, 8 x 128 times:

```
be78  jsr     0x773E              ; load MIR
be7e..be9c                        ; CLEAR the 0x001144F0 buffer, words 0..0x0E
be9e  jsr     0x775A              ; read MIR back
beb8  lea     (0x001144F0).l,A0
bebe  move.w  (A0,D0.l),D2        ; what came back
bec2  cmp.w   (0x20,A6,D1.l),D2   ; against the expected array in the frame
bec6  beq     ...                 ; mismatch falls through to the failure print
```

It clears the buffer before the read-back, so a link that gives nothing back fails.

Parts of the print code:

| Address | What it is |
|---|---|
| `0x474C` | print a word in the current number base |
| `0x478C` | print a byte |
| `0x1A0A`, `0x1BF6` | print on the console |
| `0x11B00` | text descriptor " failed at CSA:" |
| `0x11B1C` | text descriptor of the general mismatch message (`0xBECC`) |
| `0xC0AE` | prints the message. The number is the frame word at `(0x20,A6)`, loaded at `0xC0FC` |
| `0x001131FC` | not the number, but the number base of the console: 8, 10 or 16. It is set to 16 at start (`0x0DB6`) |
| `0x001131F8`, `0x001131FA` | the CPU model word, and the flag that says it is valid |

---

## 5. See also

- [ANSWERS-ACCP-CPU-SEAM-CONTRACT-2026-08-04.md](ANSWERS-ACCP-CPU-SEAM-CONTRACT-2026-08-04.md) - AFLAG, AOB and AIB as the microcode sees them
- [ACCP-ORACLE-ANSWERS-TO-INIT-HANDOFF-2026-08-02.md](ACCP-ORACLE-ANSWERS-TO-INIT-HANDOFF-2026-08-02.md) - all ACON commands, and how to run one microinstruction
- [ACCP-COMPLETE-REFERENCE.md](ACCP-COMPLETE-REFERENCE.md) sections 2.4l-2.4n
