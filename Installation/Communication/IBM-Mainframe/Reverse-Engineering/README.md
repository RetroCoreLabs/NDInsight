# SNA-3270-SW-C032:PROG - reverse engineering copies

Two copies of the same-named SINTRAN program, extracted read-only from NDFS hard-disk
images with the ndfs Python library (no parity change: a :PROG is a binary).
The name suggests an SNA 3270 emulator. UNVERIFIED: nothing has been opened or analysed yet.

| File here | Taken from | SINTRAN user | Size (bytes) | NDFS pages used | SHA-256 |
|---|---|---|---|---|---|
| SNA-3270-SW-C032-UTILITY.PROG | tor-disk.img | UTILITY | 249,856 | 119 | 017df59d8ccbe4aca483f45f2656b2adab32615cb4e1812e29e25ef6f473ee58 |
| SNA-3270-SW-C032-RONNY.PROG | COPYTEST.IMG | RONNY | 249,856 | 87 | aea1197ef17c0de8bfca3e884068f46a47ea23714db3f939a72f0ac9f9addcf5 |

The UTILITY copy is byte-identical on eight disk images. The two files have the same size
but different bytes, and different page counts on disk (119 against 87); why is not known.

Source of trust (Ronny, 2026-11-22): `tor-disk.img` is a safe source, so the UTILITY copy is
the one to analyse. The RONNY copy from COPYTEST.IMG has the same size but its last 19
pages (pages 103 to 121 of 2048 bytes) are all zeros where the UTILITY copy has data, so
it looks like the UTILITY file with its tail blanked (a reading of the pattern, not proved).
Dates and version tag are identical on both (created 1989-07-21 15:54:12, tag C032), so
neither is newer.

The hub page is [../README.md](../README.md).

## First look at what it depends on (2026-11-22)

Method: listed every file of the same user on `tor-disk.img`, and read the printable text
inside the UTILITY copy with the top bit of each byte cleared. These are readings of text
strings, not of the code; what the code does with them is NOT yet established.

What the text says the program is:
- Offset 0x40 holds the name `OS-CONNECT-TO:PROG` and offset 0x210 holds `SNA-3270-SW-C03`.
  So it was built under another program name first (UNVERIFIED reason).
- The on-screen text is Swedish (`-SW-` in the name). It contains an "SNA 3270 Operator
  Guide", a list of keys (CLR, ERASE FIELD, EOF, ATTENTION, FIELD MARK, SKIFT/F2 ...), an
  ASCII/EBCDIC table, "LU-SSCP session" messages and a summary of IBM "Sense" codes.
- It talks to a separate **"SNA Gateway module"** and reports its status codes. Error
  text names XMSG and XROUT errors, so the link to the gateway runs over XMSG.

Names inside it that point at other files or programs:

| Text at | Name | On tor-disk.img? |
|---|---|---|
| 0x28440 | `SNAGATE1` (looks like the name of the gateway, not checked) | No file by this name |
| 0x28440 | `UE-ERMSG-EN-C` (error-message data base) | `(SYSTEM)UE-ERMSG-EN-C09:ERR`, 311,808 bytes, 1988-08-02. Swedish twin: `UE-ERMSG-SW-C09:ERR` |
| 0x28440 | `SNA-3270-EN-C` (a second data base) | No file by this name |
| 0x3bd38 | `DDBTABLES-` ... `:VTM` (terminal tables, version part blank in the text) | `(SYSTEM)DDBTABLES-C07, D07, E09, G03:VTM` and `G04:NEW` |

The gateway module itself was not found: no file with SNA or 3270 in its name exists on
any of the 41 images listed earlier. Files saved on the same disk within six minutes of the
emulator (1989-07-21 15:47 to 15:54) are `COS-DEF-PRI-D104:MODE`, `ZST0001B:PROG` and
`XDA0002:BPUN` (82,053 bytes). Whether `XDA0002` or `ZST0001B` has anything to do with
SNA is NOT known - only the timestamps point at them.

Also on the same user, probably related only by being the same product family: the XMSG
programs (`XMSG-IN-L03`, `XMSG-COMMAND-L03`, ...), `KBS-PAD-GATE-A00:PROG` and `XCL001FD:PROG`.
