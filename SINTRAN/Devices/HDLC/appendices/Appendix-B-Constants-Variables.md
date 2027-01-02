# Appendix B: Constants and Variables Reference


# HDLC DMA Operations

**DMA descriptor structure and buffer management for SINTRAN HDLC**

---

## DMA Descriptor LKEY Field Structure

The LKEY field (16 bits) in DMA descriptors controls both buffer status and COM5025 chip operations:

```
Bits 15-11: Extended control/reserved
Bits 10-8:  Key: block status (Empty/Full/ToTransmit/Transmitted/New list)
Bits 7-0:   COM5025 register value (direct chip control)
```

### Block Status Encoding (Bits 10-8)

| Bits | Octal | Hex | Status | Usage |
|:----:|:-----:|:---:|:-------|:------|
| 010 | 1000 | 0x0200 | **Empty Receiver Block** | Available for incoming data |
| 011 | 1400 | 0x0300 | **Full Receiver Block** | Contains received data |
| 100 | 2000 | 0x0400 | **Block to Transmit** | Ready for transmission |
| 101 | 2400 | 0x0500 | **Transmitted Block** | Transmission complete |
| 110 | 3000 | 0x0600 | **New List Pointer** | Chain to next list |

Legal keys for the receiver are 1000 and 3000, for the transmitter 2000 and 3000. All other values mean "list empty" (ND-12.018.01, appendix "HDLC DMA list structure").
Bit 8 is set by the DMA part when it is done with the block (`XBLDN`).

### COM5025 Control Bits (Bits 7-0)

| Bit | Name | Effect |
|:---:|:-----|:-------|
| 0 | **TSOM** | Transmit Start of Message - generate opening FLAG |
| 1 | **TEOM** | Transmit End of Message - generate closing FLAG + CRC |
| 2 | **TABORT** | Transmit Abort - send ABORT sequence |
| 3 | **TGA** | Transmit Go Ahead - send GA character |
