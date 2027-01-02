# Appendix A: How the SINTRAN HDLC driver reads the status registers

The tests the HDLC driver makes on the transmitter status (RTTS) and the receiver status (RRTS), as pseudocode. They are
read from `SINTRAN/NPL-SOURCE/NPL/MP-P2-HDLC-DRIV.NPL`; line numbers below are in that file. The constants are in
`SINTRAN/NPL-SOURCE/SYMBOLS/J/SYMBOL-2-LIST.SYMB.TXT`. Numbers in NPL are octal.

What this means for a model of the interface is in
[Emulator-Implementation-Guide.md](../implementation/Emulator-Implementation-Guide.md).

## Constants

| Symbol | Octal | Hex | Meaning |
|---|---|---|---|
| `TXUND` | 000002 | 0x0002 | RTTS bit 1, transmitter underrun |
| `SILFO` | 100000 | 0x8000 | RTTS bit 15, illegal key or format |
| `EMTY` | 004000 | 0x0800 | RRTS bit 11, list empty |
| `HX21M` | 060000 | 0x6000 | RRTS bits 13 and 14, the X.21 errors |
| `HX21D` | 000015 | - | bit **number** 13, X.21 data error |
| `HX21S` | 000016 | - | bit **number** 14, X.21 clear indication |
| `BLDON` | 000010 | - | bit **number** 8 in the status, block done |
| `XBLDN` | 000010 | - | bit **number** 8 in LKEY, block done |
| `LMASK` | 060377 | 0x60FF | the bits of LKEY that are tested for a good frame |
| `ERB` | 001000 | 0x0200 | LKEY of an empty receiver block |
| `NLP` | 003000 | 0x0600 | LKEY of a new list pointer |
| `FSERM` | 002003 | 0x0403 | LKEY of one block to send, which is a whole frame |

`IF A BIT HX21S` tests the bit with that number. `IF A/\ HX21M` tests with the value as a mask.

## Transmit

```text
Start (XHMST, lines 184-189):
    LKEY of the block = FSERM                          ; line 176
    WDMA = address of the list
    WDCR = 2000 (octal), plus the bank bits            ; start the transmitter
    wait until RDCR shows the command is taken
    WTTC = 1134 (octal) + CMODI
    ACTSW = 1, start the timer, wait for interrupt (ID12, level 12)

Interrupt (HOINT, line 215):
    timer = 0
    HASTAT = RTTS                                      ; read once, then the saved copy is used
    if ACTSW = 0: count a dummy interrupt, wait again
    ACTSW = 0
    if (HASTAT and (SILFO + TXUND)) = 0                ; line 234, mask 0x8002
        the frame is sent: status 0 to the user
    else
        status HASTAT to the user, count the error, error EUND
```

## Receive

```text
Interrupt (HIINT, line 340; the receiver waits on level 13):
    HASTAT = RRTS                                      ; read once, then the saved copy is used
    if ACTSW = 0: count a dummy interrupt, enable again
    if (HASTAT and HX21M) not 0                        ; line 343, X.21 error
        save the status bits in LKEY of the current block
        if bit HX21S (14) is set                       ; line 347, X.21 clear indication
            set block done in HASTAT and in LKEY, so that the block is finished
    if (HASTAT and EMTY) not 0                         ; line 352, no receive buffers left
        ACTSW = 0                                      ; the device has stopped
        STPCNT = STPCNT + 1
        save a copy of the list keys

For each block in the list (MORE, line 370):
    if bit XBLDN (8) in LKEY is 0                      ; line 372, no more filled blocks
        if LKEY = ERB: start the receiver again if it stopped, and enable
        leave
    if (LKEY and LMASK) = 3                            ; line 391, start and end of frame, no error
        status 0 to the user
    else
        error EX21 if bit 14 is set, otherwise error EINP
        status LKEY to the user, count the error
    clear LKEY and give the message to the user
    take the next block; at NLP go back to the start of the list
```

This DMA driver does not test RRTS bit 0, data available. The HASP modem driver, which reads one character at a time, does:
`IF A NBIT 0 OR A/\60000><0` at line 377 of `MP-P2-HASP-ETC.NPL` takes the "no data or X.21 error" way.
