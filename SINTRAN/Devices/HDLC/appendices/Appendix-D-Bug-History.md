# Appendix D: Two fields that are easy to misread - HX21S and LKEY

Two constants in the SINTRAN HDLC driver look like something else than they are. This page tells what they mean. The
values are from `SINTRAN/NPL-SOURCE/SYMBOLS/J/SYMBOL-2-LIST.SYMB.TXT`, the code from
`SINTRAN/NPL-SOURCE/NPL/MP-P2-HDLC-DRIV.NPL`.

## 1. HX21S is a bit number, not a mask

```assembly
HX21S = 000016₈ = 14 decimal = bit position 14
IF A BIT HX21S THEN    % Means: "IF bit 14 in register A is 1 THEN"
```

It is easy to read 000016₈ as the mask 0x000E and think that the code tests bits 1, 2 and 3 (status available,
receiver active, flag received). It tests bit 14, the X.21 clear indication (X21S).

The code around it (HIINT, lines 343-351):

```assembly
IF A/\ HX21M >< 0 THEN           % X.21 error detected (bits 13-14)
   ...
   IF A BIT HX21S THEN           % IF bit 14 (X21S Clear) is set
      HASTAT BONE BLDON=:HASTAT  % set block done, to terminate
      ...
   FI
FI
```

The same test in C#:

```csharp
if ((rrts & 0x4000) != 0)  // bit 14, X21S Clear
{
    // X.21 Clear Indication detected - terminate connection
    setBlockDone();
}
```

| Constant | Value (octal) | Kind | Meaning |
|---|---|---|---|
| `HX21M` | 060000 | mask | bits 13 and 14 |
| `HX21D` | 000015 | bit number | bit 13, X.21 data error |
| `HX21S` | 000016 | bit number | bit 14, X.21 clear indication |
| `BLDON`, `XBLDN` | 000010 | bit number | bit 8, block done |
| `EMTY` | 004000 | mask | bit 11, list empty |
| `SILFO` | 100000 | mask | bit 15, illegal key or format |
| `TXUND` | 000002 | mask | bit 1, transmitter underrun |

## 2. The low 8 bits of LKEY are COM5025 register bits

LKEY is the first word of each entry in the DMA list. Its high part says what kind of block it is. Its **low 8 bits are
register bits of the COM5025 chip**: in a transmit block they are written to the chip, in a receive block they come from
it. The HDLC manual (ND-12.018) calls this part the dataflow control (transmit) and receiver dataflow status (receive).

```text
Bits 10-8  block control, as an octal value of the whole word:
           1000 empty receiver block      1400 full receiver block
           2000 block to be transmitted   2400 already transmitted block
           3000 new list pointer
Bits 7-0   COM5025 register bits (TSOM, TEOM on transmit; RSOM, REOM on receive)
```

Example, `FSERM = 002003₈ = 0x0403`:

```text
0000 0100 0000 0011
      │││        └┴─ 003: COM5025 TSOM (bit 0) + TEOM (bit 1) = complete frame
      └┴┴─ bits 10-8 = 100: block to be transmitted
```

A whole received frame in one block gives 1403₈: full receiver block, start and end of message.
