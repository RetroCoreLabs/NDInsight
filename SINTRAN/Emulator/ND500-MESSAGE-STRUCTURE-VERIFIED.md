# ND-500 message: the fields the NPL source uses, and their offsets

The message block that the ND-100 and the ND-500 pass between them in shared memory (5MPM): each field that SINTRAN's NPL source
touches, the source line, and its offset from the symbol lists. Octal unless marked. The full message layout and how it is used:
[`../ND500/ND500-STATUS-AND-INDEX.md`](../ND500/ND500-STATUS-AND-INDEX.md).

**Where the offsets come from.** The symbol lists (`../NPL-SOURCE/SYMBOLS/`, file `N500-SYMBOLS.SYMB.TXT`) cut every name to five
characters, so `5FYLLE` is `5FYLL`, `MSGN500` is `MSGN5`. The values below are from L07; K05 and M06 have the same. They are word
offsets from the message address. Three fields lie *before* that address (`5MSFL`, `5PRIO`, `5CPUN`: -1, -5, -6 decimal), which
is why the source adds `55MSNEGSIZE` (30B) to the start of the block to get the message address.

The source addresses a field in two ways: `*AAX FIELD; LDATX` adds the offset to X, and `*FIELD@3 LDATX` puts it in the
instruction. `*AAX B-A` steps from field A to field B.

## Fields

| Field | Offset | In the source | Where | What it is |
|---|---|---|---|---|
| `LINK` / `LINK1`, `LINK2` | `0`, `1` | `*LINK@3 STDTX`, `*LINK1@3 STATX; LINK2@3 STATX` | MP-P2-N500.NPL (140610B), RP-P2-N500.NPL (131415B) | link to the next message, double word |
| `N5STA` | `2` | read by `CALL RN5STATUS`, written by `CALL WN5STATUS` | RP-P2-N500.NPL (130152B) | message status |
| `SENDE` | `3` | `*SENDE@3 STATX` | RP-P2-N500.NPL (131364B) | sender: the process number, -1 for SINTRAN's own messages |
| `MICFU` | `6` | `*MICFU@3 STATX` | RP-P2-N500.NPL (131441B) | microprogram function |
| `N500A` | `7` | `*AAX OSTRA-5DITN; LDDTX; AAX N500A-OSTRA; STDTX` | MP-P2-N500.NPL (140671B) | ND-500 logical data address, double word |
| `N100A` | `11` | `*AAX ABUFA-N500A; LDDTX; AAX N100A-ABUFA; STDTX` | MP-P2-N500.NPL (140675B) | ND-100 physical address, double word |
| `NRBYT` | `13` | `*AAX NRBYT; STATX` | MP-P2-N500.NPL (140664B) | number of bytes to move |
| `5DITN` | `14` | `*AAX 5DITN-NRBYT; STZTX` | MP-P2-N500.NPL (140667B) | DIT number |
| `SMCNO` | `37` | `*AAX SMCNO; LDATX`, then `IF A=511 OR A=503` | RP-P2-N500.NPL (130157B) | the monitor call number: 511 = DVIO, 503 = DVINST |
| `OSTRA` | `44` | see `N500A` | MP-P2-N500.NPL (140671B) | ND-500 logical address given in the call |
| `XMICF` | `60` | `*STATX XMICF` | MP-P2-N500.NPL (140661B) | microprogram function |
| `DNOBY` | `102` | `*AAX DNOBY-TODF; LDDTX` | MP-P2-N500.NPL (140636B) | number of bytes, double word; at most 4000B (EC174 if more) |
| `DMAXB` | `102` | `*AAX DMAXB; LDDTX` | MP-P2-N500.NPL (141074B) | maximum number of bytes, double word; at most 4000B |
| `5FYLLE` | `114` | `X:=IBMWNDMESS.5FYLLE` | RP-P2-N500.NPL (130264B) | byte pointer while characters are moved |
| `ABUFA` | `140` | see `N100A` | MP-P2-N500.NPL (140675B) | ND-100 physical address of the buffer |
| `TODF` | `142` | `*AAX TODF; STATX` | MP-P2-N500.NPL (140631B) | output datafield |
| `SPFLA` | `143` | `*AAX SPFLA-N100A; STATX` | MP-P2-N500.NPL (140701B) | where SINTRAN goes on; here the address of `STTDRIV` |
| `XADPR` | `144` | `*AAX XADPR; STATX` | RP-P2-N500.NPL (131357B) | address of the process descriptor |
| `PLINK` | `147` | `*AAX PLINK; STATX` | MP-P2-N500.NPL (140566B) | link between a process's messages |
| `5MSFL` | `177777` (-1) | `*AAX 5MSFL; LDATX`, `A BONE 5ITMQUEUE; *STATX` | MP-P2-N500.NPL (140612B) | message flags |
| `5PRIO` | `177773` (-5) | `*AAX 5PRIO; STATX` | RP-P2-N500.NPL (131421B) | priority; 77777 is the highest |
| `5CPUN` | `177772` (-6) | `*AAX 5CPUN; STATX` | RP-P2-N500.NPL (131520B) | CPU number |

The numbers in brackets are the octal addresses printed at the left of the source lines.

The same offset can have two names: `NRBYT`, `MCNO` and `FUNCV` are all 13B, and `KFLIP` is 11B like `N100A`. Which name holds
depends on what the message is used for at that moment. That `LINK` is a link to the *next* message, and `PLINK` a link inside one process,
is read from the code around them, not from a description.

## Values

| Symbol | Value | What it is |
|---|---|---|
| `55MESSIZE` | `200` | length of a message block in words (128 decimal) |
| `5PRDSIZE` | `10` | length of a process descriptor in words |
| `5ITMQUEUE` | `6` | bit number in `5MSFL`: the message is in the queue |
| `5SYSRES` | `14` | bit number in `5MSFL`, set for SINTRAN's own messages |
| `MSGN500` | `1` | status: message to the ND-500 |
| `WAITING` | `2` | status: the ND-500 is working on it |
| `ANSWER` | `3` | status: answer |
| `5ERANSWER` | `4` | status: answer with error |
| `3RMED` / `3WMED` | `10` / `11` | microprogram function: read / write data memory |
| `3START` | `23` | microprogram function: start |
| `3RPREG` | `44` | microprogram function: read the P-register |
| `3RMICV` | `1` | microprogram function: read the microprogram version |
| `EC174` | `174` | error code given to `EMONICO` when the byte count is too large |

The words in the third column for the four status values come from their names and from how the code uses them.

## Not known from this source

- What the words without a name here hold.
- The value of `EC175` (not in the L07 symbol lists).
