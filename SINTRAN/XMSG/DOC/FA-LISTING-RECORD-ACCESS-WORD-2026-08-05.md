# What a COSMOS file server sends for a remote LIST-FILES

The records in a remote listing field by field, and which request each of them answers. Measured in `capture-list-files.txt` and
`capture-read.txt` in [captures/FA-READ-WRITE-2026-08-04/](captures/FA-READ-WRITE-2026-08-04/), a listing of 49 files of D102 by D100, and with a
server in software that D100 listed. The layout of the object entry on disc is in
[object-entry.md](../../Filesystem/on-disk-format/object-entry.md).

---

## 1. The client says which entry it wants

A listing is not a walk in which every answer is the next file. Each request names what it asks for. Requests and answers, paired by the
session byte:

```
sess  request  reply  carries
 80    112 B    18 B  ReserveFileEntry
 81    100 B    98 B  FILE  SINTRAN
 82     32 B    70 B  PACK  PACK-ONE
 83     32 B    40 B  USER  SYSTEM
 84    100 B    98 B  FILE  MACM-AREA
 85    100 B    98 B  FILE  SEGFIL0
```

The fourth tagged word of the request tells them apart:

| sub-function | asks for | reply |
| --- | --- | --- |
| `92 0078` | the next FILE entry | 98 bytes, `B0 40` record |
| `92 00A4` | the DIRECTORY entry | 70 bytes, `B0 2A` record |
| `92 008C` | the USER entry | 40 bytes, `8C 12 B0 10` name string |

The two short requests come right after the first file. Their answers give the directory and the user in
`D103.(PACK-ONE:SYSTEM)HELLO:TXT;1`. They do not count in the walk: the files have the ordinals 0, 1, 2 without a gap. A server that answers
these two with file records makes D100 give up after the second entry, without an error message.

---

## 2. The file record

The answer is `8C 4B  A2 0000  A2 <ordinal>  A2 0001  B0 40` and then the 64 bytes of the object entry.

### Header word, bit 12

| bit 12 | max byte pointer | records |
| --- | --- | --- |
| set | a real byte count | 40 |
| clear | `0xFFFFFFFF` | 9 |

An ordinary file has `0x9000`. The bit may mean "the byte count is valid" or "the file has been written"; the records do not tell which.

### Bytes 22-25: next and previous version

Each is an object index; a file with one version points to itself. `@DUMP-OBJECT-ENTRY` in the System Supervisor manual
(ND-30.003.007) prints `000025 000025  POINTERS TO NEXT AND PREVIOUS VERSION` for entry 025.

### Bytes 26-27: the access word

```
bit 15 | bits 14-10 PUBLIC | bits 9-5 FRIEND | bits 4-0 OWN
```

Within a group: `D = 0x10`, `C = 0x08`, `A = 0x04`, `W = 0x02`, `R = 0x01`. The groups and their order are from the manuals; the letter for each
bit is **INFERRED**. The manuals are `Reference-Manuals/ND-860228-2-EN SINTRAN III Monitor Calls.md`, appendix C, and
`Operations/SINTRAN/ND-30.003.007 EN SINTRAN III System Supervisor.md`:

```
002377                 ACCESS WORD
000040                 OBJBL (BITS 017-014)/TEMP/L/M/A/C/I/S/P/T
000000                 DEVICE NUMBER
```

All 49 records:

| value | count | own | friend | public | which files |
| --- | --- | --- | --- | --- | --- |
| `0x04F7` | 40 | RWA+D | RWA | R | ordinary user files |
| `0x0007` | 3 | RWA | none | none | SINTRAN, MACM-AREA, MAILBOX - system files |
| `0x00E7` | 2 | RWA | RWA | none | SEGFIL0, RTFIL |
| `0x1CE7` | 2 | RWA | RWA | RWA | TERMINAL, FLOPPY-1 |
| `0x18E7` | 1 | RWA | RWA | WA | LINE-PRINTER |
| `0x7FFF` | 1 | all | all | all | ENCOS-LOAD-0-B01:LIST |

A record with access 0 says that nobody, not even the owner, may read the file.

### Bytes 28-29: the attribute word

Bits 15-12 are the object block number, bits 8-0 the kind of file:

```
bit 8 temporary | bit 7 library | bit 6 magnetic tape | bit 5 allocated
bit 4 contiguous | bit 3 indexed | bit 2 spooling | bit 1 peripheral | bit 0 terminal
```

| value | count | meaning |
| --- | --- | --- |
| `0x0008` | 37 | indexed - an ordinary user file |
| `0x0020` | 3 | allocated - SINTRAN, MACM-AREA, SEGFIL0 |
| `0x0002` | 5 | peripheral |
| `0x0108` | 1 | indexed + temporary (SYSTEM-OUTPUT-1) |
| `0x0001`, `0x0010`, `0x0000` | 1 each | terminal; contiguous; MAILBOX |

### Bytes 34-35: the object index

It is the place of the entry in the directory, not its position in the listing. The two differ after a deleted entry:

```
walk position 45  =  LOAD-MODE:BATC     object index 0x0030 = 48
walk position 46  =  FTPULL:SYMB        object index 0x0033 = 51
```

### Bytes 40-51: dates

| Field | Bytes | zero in how many of 49 |
| --- | --- | --- |
| created | 40-43 | 0 |
| last opened for read | 44-47 | 17 |
| last opened for write | 48-51 | 9 |

The date format holds the years 1950 to 2013. A server with newer files has to choose a year inside that span.

### Bytes 60-63: the file pointer

```
attribute word 0x0008 (indexed)      ->  pointer 0x400078DA    x38
attribute word 0x0020 / 0x0002 / ... ->  pointer 0x000078DA    x11
```

Two bits of type (`01` indexed, `00` contiguous) and a page number of 30 bits. The type always agrees with the attribute word. The page number is
`0x78DA` on all 49 records, though the files are different; on a disc it differs (`0x400049F5` in the manual). So the server seems to put in
something else than the disc address (**INFERRED**). What it is, is not known.

---

## 3. The directory record and the user record

| Answer | What it is |
| --- | --- |
| `8C 2F  B0 2A <42 bytes>  A2 0001` | the directory entry, `PACK-ONE` |
| `8C 12  B0 10 <16 bytes>` | the user name |

```
 0- 9  D0 01 02 40 00 00 05 40 00 00     preamble, five words - UNDECODED
10-25  "PACK-ONE" 27 then zeros          16-byte name, 0x27 terminated
26-29  40 00 48 FC                       block pointer, type 01 = indexed
30-33  40 00 48 FE                       block pointer, type 01 = indexed
34-37  00 00 48 24                       ?
38-41  00 00 34 7E                       ?  (a second capture reads 00 00 3F D2 here)
```

Parts of it are leftovers: see [COS-FA-SERV-E04-Analysis.md](COSMOS-RE/Analysis/COS-FA-SERV-E04-Analysis.md), section 8.

The user name is `"SYSTEM" 27` and then `40 00 00 "PACK-O"`. What stands after the `27` is left over from something else.

---

## 4. The tags

The server's own reader, `ram:0x7d01` in `COS-FA-SERV-E04.PROG`, gives the rule:

```
bit 7 CLEAR       -> END OF STREAM
class = (tag & 0x70) >> 4
class 1..7 : length = tag & 0x0F,  a nibble of 0 escapes to the next byte
class 0    : subtype = tag & 0x17  (NOT a length), length ALWAYS escaped
escape byte 0x80 -> the length is in the byte after it
```

So `B0 40` and `B0 2A` are the same tag, a string of bytes with its length after it: 64 and 42. What kind of record it is shows only from its
length and from the request. The format is like BER but is not BER. ND's manuals do not describe it; "QFORM" in the SINTRAN III Communication
Guide (4.6.1) is something else, a language for terminal output.

---

## 5. The message that ends a conversation: `0x078x`

Three values were seen in the same place, with the same ten bytes:

- `0x0782` between two SINTRAN machines, at the end of a full listing;
- `0x0781` from D100 when it gave up on the way;
- `0x0788` from D100 after a listing that ran to its end.

What the low digit means is not known. The message has no operation and no sequence number, so a server must not treat it as a request. A
server that answered `0x0788` with an error made D100 connect once more.
