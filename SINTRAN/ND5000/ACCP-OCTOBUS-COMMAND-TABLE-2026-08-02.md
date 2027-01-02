# The ACCP octobus command table - all 46 commands

The commands that the ACCP, the access processor of an ND-5000, takes over the octobus: the code, where the ACCP firmware tests it, SINTRAN's symbol for it, and the
command in the manual ND-05.020.01 chapter 5.3.

**Image:** `Installation/Communication/OctobusAccp/eprom/octo.bin` (SHA256 `0EA81716AD81984B...`, 131072 bytes), MC68000, load address 0.

**[V]** shown by what the firmware does, or by a hardware code - **[I]** inferred -
**[OPEN]** the behaviour is known, the name is not.

**The addresses are `[V]` for all 46**: each is a `cmpi.b #code,D0` read in the image
(`0C 00 00 <code>` followed by `66`). "Arm" is that address.

---

## The table

| Code | Octal | Arm | `CM*` | Command | Basis |
|---|---|---|---|---|---|
| `0x0D` | 015B | `583A` | - | read back system parameters | `[V]` behaviour; returns the cells `0x0E` writes; not in the manual |
| `0x0E` | 016B | `57E8` | `CMSYS` | **LSYSPAR** (CMSYSPAR) | `[V]` 3 words = 6 bytes -> `1143A0/A2/A4`, sets `1143A6` |
| `0x0F` | 017B | `5736` | `CMTEC` | **ECHO** | `[V]` collects n bytes, sends the same n back; **no guards** |
| `0x10` | 020B | `6562` | `CMREA` | **RECO** | `[V]` returns 16 words = 32 bytes from `114550`, the print status of the modules |
| `0x11` | 021B | `5980` | `CMLPA` | **LPARP** | `[V]` writes the parameter pointer + flag |
| `0x12` | 022B | `59B6` | `CMVER` | **VPARP** | `[V]` no params; running guard + param-pointer guard -> Messnak 1 |
| `0x13` | 023B | `4D50` | `CMWWC` | **LOCSM** | `[V]` issues **WCS**; memory params + checksum |
| `0x14` | 024B | `4EDC` | `CMDWW` | **LOCSD** | `[V]` issues **WCS**; 8 words = 128 bits + checksum |
| `0x15` | 025B | `4FC0` | `CMADR` | **DUCS** | `[V]` store latch bit 2 + memory param |
| `0x16` | 026B | `519C` | `CMDRW` | **DCSD** | `[V]` store latch bit 2 + direct 14-bit address |
| `0x17` | 027B | `56BC` | - | - | `[OPEN]` latch enable + sets running |
| `0x18` | 030B | `58A4` | - | **AMICTRAP** | `[V]` MREG `0xD0` = ATRAP without OMESS |
| `0x1B` | 033B | `65B6` | `CMRUN` | **RUNTST** | `[V]` no params; runs `0xF22C`; returns `1131E2` |
| `0x1C` | 034B | `562E` | `CMSTO` | **STOPMIC** | `[V]` no params; **inverse** guard -> Messnak 0 |
| `0x1D` | 035B | `568C` | `CMCON` | **CONTMIC** | `[V]` no params; calls the `0x79BC` enable wrapper |
| `0x1E` | 036B | `6438` | `CMRES` | **RESTMIC** | `[V]` **two** words = CS address + interval, exactly 5.3.46 |
| `0x1F` | 037B | `56EA` | `CMALI` | **ALIVE** | `[V]` answers nak 7 "not alive" |
| `0x20` | 040B | `5A46` | `CMLMA` | LMAR | `[I]` one word |
| `0x21` | 041B | `5AB0` | `CMLMI` | **LMIR** | `[V]` shares `0x773E` with console `Cmd29_LoadMir` |
| `0x22` | 042B | `5B38` | `CMRMI` | RMIR | `[I]` no params |
| `0x23` | 043B | `5BC8` | `CMBUS` | TBUS | `[I]` one long |
| `0x24` | 044B | `5CC0` | `CMATE` | **RAIB16** | `[V]` calls `AibRead16_AndClearAibf` |
| `0x25` | 045B | `5D56` | - | **RAIB32D** | `[V]` 32-bit pair read then ACON 5 = RAIBF |
| `0x26` | 046B | `5E64` | - | **LAOB16** | `[V]` word param -> `AobSingleWordWrite` |
| `0x27` | 047B | `5ECE` | - | **LAOB32D** | `[V]` long param -> data-pair write |
| `0x28` | 050B | `5FD6` | `CMRAS` | **RASTS** | `[V]` no params, returns one status word |
| `0x29` | 051B | `6016` | `CMLDM` | **LMODE** | `[V]` only non-console caller of `0x77FE` |
| `0x2A` | 052B | `608C` | `CMTMA` | **LCON** | `[V]` one word -> ACON port |
| `0x2B` | 053B | `60F6` | `CMWMP` | **WMPM** | `[V]` two longs = address + data |
| `0x2C` | 054B | `6178` | `CMRMP` | **RMPM** | `[V]` one long = address |
| `0x2D` | 055B | `6326` | `CMSET` | SETTRAC | `[I]` three words |
| `0x30` | 060B | `6616` | `CMRSE` | **RTEST** | `[V]` reads `1131E2`, clears `1144EC/EA` |
| `0x31` | 061B | `6504` | `CMENK` | **ENKICK** | `[V]` writes the kicks flag |
| `0x32` | 062B | `6534` | `CMDIS` | **DISKICK** | `[V]` clears the kicks flag |
| `0x33` | 063B | `5C44` | `CMBUF` | TBUF | `[I]` one long |
| `0x34` | 064B | `5F38` | - | LAOB32M | `[I]` memory read -> data-pair write |
| `0x35` | 065B | `5DC0` | - | RAIB32M | `[I]` remaining slot in a closed family of six |
| `0x36` | 066B | `558A` | `CMMIC` | **STARTMIC** | `[V]` CS address word, ARMA reclocks MAR, sets MRUN, Messnak 9 |
| `0x37` | 067B | `6390` | `CMLOO` | **LOOP** | `[V]` sets `113138`, the loop flag itself |
| `0x38` | 070B | `63B8` | `CMSPE` | Set Clock Speed | `[I]` one byte -> `0x7B20`, as in 5.3.55 |
| `0x39` | 071B | `6408` | `CMCPU` | **CPURES** | `[V]` |
| `0x3A` | 072B | `61F4` | `CMTES` | **TESTMPPM** | `[V]` **two** longs = start and end; writes the inverted address, reads it back, compares |
| `0x3B` | 073B | `547E` | `CMCCD` | **DCCD** | `[V]` cache latch bit 1, no parameter |
| `0x3C` | 074B | `52C6` | - | **DUCC** | `[V]` cache latch bit 1 + memory param |
| `0x3D` | 075B | `6644` | `CMRPR` | **Read PROM Version** | `[V]` returns eight bytes of date and the version ` I01` |
| `0x3E` | 076B | `66B6` | - | **READ CPU MODEL** | `[V]` reads class byte `1131F6` |

Codes run `0x0D`-`0x3E` with exactly four holes: `0x19`, `0x1A`, `0x2E`, `0x2F`.

**`0x0D` and `0x17` are not in ND-05.020.01.** TERM and ARES are in the manual but have no arm: the hardware decodes them (see below).

The order of the sections in the manual, the order of the arms in the image, and the code do not follow each other, so a code cannot be found by counting.

---

## The routines and globals the commands use

| Address | Name | Role |
|---|---|---|
| `0x6986` | `Reply_EmitByte` | append a byte to the reply (60+ callers - identifies nothing) |
| `0x69D0` | `Reply_EmitWord` | append a word |
| `0x6F9C` | `MsgBody_NextParamByte` | next parameter byte; overrun -> `0x6FE4` |
| `0x6FFA` | `MsgBody_NextParamWord` | next parameter word |
| `0x7036` | `MsgBody_NextParamLong` | four bytes, big-endian |
| `0x6A64` | `StatusHiRead` | emit the two ASTS bytes (the Messnak tail) |
| `0x72EC` | `AibRead16_AndClearAibf` | 16-bit AIB read + ACON 5 |
| `0x7374` | `MfBusCmdDataPairStatus` | 32-bit pair read + ACON 5 |
| `0x72A0` | `AobSingleWordWrite` | write one word into AOB |
| `0x7320` | `MfBusDataPairWithLatchGate_33` | write the 32-bit pair |
| `0x7138` | `MfBusMemoryTransaction_VariantB` | read IN from MFbus memory |
| `0x70AA` | `MfBusMemoryTransaction_VariantA` | write OUT to MFbus memory |

**Globals:** `1143BC` message body, `1144EA` read cursor, `1144EC` body length, `1143AE` parameter
pointer, `1143B2` pointer-given flag, `1143AC` microprogram running, `1143B6` kicks enabled,
`11455C` print status of the cache module (`0x7F55` = not installed), `11314A` CS initialised, `113138` the loop flag.

**Reply shapes:** ack = `0x00`. nak = `0xFF`, error code, then two ASTS bytes.
**Errors:** section 5.3.11 of the manual lists the codes 0-9, and section 5.3.57 (READ CPU MODEL) adds 11 and 12. Command `0x0D` can also give **13**, when no system
parameters have been loaded.

---

## System parameters: `0x0E` writes, `0x0D` reads `[V]`

**`0x0E` = LSYSPAR / CMSYSPAR.** 5.3.13 says *"Direct parameters: System parameters
(6 bytes)"* and shows them as three 16-bit words. The arm reads **exactly three words** and stores
them to `0x001143A0`, `0x001143A2`, `0x001143A4`, then sets `0x001143A6 := 1` as a
"parameters given" flag.

**`0x0D`** returns these three words. If the flag `0x001143A6` is 0 it answers with error 13. The manual has no such command.

## `0x10` = RECO, Read ECO Levels (5.3.52) `[V]`

The arm takes no parameter, has no guard, and answers with the sixteen words at `0x00114550`. The manual gives RECO no parameters, no error
codes, and a reply of 32 bytes: two bytes of print status for each of sixteen modules, **`7F55h`** when the module or its print status PAL is not installed. The console command READ-ECO-LEVELS reads the same
table. Words 3, 6 and 2 are IDAC, cache and AAP; the firmware finds the CPU type from them.

## STOPMIC (`0x1C`) has the opposite guard `[V]`

5.3.24 gives Messnak **0** = *"Microprogram is not started"*. The arm tests `0x001143AC` and naks when it is
**clear**, where the other commands nak when it is set.

## VPARP (`0x12`) `[V]`

5.3.16 gives VPARP no parameters and Messnak **-1** and **1**. The arm has exactly that: no parameter
read, the running guard, then `tst.w 0x001143B2` answering Messnak **1**, then it reads the pointer
at `0x001143AE`.

## TERM and ARES have no arm `[V]`

5.3.50 TERM and 5.3.51 ARES both say:

- the command *"has a special code with the **emergency bit set (bit 7)** and is **detected by the
  hardware**"*;
- *"(The octobus driver is not activated.)"* (TERM);
- *"**There is no response to this command.**"*

They never come to the dispatcher.

## The symbols with several names

The arm code and the value of the `CM*` symbol are the same number. 39 codes have a symbol, 7 do not, 39 + 7 = 46, and there is no symbol for any of the four
holes. Some codes have two or three symbols in `N500-SYMBOLS.SYMB`:

| Code | Symbols | What they tell |
|---|---|---|
| `0x24` | `CMATE`, **`CMR16`** | read 16 -> **RAIB16** |
| `0x25` | **`CMR32`** | read 32 -> **RAIB32D** |
| `0x26` | **`CML16`** | load 16 -> **LAOB16** |
| `0x27` | **`CML32`** | load 32 -> **LAOB32D** |
| `0x2A` | `CMTMA`, **`CMLDC`** | **load decoder** -> **LCON** |
| `0x21` | `CMLMI`, `CMMAC`, `CMTMO` | three names on one code |
| `0x15` | `CMADR`, `CMAD1`, `CMRWC` | |
| `0x16` | `CMDRW`, `CMAD2` | |
| `0x22` | `CMRMI`, `CMACO` | |
| `0x23` | `CMBUS`, `CMAST` | |

Inferred names with support from a symbol: `CMLMA` LMAR, `CMRMI` RMIR, `CMBUS` TBUS, `CMSET` SETTRAC, `CMBUF` TBUF, `CMSPE` Set Clock Speed. **`0x34` and `0x35` have no `CM*` symbol**, so SINTRAN does not send them.

## `0x1B` is RUNTST and `0x36` is STARTMIC `[V]`

5.3.23 STARTMIC takes *"Control
store address (2 bytes)"*, loads MAR with it, sets MRUN, and can answer Messnak **9**. 5.3.53 RUNTST
takes *"None"*, returns *"Self-test status (2 bytes)"*, and answers only **-1**.

| Arm | What it does | Command |
|---|---|---|
| `0x1B` (033B, `CMRUN`) | **no parameters**; only the running guard; calls `0xF22C`; replies with **`0x001131E2`, the self-test status word** | **RUNTST** (5.3.53) |
| `0x36` (066B, `CMMIC`) | reads **one word**; the routine gives **ARMA** = "reclock MAR"; sets `1143AC` (running); answers Messnak **9** - the only arm that does | **STARTMIC** (5.3.23) |

`0x30` = RTEST reads the **same** `0x001131E2` **without** running the test. This is the difference between 5.3.53 and 5.3.54.

## ACON command `0x08` is not in the manual: it enables kicks `[V]` the writes, `[I]` the meaning

The image has 52 places with `move.w #imm,(0x00220000)`.
All decode against ND-05.020.01 table 9 **except one** value:

| Site | Command | In table 9? |
|---|---|---|
| `0x6512` - inside arm `0x31` = **ENKICK** | **`0x08`** | **no** |
| `0x6540` - inside arm `0x32` = **DISKICK** | `0x07` = MASKAIBF | yes |
| `0x6888`, `0x100EC` | `0x08` | **no** |

Table 9 lists 0,1,2,5,6,7,9,A,C,D,F,10,11,13,14,15,16,17,18,1A.

DISKICK gives **MASKAIBF** ("mask AIB-flag interrupt") and ENKICK gives `0x08`.
A kick arrives as an AIB-flag interrupt, so `0x08` must be the **opposite of MASKAIBF**.

## The control store: two loads and four dumps `[V]`

**The write is ACON command `0x06` = WCS.** The image has it in two places only, `0x73D2` and `0x7408`, in the routines at `0x73B2` and the one after it. Only `0x13` and
`0x14` use them:

| Arm | Command | |
|---|---|---|
| `0x14` (024B) | **LOCSD** (5.3.17) | 8 words = 128 bits + checksum, direct parameters; buffer `0x001144F0` |
| `0x13` (023B) | **LOCSM** (5.3.18) | the same buffer and checksum, **memory** parameters: needs LPARP first, takes a `{address, count}` descriptor out of the parameter block and reads the words from MFbus memory |

The console command LOAD-CONTROL-STORE uses the same write routine.

**The read is ACON command `0x18` = AMIRCK**, "ACCP reclock MIR without ECMIR": the word comes from the control store or control cache into MIR, and is then
shifted out. There are two routines for it, which differ in the bit of MREG that they set and in the print status word that they test:

| Routine | MREG bit | Reads | Arms that call it |
|---|---|---|---|
| `0x741E` | **2** (`0x04`) | control **store** | `0x15`, `0x16` |
| `0x764E` | **1** (`0x02`) | control **cache** | `0x3B`, `0x3C` |

Both test bit 0 of `0x660000` and set the self-test status `0x001131E2` to -1 on an error. The guard for the parameter pointer shows which commands use memory:

| Arm | From | Parameters | Command |
|---|---|---|---|
| `0x16` | store | direct, 14-bit address; Messnak 3 if above `0x3FFF`, Messnak 5 if the read fails | **DCSD** (5.3.19) |
| `0x15` | store | **memory**, address counter | **DUCS** (5.3.20) |
| `0x3B` | cache | none | **DCCD** (5.3.21) |
| `0x3C` | cache | **memory** | **DUCC** (5.3.22) |

`0x3B` and `0x3C` answer Messnak 5 at once when there is no cache module (`0x0011455C` = `0x7F55`).

## `0x2A` = LCON, Load CON (5.3.40) `[V]`

The arm reads **one 16-bit word** and writes it straight to the **ACON decoder** at `0x220000`. The manual:
*"The ACON decoder is loaded (16 bits). This is used to generate strobe pulses according to the bit
pattern loaded. **Nothing is stored.**"* The console command LOAD-CONTROL-DECODER uses the same routine, `0x783A`.

## `0x0F` = ECHO, Echo Test (5.3.12) `[V]`

The arm reads a byte count, collects that many bytes, acks, and sends **the same bytes
back**. It has no guard; 5.3.11 says *"Some commands never return Messnak, like ECHO TEST"*.

**The count is masked to `0x1F`, so at most 31 test bytes.** The manual does not say this.

## The multiport commands

`WMPM` (`0x2B`) takes two longs, address and data. `RMPM` (`0x2C`) takes one long, the address. `0x3A` takes **two longs** and its symbol is `CMTES`, "test". The arm writes the inverted address to each
longword from start to end, reads it back, and answers Messnak 8 with the address and the bad value when they differ. That is **TESTMPPM, Test Multiport (5.3.43)**.

## Not known

- **What `0x17` is called.** It enables the latch (`0x79E4`) and sets the flag "microprogram running".
- Which of `0x34` and `0x35` is LAOB32M and which is RAIB32M. `0x34` reads a longword from memory and writes it to the data pair, which fits LAOB32M.
