# Error 243B at `@ENTER-DIRECTORY` on a SCSI disc, and what the disc must answer

What error 243B ("APPROACHING END OF ACCOUNTING FILE") means when a SCSI disc is mounted, which error codes the SCSI driver gives, how
the mount reads page 0, and which sizes the disc has to report. For SINTRAN III VSX/500 L07. The whole mount, step by step:
[SCSI-ENTER-DIRECTORY-COMPLETE.md](../Devices/SCSI/SCSI-ENTER-DIRECTORY-COMPLETE.md) and [`code-logic/enter-directory.md`](code-logic/enter-directory.md).

**In short:** the mount divides the disc size with the `RDIV` instruction. The quotient can be larger than 32767, which is a valid
result for `RDIV`. If it comes out as 0 the mount stops with 243B before it reads page 0. So on an emulator whose `RDIV`
takes a quotient above 32767 as an overflow and writes nothing, `@ENTER-DIRECTORY ,,DISC-SCSI-1,0` fails with the text about the accounting file, although accounting has nothing to
do with it. The microcode of `RDIV` is in [scsi-control-record-and-mount-math.md](../Devices/SCSI/scsi-control-record-and-mount-math.md) section 5.

All numbers octal unless marked. Grading: **VERIFIED** = kernel/source/disk bytes
prove it; **INFERRED** = strong reasoning, not byte-proven; **OPEN** = not known.

The addresses `SCDTS` (62107B) and `SCSID` (62217B) are the L07 ones. The code tables in section 2 are read from the NPL source, which is a
*different revision* than L: INFERRED for L07.

---

## 1. Error 243B has two sources

243B = 163 decimal. The error table (`Reference-Manuals/ND-60.128.5 EN SINTRAN III Reference
Manual.md`, and `Developer/MON/Monitor Calls.md`):

```
| Octal | Decimal | Message                            |
| 242   | 162     | Segment not fixed                  |
| 243   | 163     | Approaching end of accounting file |
| 244   | 164     | Accounting file full               |
| 245   | 165     | No more unused spooling files ...  |
```

**In the mount. VERIFIED (L07 bytes, `006-S3FS`).** The size check at 037445B-037472B (in the routine `GSSIZ`) divides the disc size by a
factor and stops with 243B if the quotient is 0:

```
037457  141660   RDIV ST
037460  004413   STA ,B 13
037461  044420   LDA ,B 20
037462  144015   SWAP SD DA
037463  141660   RDIV ST            ; quotient above 32767 on a large disc
037464  004414   STA ,B 14
037465  024413   LDD ,B 13
037466  131405   JAF 5              ; -> 037473, go on
037467  140001   SKP IF DD EQL 0
037470  124003   JMP 3              ; -> 037473, go on
037471  044071   LDA 71             ; [037562] = 000243
037472  124052   JMP 52             ; -> 037544
```

The number is the code for "approaching end of accounting file", so that is the text on the terminal. That the check is meant to
refuse an impossible disc size is INFERRED.

**In the accounting program. VERIFIED (NPL).** `SINTRAN/NPL-SOURCE/NPL/RP-P2-ACCRT.NPL`:

```
123125  %   CHECK THAT THERE IS ROOM IN THE ACCOUNTS:DATA FILE ...
123125          IF NMBR > RMAX THEN            % ACCOUNTS:DATA FILE FULL
123131             244=:ERFL; GO FAR SUIT6     % 244B = "accounting file full"
123142          ELSE
123143             IF A > DMAX THEN            % passed the WARNING threshold
123146                243=:ERFL                % 243B = "approaching end ..."
123150             FI
123150          FI
...
123341          *MON 2RTEX                     % RT EXIT  (this is an RT program)
```

This RT program runs at **logout** and adds a record to `ACCOUNTS:DATA`. It warns when the number of records is above the
limit (default 1000, per `Reference-Manuals/ND-10315B SINTRAN III
ACCOUNTING SYSTEM.md` and `Operations/SINTRAN/ND-30.003.007 EN SINTRAN III
System Supervisor.md`). The manuals say the message comes **"on the terminal at every log out
whilst accounting is running"** (ND-10315B line 511; ND-60.128.5 line 5310), and only if accounting was started
(`@INIT-ACCOUNTING` / `@START-ACCOUNTING`). `ENTER-DIRECTORY` does not use it.

---

## 2. The error codes of the SCSI driver

The SCSI driver's **internal** error codes are small T-register values (they are
**not** the 2xxB user codes):

`SINTRAN/NPL-SOURCE/SYMBOLS/L07/FILSYS-SYMBOLS.SYMB.TXT`:

```
ILRCS=000002   NOLUN=000007   BADPA=000005   ILNOD=000006
```

They are translated to the **user-facing** SINTRAN error numbers by routine
**`SCDTS`** ("determine status", `SINTRAN/NPL-SOURCE/NPL/IP-P2-SCSI-DISK.NPL`
line 1010 / `s3vs-4.symb` 061511):

```
061514   X:=17/\A; X:=SCSTA(X)        % low 4 status bits -> code via SCSTA table
061526   IF D=TYPER THEN X:=240       % Illegal device type
061533   IF D=ILAOP THEN X:=201       % Illegal function code
061540   IF D=BADPA THEN X:=174       % Illegal parameter
061545   IF D=ILNOD OR D=NOLUN THEN X:=33    % No such logical unit
061555   IF D=COPNP THEN X:=3206      % Illegal request
061562   IF D=TRANE THEN X:=141       % Transfer error
061567   IF D=SBUSY THEN X:=3207      % Device busy
061574   IF D=RCONF THEN X:=3210      % Reservation conflict
061601   IF D=NESER THEN X:=3211      % Device do not answer
061606   ELSE          X:=232        % DEVICE ERROR  <-- default catch-all
```

A failed SCSI read of page 0 gives **232B "Device error"** (the default), or 141B "Transfer error", 33B "No such
logical unit", 240B "Illegal device type", 174B "Illegal parameter", or a code in the 32xxB
SCSI-status range. Two codes for sizes are in the same family: **252B "Not a multiple of hardware block size"** and **224B
"Incompatible device sizes."**

---

## 3. The `ENTER-DIRECTORY` -> page-0 read path (`CHDSI`)

Segment `006-S3FS`, load address **26000B**
(`tools/sintran-segment-carver/versions/L-VSX-500/segments/006-S3FS.bin`; listing
`.../re/segments-ref/006-S3FS/006-S3FS.asm`). VERIFIED addresses:

- **`CHDSI` = 37763B** - enter/validate a directory.
- **`RXDIR` = 37643B** - read the 8-word extended-info block from page 0.
- **`WXDIR` = 37702B** - recompute checksum + write the block back.
- **`REENB` = 40162B** - clear the "entered" flag on release.

`CHDSI` reads page-0 word **1750B** (byte **2000** / `0x07D0`) - the 8-word
extended-info block - then the 32-byte master block at word **1760B** (byte
**2016** / `0x07E0`). Page 0 = **1024 words = 2048 bytes**, big-endian
([`on-disk-format/extended-info-block.md`](on-disk-format/extended-info-block.md),
[`on-disk-format/directory-label.md`](on-disk-format/directory-label.md)).

**A bad or zero checksum does not stop the mount** (VERIFIED, [`NDFS-VALIDATION.md`](NDFS-VALIDATION.md)
Q1/Q7): `CHDSI` **zeroes and rebuilds** the extended-info block (writes the geometry-derived
capacity into words 1756-1757B, stamps the owner system number + "entered" flag
bit 15, recomputes the checksum via `WXDIR`, and writes it back). Two things follow:

- A page-0 read that returns **garbage** gives a **write**, not a checksum error. An error then comes from that write, or later.
- `CHDSI` also compares the stored page capacity (words 1756-1757B) against a
  size it derives from the unit datafield, which is
  filled from SCSI **READ CAPACITY**. A wrong READ CAPACITY value is written to the disc in a rebuild. (The compare is VERIFIED in
  NDFS-VALIDATION Q3; the error code when the sizes differ is **OPEN**.)

The read goes through the mass-storage layer to the
SCSI driver as an ordinary page read of one page (1024
words = 2048 bytes) at page 0. An error in
that read comes back through `SCDTS` (section 2).

---

## 4. SCSI page <-> sector geometry the driver requires

**VERIFIED from `SINTRAN/NPL-SOURCE/NPL/IP-P2-SCSI-DISK.NPL`.** The driver
takes the sizes from READ CAPACITY, but it is built around a **1024-byte
logical block**:

- **MODE SELECT sets the drive to 1024-byte blocks** (line 556):
  ```
  057574   2000; *STATX 50        % BLOCK SIZE 1024 BYTES   (2000B = 1024 dec)
  ```
- The direct-access "record size" base is **1024 bytes** (lines 1267/1270,
  `X:=12` octal = **10** decimal = log2(1024)):
  ```
  062425   X:=12                  % RECORD SIZE 1024 BYTES  (direct-access disk)
  ```
- It issues **READ CAPACITY** (opcode `22400`B) to learn the actual block size
  (lines 1234-1237, `INQUI`/geometry init), stores it in `SURSZ`, and builds
  three **shift instructions** `SUSI1/SUSI2/SUSI3` (`*EXR SA`/`*EXR ST`) that
  scale between ND page/word/byte quantities and SCSI **LBA + block count**:
  ```
  062434   IF X=:D>1 THEN         % X starts = 10 (log2 of the 1024-byte base)
  062444   DO WHILE A NBIT 0      % shift the reported block size right ...
  062446      X-1; A SHZ -1       % ... decrementing X per bit
  062450   OD
  062451   IF A><1 GO FAR RSZER   % block size NOT a power of 2 -> ILLEGAL RECORD SIZE
  062454   D-X; IF X<0 THEN X:=0 FI   % byte-and-record shift
  062460   SUSI3; X\/A=:SUSI1; A\/D=:SUSI3   % build the shift instructions
  ```
- The READ command builder (lines 1480-1533) uses those shifts to turn the ND
  amount/address into the SCSI byte count / LBA, and chooses **READ(6)** vs
  **READ(10)** ("10 byte format necessary" when the LBA or count overflows the
  6-byte fields, lines 1504/1533).

**What an emulated drive must do, therefore:**

1. **READ CAPACITY must return a power-of-two logical block size.** The driver
   is set up for **1024** bytes; 512 also works in the arithmetic, because the
   shift adapts. Any other size gives
   **ILRCS = 2 -> ILLEGAL RECORD SIZE** (line 062522 `RSZER: T:=ILRCS`).
2. **READ CAPACITY's block size and the READ data must agree.** If READ
   CAPACITY says 1024 but the READ delivers 512-byte sectors (or vice
   versa), page 0 comes from the wrong bytes.
3. **READ CAPACITY's last LBA must be right.** It feeds `CHDSI`'s
   capacity compare/rebuild (section 3).
4. One ND filesystem page = **2048 bytes = 2 x 1024-byte SCSI blocks = 4 x
   512-byte sectors.**
5. The data is **big-endian words**, and the SCSI status must be 0 (GOOD) after a clean read: the low 4 bits of the status word
   select the error code in `SCSTA`.
6. WRITE(6)/WRITE(10) to LBA 0 must work with the same sizes, because `CHDSI` writes page 0.

`SCDTS` does **not** list
`ILRCS`, so it becomes the default **232B** for the user.

---

## 5. Why a disc can boot and still not mount

The boot loads the boot area from low addresses with fixed parameters. It does
not use READ CAPACITY, the shift instructions, the master and
extended-info blocks, the size check of section 1, or `CHDSI`. `ENTER-DIRECTORY` uses all of them. (INFERRED.)

---

## 6. Sources

- Error table: `Reference-Manuals/ND-60.128.5 EN SINTRAN III Reference Manual.md`
  (243B/244B), `Developer/MON/Monitor Calls.md`.
- 243B in the mount: `tools/sintran-segment-carver/versions/L-VSX-500/re/segments-ref/006-S3FS/006-S3FS.asm`, 037445B-037472B and the word 037562B.
- 243B in accounting: `SINTRAN/NPL-SOURCE/NPL/RP-P2-ACCRT.NPL`
  (123146 `243=:ERFL`).
- SCSI error translation `SCDTS`: `SINTRAN/NPL-SOURCE/NPL/IP-P2-SCSI-DISK.NPL`
  (~line 1010) / `SINTRAN/NPL-SOURCE/s3vs-4.symb` 061511-061607.
- SCSI geometry / block size / READ CAPACITY / shift instructions / READ(6/10):
  `SINTRAN/NPL-SOURCE/NPL/IP-P2-SCSI-DISK.NPL` lines 556, 1234-1345, 1480-1533.
