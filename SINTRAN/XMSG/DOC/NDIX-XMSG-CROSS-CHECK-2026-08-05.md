# NDIX-C as a second XMSG client: what it confirms, and where it differs

NDIX-C is a Unix for the ND-500 that talks XMSG. Its source (1987-88) is not in this repository; paths such as `kernel/MASTER/if/xmsg.h`
are inside that source. It is an independent client, so it is a good check on what was read from captures.

Where NDIX and ND's own include files disagree, ND's files are right. They are `XMSG-PL-VALUES-L.INCL` and `XMSG-VALUES-L.SYMB` in
`SINTRAN/XMSG/nd-files/`.

## 0. Where the XMSG material is in NDIX-C

- `kernel/MASTER/if/xmsg.h`: function codes, option masks, XROUT services and error codes, as **C octal literals**. `060` is **48**.
  `XFRRE 051` = 41 and `XETHER 055` = 45 agree with ND's table when read that way.
- `baseline/bin/cps/`: a complete `*XFTRA` file-transfer client (`xmsg.c`; `sucps.c` is a second copy of the code).
- `kernel/MASTER/if/xg.c`: the driver.
- `kernel/MASTER/machine/if.h`: the call packets between the ND-500 and its front end.

## 1. What NDIX confirms

### 1a. The `*XFTRA` parameters and their order

`baseline/bin/cps/xmsg.c:493-547` sends the parameters in this order:

```
1, 2, 12, 13, 8, 9, 10, 11
```

That is the order in a capture of SINTRAN's own client:
[XMSG-XFTRA-FILE-TRANSFER-REQUEST-CAPTURED-2026-07-28.md](XMSG-XFTRA-FILE-TRANSFER-REQUEST-CAPTURED-2026-07-28.md).

### 1b. The file type is always sent

`xmsg.c:504`:

```
 * i) type must be specified (protocol doc. is WRONG)
```

When the user names no type, `cps` sends `"symb"` (`xmsg.c:517`). The capture of SINTRAN's client has parameter 9 = `SYMB` even though the
name already contains `:BATC`.

### 1c. The password

`xmsg.c:324-333` makes letters upper case (guarded by `islower`), then rotates a 16-bit sum by 3, then adds the character. The rotation is
`asm("h shr r3,$3")`. On the ND-500 that is a **rotate left** by 3. From `ND-05.009.4 EN ND-500 Reference Manual` section 10.26:

> "A rotational shift is performed on the byte, halfword or word operand. `<shiftcount>` is
> interpreted as a signed byte. **Positive `<shiftcount>` implies left shift**, negative
> implies right shift."

`H SHR` is the halfword (16-bit) form. With ND-100 habits one reads `SHR` as "shift right", which is wrong here. The result fits a real
case: `ORANGE` gives `0x382A`; a shift right by 3 would give `0x004F`.

## 2. What parameters 10, 11 and 13 of an `*XFTRA` request are

| Param | Meaning | Evidence in NDIX |
|---|---|---|
| 10 | transfer block size in bytes, `FSIZ` = 1024 | `sucps.c:56`, `xmsg.c:42`, used at `xmsg.c:544` |
| 11 | the **operation**, `ioflg+1`: **1 = read, 2 = write** | `xmsg.c:546`; `xmsg.c:549`, where `!ioflg` is the case that checks the length of the source file |
| 13 | the **password**, in the form of section 1c | `xmsg.c:499`, declared `/* default passwd */` at `xmsg.c:148`, set at `xmsg.c:333` |

In the capture, parameter 11 is 2 for a `COPY-FILE` that writes to the remote system, and parameter 13 is 0 for a user without password.
Parameter 11 is also the operation in
[XMSG-APPEND-REMOTE-BATCH-CAPTURED-2026-07-31.md](XMSG-APPEND-REMOTE-BATCH-CAPTURED-2026-07-31.md).

## 3. Where NDIX differs

### 3a. Function 48 is the end marker of ND's table

`xmsg.h:97` defines `XFRREN 060` = 48, "receive and read message (don't wait)". ND's source:

```
XMSG-PL-VALUES-L.INCL:61   CONSTANT X5FUN=48  % == END MARKER == LEAVE ME HERE PLEASE
XMSG-VALUES-L.SYMB:64      SYMBOL   X5FUN=48  % == END MARKER == LEAVE ME HERE PLEASE
```

The M version also stops at `XFGSM=47`. Why NDIX uses a code that ND calls the end of the table is not known. See also
[NDIX-XMSG-VS-SINTRAN-ETHII-CROSSCHECK-FINDINGS-2026-08-08.md](NDIX-XMSG-VS-SINTRAN-ETHII-CROSSCHECK-FINDINGS-2026-08-08.md), section 2.

### 3b. `XETHER`

`xmsg.h:96` calls 45 `XETHER`, "special Ethernet call". ND calls it `XFSFM`, "Send message via specified link/netserver". Sending via a
given netserver is what NDIX uses it for.

### 3c. `XFWAK`

ND's `XMSG-PL-VALUES-L.INCL` gives `XFWAK=14`, a **bit number**: "In XFRCV/PST/GST/RRH/RRE: Wake up task on status change".
`xmsg.h:112` in NDIX gives `XFWAK 0x8000`, the same mask as its `XFWTF` at `xmsg.h:103`. Whether that is an error is not known. The file
uses the same bit for different functions in other places: `0x1000` is `XFBNC`, `XFRES` and `XFRMR` (`xmsg.h:107-109`), and `0x2000` is
`XFRRO` and `XFHIP` (`xmsg.h:110-111`).

### 3d. Three error names

`xmsg.h` gives -8 = `XEISP`, -15 = `XECRA`, -28 = `XELOK`. ND's L include gives -8 = `XEIRT`, -15 = `XEBNC`, -28 = `XEDRI`.

### 3e. The order for a quoted new file

`xmsg.c:502-507` says that for a **quoted new file** the closing `"` goes before the file type, and `xmsg.c:520-536` sends parameter 9
first (`:531`), then parameter 8 (`:534`). SINTRAN's own client does the opposite: parameter 8 first, with the quotes around name and type
together, as `"XMSG-COPY:BATC"`. So this is a way around something in the NDIX client, not a rule of the protocol.

## 5. What NDIX cannot tell

- **Nothing about the link.** NDIX reaches the network only through the ND-100's XMSG. Headers, checksum and fragments are in
  [XMSG-PROTOCOL.md](XMSG-PROTOCOL.md).
- **What `xpara` holds.** It is a 512-byte area, 64 bytes (32 ND-100 words) per XMSG subdevice, whose address is given once. Nothing in
  NDIX reads or writes it. What the ND-100 puts there is not known.

## 6. Not checked line by line

These were seen in NDIX-C but not read closely:

- the sequence of calls in `xg.c`, the ring buffers and their fixed addresses
- the field offsets of the call packets in `machine/if.h`
- the error numbers `XMXE = 16896 + |code|` in a recovered `/usr/include/xmsgerror.h`
- the framing of the `*XFTRA` data: request codes 65 / 66 / 67, writes of always 1030 bytes, the highest byte pointer sent in the close
