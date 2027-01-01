# Object entry bytes 32-35 and the access word, from the ND manuals

What bytes 32-35 of a 64-byte object entry hold (the last reserving user, and the object index), and how the access word is divided, with the
manual lines and a real `@DUMP-OBJECT-ENTRY` listing that show it. Also the flag bits in bytes 0-1 and 28-29. The whole entry:
[`object-entry.md`](object-entry.md).

| bytes | field |
|------|---------|
| 32 | main directory index of the last reserving user |
| 33 | user index of the last reserving user |
| 34 | user index of the owner |
| 35 | object index inside the object block |
| 26-27 | access: public bits 14-10, friend 9-5, own 4-0, five bits each |

**VERIFIED** = two separate ND manuals say so, or a real dump shows it. INFERRED = the rest.

## 3. The sources

### 3.1 Appendix C of the Monitor Calls manual - a byte-indexed layout table

`Reference-Manuals\ND-860228-2-EN SINTRAN III Monitor Calls.md`
line 28839 opens `# APPENDIX C: FILE SYSTEM ENTRIES`. The object-entry table starts at
line 28896. This table is indexed in **BYTES**, not words - it says so in its column
header (`| BYTE | OBJECT INFORMATION |`) and its rows run 0:1 through 60:63, i.e. 64
bytes. Verbatim, the rows that matter:

```
| 0:1   | Various, bit 15: set if object entry in use.
          bit 14: set if currently opened for write.
          bit 13: set if file is reserved.
          bit 12: set if the file is modified.
          bit 10-0: terminal number of last user opening the file. 0 if opened by RT program. |
| 26:27 | File access, bit 14-9: public access
          bit 9-4: friend access.
          bit 4-0: own access. |
| 28:29 | Attributes, bit 15-12: object block number
          bit 8-0: logical file type
          bit 8: set if temporary file.  bit 7: set if library file.
          bit 8: set if magnetic-tape file. [OCR error, see 3.4]
          bit 5: set if allocated file.  bit 4: set if contiguous file.
          bit 3: set if indexed file.    bit 2: set if spooling file.
          bit 1: set if peripheral file. bit 0: set if terminal file. |
| 30:31 | Device number. |
| 32:33 | User index in main directory of reserving user. |
| 34:35 | Object index of this object entry. |
| 36:37 | Current open count. |
| 38:39 | Total open count. |
```

There is **no file-type code byte anywhere in the entry.**

### 3.2 The System Supervisor manual, appendix F.6 - the same entry, word-indexed

`Operations\SINTRAN\ND-30.003.007 EN SINTRAN III System Supervisor.md`
line 16149 `# F.6 Object Entry`. Its word table (line 16157 onward) is **OCR-damaged**:
the word-number column mixes octal and decimal, and the values `22B` and `24B` each
appear twice. Do not use that column. Two things in F.6 are clean and decisive:

Line 16155:

> Each user area can have up to 4096 files, divided into object blocks of 256 files
> each. That means each directory can have 256 user areas * 4096 files = 1,048,576 files.

Line 16247, the note on the version-pointer words:

```
### THE 3 FILE VERSION POINTERS:
| Bit No. |        |
| 15 8 7 0 | (Dec.) |
| User Index | Object Index |

- The object index is relative to the object block.
```

Line 16241, the note on the preceding word:

```
### LAST RESERVING USER:
| Bit No. |        |
| 15 8 7 0 |        |
```

and line 16169 names that word `LAST RESERVING USER`.

### 3.3 A real annotated `@DUMP-OBJECT-ENTRY` listing

Same file, lines 13697-13725. This is the strongest single piece of evidence: an
actual octal dump of `USER 000 OBJECT ENTRY 025` with ND's own per-word labels.
Reproduced in full:

```
110001                 U/W/R/M TERM. NO OF RESERVING USER
044105 047124 026515 047504 042447 000000 000000 000000
                    HENT-MODE
051531 046502         TYPE (SYMB)
000025 000025         POINTERS TO NEXT AND PREVIOUS VERSION
002377                 ACCESS WORD
000040                 OBJBL (BITS 017-014)/TEMP/L/M/A/C/I/S/P/T
000000                 DEVICE NUMBER
000000                 MAIN DIR INDEX / USER INDEX OF RESERVING USER
000025                 OBJECT INDEX OF THIS ENTRY
000001 000004         CURRENT AND TOTAL OPEN COUNT
106561 001127         DATE CREATED (1985.5.24 16.09.23)
110714 162713         LAST DATE OPENED FOR READ (1986.1.30 14.23.11)
110714 162713         LAST DATE OPENED FOR WRITE (1986.1.30 14.23.11)
000000 000001         PAGES IN FILE
000000 003015         MAX. BYTE POINTER
040000 044765         FILE POINTER
```

Count the words: 1 header + 8 name + 2 type + 2 version pointers + 1 access +
1 attributes + 1 device + **1 reserving user + 1 object index** + 2 open counts +
6 dates + 2 pages + 2 max byte pointer + 2 file pointer = 32 words = 64 bytes. The
word order matches Appendix C's byte order exactly, position for position.

### 3.4 What they give

**Q1 - bytes 34-35.** The word is the **object index of this object entry**, split
`[bit 15-8 = user index | bit 7-0 = object index relative to the object block]`.
**VERIFIED** - Appendix C line 28907 (`34:35 Object index of this object entry`) for
the field identity; System Supervisor line 16247 for the byte split; line 13707
for ND's own label on a real dump.

Byte 35 is the object index **within the 256-entry object block**, not a
number in the whole directory. The full file number that `@DUMP-OBJECT-ENTRY` asks for
(`FILE NO. (0-07777)`, line 13699, i.e. 0 to 4095) is
`objectBlockNumber * 256 + byte35`, where `objectBlockNumber` is bits 15-12 of the
attributes word at bytes 28-29 (Appendix C line 28903, and the dump label
`OBJBL (BITS 017-014)` at line 13705 - octal bits 17-14 are decimal bits 15-12).

The PACK-ONE bytes in `object-entry.md`
section 1 agree: SINTRAN has bytes 34-35 = `0000`, MACM-AREA = `0001`, SEGFIL0 = `0002`.
They are objects 0, 1 and 2 of user SYSTEM (user index 0, object block 0). The
version-pointer words at 22-25 hold the same values (`0000`/`0000`, `0001`/`0001`,
`0002`/`0002`), which is exactly the self-linked single-version chain the same
manual describes at line 13799 ("They should be set to the same value as this
version pointer").

**Q2 - byte 33.** It is the **user index of the reserving user**, the low half of the
`LAST RESERVING USER` word at bytes 32-33. **VERIFIED** as a field
(Appendix C line 28906; System Supervisor lines 16169 and 13707).

**Byte 32 is the main directory index of that reserving user.** The high/low split of
the word is **VERIFIED** (F.6 line 16241 shows the word divided at `15 8 7 0`; the
dump label at line 13707 is the two-part `MAIN DIR INDEX / USER INDEX OF RESERVING
USER`). Which half holds which is **INFERRED**: the same
Monitor Calls manual packs a directory/user index pair the same way for MON 215B and
216B - `LDT INDEX %Left byte: Dir index. Right byte: User index.`
(`Developer\MON\calls\215B_GetObjectEntry.yaml`, the `mac`
example). Left byte is the high byte. So byte 32 = directory index, byte 33 = user
index.

**Byte 32 is NOT a file-type code.** Neither manual has a file-type code byte
anywhere in the entry, and the annotated dump accounts for all 32 words with none
left over. See section 7.

**Q3 - the reserving user is stored on disc.** The word at
bytes 32-33, plus a flag - Appendix C, byte 0 bit 13 "set if file is
reserved" - plus F.6's own key at line 16197 (`R = Reserved peripheral file`).
F.6 names the field the *last* reserving user, so it is a
record of who reserved the file, not a lock. When SINTRAN clears it is not known.

**Q4 - the own-access field is 5 bits.**
The dump at line 13703 gives a real access word for a `:SYMB` file:
`002377` octal = 1279 decimal = `0 0100 1111 1111` binary.

| tier | bits | value | meaning |
|------|------|-------|---------|
| OWN | 4-0 | `11111` = 0x1F | R W A C D, all five |
| FRIEND | 9-5 | `00111` = 0x07 | R W A |
| PUBLIC | 14-10 | `00001` = 0x01 | R |

With 3 bits for the owner the
same word gives nothing sensible. The **user entry** friend table in the same Appendix C
(line 28866) has the same five bits: `bit 12 directory, bit 11 common, bit 10 append,
bit 9 write, bit 8 read` - relative to that field's base
`0=R, 1=W, 2=A, 3=C, 4=D`. So the order R/W/A/C/D is VERIFIED too.

Appendix C's own text for the access word ("bit 14-9 public, bit 9-4 friend, bit 4-0
own") is internally inconsistent - it overlaps at bits 9 and 4 and gives two 6-bit
fields. The tier boundaries 14-10 / 9-5 / 4-0 are what the arithmetic above
requires. Treat the manual's bit numbers here as OCR or typesetting damage.

### 3.5 Bytes 0-1, 28-29 and 56-59

**Bytes 0-1.** Appendix C line 28899
gives them: bit 15 in use, bit 14 open for write, bit 13 file reserved, bit 12 file
modified, bits 10-0 terminal number of the last user to open the file (0 if opened by
an RT program). This explains SEGFIL0's header `0x90` = bit 15 + bit 12 = in use +
modified. The dump listing confirms it live: header `110001` octal = `0x9001` -
identical high byte, plus terminal number 1 in the low bits. The other sample header
in the same manual, `150001` (line 13670) = `0xD001` = in use + open for write +
modified, terminal 1. **VERIFIED.**

**Bytes 28-29 (attributes).** Besides the flags in bits 7-0: **bits 15-12 = object block
number** and **bit 8 = temporary file**. Both manuals agree
(Appendix C line 28903; dump label `OBJBL (BITS 017-014)/TEMP/L/M/A/C/I/S/P/T` at
line 13705). The dump's letter order maps bit 8 down to bit 0 as
TEMP, L(ibrary), M(agnetic tape), A(llocated), C(ontiguous), I(ndexed), S(pooling),
P(eripheral), T(erminal). Appendix C's line
"bit 8: set if magnetic-tape file" repeats bit 8 and is an OCR error for bit 6; the
dump's positional letter list is the reliable one. Sample value `000040` octal = bit 5
= Allocated, matching the three PACK-ONE entries. **VERIFIED.**

**Bytes 56-59.** The dump labels this word pair `MAX. BYTE POINTER`: the number of bytes in the
file minus one.

---

## 4. What is not known

- **When SINTRAN clears the reserving-user word at bytes 32-33.** Not found.
- **Whether byte 32 or byte 33 holds the directory index.** INFERRED from the MON
  215B/216B `INDEX` register convention, not read from file-system code or a dump
  with a non-zero value. Every sample available (PACK-ONE entries, the manual's dump)
  has the whole word zero.
- **The store instructions in `CROBJ` / `COBJE` / `WOBJE`.** Everything above is from ND's own format
  description and a real dump, not from the code.
- **Bytes 22-25, the version chain**: those two words use the same `[user index | object index]`
  packing (F.6 line 16247 calls them, together with bytes 34-35, "THE 3 FILE VERSION
  POINTERS"), and that all versions of a file live in the same object block
  (F.6 line 16294).

---

## 5. A note on the disassembly

`CROBJ` (`063726B`, line 15653 of `006-S3FS.asm`) and `DLOBJ` (`064146B`,
line 15774) are PLANC compiler output:
the entry sequence is `STD I n` / `RADD CLD SL DA` / `RADD CLD SB DD` / `SAB k`, after
which nearly every memory reference is B-relative into a local frame and every call is
`JPL I` through a pointer table sitting past the code body. `DLOBJ`'s X-relative loads
(`LDA ,X 26`, `LDD ,X 64`, `LDD ,X 60`, `LDA ,X 41`, `LDA ,X 42`, `LDA ,X 50`) reach
displacements above 37 octal, so **X there is not pointing at a 32-word object entry**
and those offsets are not object-entry fields.

## 7. Programs that read byte 32 as a file type

Some programs read byte 32 as a file-type code (0=DATA, 1=PROG, 2=SYMB, 3=TEXT). SINTRAN has no such field. It looks right on ordinary files
because an unreserved file has 0 there, and 0 was taken to mean "DATA". The file type is the 4-character text at
bytes 18-21. A program that writes a code into byte 32 destroys the directory index of the reserving user.

For the full file number, add bits 15-12 of the word at bytes 28-29: `block * 256 + byte 35`.

## 8. Sources

| what | path | locator |
|------|-----------|---------|
| Appendix C, object entry byte table | `Reference-Manuals\ND-860228-2-EN SINTRAN III Monitor Calls.md` | appendix at line 28839, object table at line 28896, user entry at line 28866 |
| Appendix F.6, object entry | `Operations\SINTRAN\ND-30.003.007 EN SINTRAN III System Supervisor.md` | line 16149; version-pointer split line 16247; reserving-user line 16241 |
| Real annotated `@DUMP-OBJECT-ENTRY` | same file | lines 13697-13725 (second example), 13667-13671 (first example) |
| MON 215B/216B, "see appendix C", INDEX byte packing | `Developer\MON\calls\215B_GetObjectEntry.yaml`, `216B_SetObjectEntry.yaml` | `mac` example |
| S3FS disassembly | `tools\sintran-segment-carver\versions\L-VSX-500\re\segments-ref\006-S3FS\006-S3FS.asm` | `CROBJ` line 15653, `DLOBJ` line 15774 |
| The whole entry | `SINTRAN\Filesystem\on-disk-format\object-entry.md` | sections 2, 4.1-4.5 |
