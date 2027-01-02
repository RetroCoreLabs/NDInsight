# The ACCP and the ND-5000 control store: registers and command words

How the ACCP (access processor, card ND-324716, MC68000) reaches the control store, the control cache and the microinstruction register of an ND-5000: the
registers, the command words, the address, and the shift of a 128-bit microword. Read from the ACCP firmware `octo.bin`
(`Installation/Communication/OctobusAccp/eprom/`) together with ND-05.020.01 chapter 5 (tables 7, 8 and 9). Addresses are ROM addresses unless marked. The
counts are from the firmware running in the RetroCore emulator of the card.

The write, read and start sequences are in
[HANDOFF-ACCP-LINK-SEAM-CONTRACT-2026-08-04.md](HANDOFF-ACCP-LINK-SEAM-CONTRACT-2026-08-04.md).

---

## 1. The address

`0x76E6` is called before every access to the control store. It shifts a 16-bit address into the jump field of MISR and clocks it into MAR (ND-05.020.01
section 5.3.27):

```
76ee  3d40 0014            move.w D0,(0x14,A6)              ; the address parameter
7704  33ee 0014 00550000   move.w (0x14,A6),(0x00550000).l  ; the address, written ONCE to ASR
770c  3084 / 3085          move.w D4,(A0) / move.w D5,(A0)  ; 0x0010 and 0x000F, 16 times
7714  30bc 3010            move.w #0x3010,(A0)              ; MODE + ASDI + MDCLK
7718                       SLOW on (bit 1 of 0x330001 low)
7728  30bc 0015            move.w #0x0015,(A0)              ; ARMA: reclock MAR
772c                       SLOW back
7736                       move.w #0x0010,(A0)              ; MDCLK
```

## 2. Command words (written to `0x220000`, the control decoder ACON)

Bits 4-0 are the command, bit 15 AEDRL, bit 14 EAOB, bit 13 MODE, bit 12 ASDI (table 9). The words of the control-store paths:

| Word | Command | Used for | ROM |
|---|---|---|---|
| `0x0006` | WCS | **write the control store** | `0x73D2`, `0x7408` |
| `0x0018` | AMIRCK | clock MIR (without ECMIR). With AECS or AECC on, this loads the addressed word of the control store or control cache into MIR | `0x7446`, `0x766C` |
| `0x2018` | MODE + AMIRCK | load MIR from MISR | `0x774C` |
| `0x2010` | MODE + MDCLK | load MISR from MIR, before it is shifted out | `0x7762` |
| `0x2011` | MODE + CAPR | clock APR, to read one shifted word | `0x77E8` |
| `0x3010` | MODE + ASDI + MDCLK | after the address or the data has been shifted | `0x7714`, `0x73CA`, `0x7400` |
| `0x0015` | ARMA | clock MAR | `0x7728`, `0x7904` |
| `0x0017` | ARMI | clock MIR with ECMIR: the first microword at a start | `0x78FC` |
| `0x0010` / `0x000F` | MDCLK / ADCLK | the shift clocks of MISR and ASR | |

`0x0018` is easily taken for the write, because the routine at `0x741E` follows a write in `LOAD-CONTROL-STORE` and has the address. It reads. The octobus commands that
load the control store (LOCSM and LOCSD) use `0x0006`, and those that dump it (DUCS and DCSD) use `0x741E`.

## 3. The two bytes of the mode register: `0x330000` and `0x330001`

They are the upper and the lower byte of the mode register MREG (table 8), and both can only be written. The firmware keeps a copy of each in RAM.

| Byte | Copy in RAM | Bits |
|---|---|---|
| `0x330000`, MREG 15-8 | `0x001144EE` | 7 OBACT, 6 AOBF, 5 FATAL, 4 ATRAP, 3 OMESS, **2 AECS (enable control store)**, **1 AECC (enable control cache)**, 0 BUSTEST |
| `0x330001`, MREG 7-0 | `0x001144EF` | 7 MASKOBT, 6 MR, 5 MLOCK, 4 ORESEN, 3 MRUN, 2 AMODE, 1 SLOW, 0 FAST |

SLOW, AMODE, MLOCK, MR and MASKOBT are active when the bit is 0.

An emulator must keep the two bytes apart, and AECS apart from AECC. Bit 1 of `0x330001` (SLOW, off) is 1 nearly all the time; taken together with bit 1 of `0x330000` it
would look as if the control cache was always enabled. In one start of the card with one command, `0x330000` was written 208 times and `0x330001` 42,297 times.

The microword is shifted with AECS and AECC off. They are only on while a word is read from the control store or the control cache into MIR.

## 4. All 128 bits are shifted

From the shift routine at `0x7776`:

```
778a  lea     0x001144F0,A3      ; buffer start
7790  lea     (0x10,A3),A4       ; END = start + 0x10 = 16 BYTES
779c  move.w  #8,D3              ; 8 clock pairs per halfword
77a0  move.w  (A3),(A2)          ; halfword -> 0x550000
77aa  addq.l  #2,A3              ; next halfword
77ac  cmpa.l  A3,A4
77ae  bne.s   779C
```

A3 goes from `0x1144F0` to `0x114500` in steps of 2: **16 bytes, eight halfwords, 128 bits.** Each step clocks two 8-bit chains, one for the even and one for the odd
bytes of MISR (figure 25), so 64 clock pairs carry 128 bits. `0x77B6` (shift in) has the same length. It gives the two clocks in the opposite order, and reads
APR after every eighth step.

The first halfword in the buffer is bits 127-112.

## 5. Counts for a model

| One start of the card, default configuration, in the emulator | |
|---|---|
| `0x2018`, MIR loaded from MISR | 284 |
| `0x0018`, a word read into MIR | 8 |

The console command `LOAD-CONTROL-STORE` with the value `112233445566778899AABBCCDDEEF001` at `0x0100` must store exactly that.
