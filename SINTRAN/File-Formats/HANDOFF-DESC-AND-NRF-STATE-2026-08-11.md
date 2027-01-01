# DESCRIPTION-FILE:DESC - the segment size rule, the file pages, and what is not known

How a `DESCRIPTION-FILE:DESC` file gives the sizes of a segment's `.pseg` and `.dseg` files, how its pages are laid out, and how
the ND-500 Monitor reads it. The full layout is in [DESCRIPTION-FILE-FORMAT.md](DESCRIPTION-FILE-FORMAT.md) and
`desc-format.json`. The LDN group of NRF files has its own page:
[HANDOFF-NRF-LDN-PARSER-BUG-2026-08-11.md](HANDOFF-NRF-LDN-PARSER-BUG-2026-08-11.md).

---

## 1. Segment entry: the size rule

Ten field offsets come from the ND-500 Monitor's own code (`MON-DEBUG:PROG` J04), which
reads this file and prints each field beside its own label. The evidence per field, with the
loading instruction address, is in `SINTRAN/ND500/nd-500-mon/CARVE-ANSWER-DESC-FIELD-OFFSETS-2026-08-11.md`.

**The size rule** (fits 4 of 4 segments, for both the program and the data file, across two independently produced DESC files):

```
PLB + PSIZE + 1 = .pseg file size
DLB + DSIZE + 1 = .dseg file size
```

| Segment | PLB | PSIZE | `.pseg` | DLB | DSIZE | `.dseg` |
|---|---|---|---|---|---|---|
| SCRATCH-SEG-01 (both floppies) | 0 | 4 | 5 | 0 | 1028 | 1029 |
| LINKAGE-LOAD-H02 | 0 | 123988 | 123989 | 75834 | 2109142 | 2184977 |
| LED-B03 | 0 | 223694 | 223695 | 0 | 394524 | 394525 |

The file holds the last byte number, not a count, so a search for the file size itself finds nothing.

The bytes of LINKAGE-LOAD-H02, segment entry at `0x40C0` in the DESC file of the NLL H02 installer floppy `210319H02-XX-01D`:
`+88` PLB `00 00 00 00`, `+92` PSIZE `00 01 e4 54`, `+96` DLB `00 01 28 3a`,
`+100` DSIZE `00 20 2e d6` (at `0x4124`), `+104` DEBUGINFO `00 02 66 8b`. The LED-B03 file is on the floppy `211160B03-XX-01D`.

## 2. Pages and chains

2048-byte pages: 256-byte header + 32 domain entries of 56 bytes. Domain entry *index* sits at
`56*index + 256*(index div 32 + 1)`, so entry 0 is at byte 256. This is the monitor's own
arithmetic and it lands exactly on the domain names in both real files. The fields of an entry add up to 54
bytes; the entry is 56 because 32 of them plus the header fill a page.

Segment entries are a **singly linked list**: word 0 of a domain entry is the file byte position
of its first segment entry, word 0 of a segment entry points to the next, 0 ends the chain.
Checked in both files.

`PBITMAP` and `DBITMAP` are at bytes 48 and 52, not the manual's 46 and 50. On bytes 74-84 the manual is
right. The evidence is in `SINTRAN/ND500/nd-500-mon/CARVE-ANSWER-FOUR-OPEN-QUESTIONS-2026-08-17.md`.

## 3. Who reads the file, and how

- The monitor reads DESC with MON 74 SETBT (seek) and a loop of MON 1 INBT, a byte at a time
  (`013527B` -> `013406B`), not with RFILE.
- **CONVERT-DOMAIN does not use the size fields.** With PSIZE changed from 123988 to
  16384 in a real DESC, `CONVERT-DOM-A03` (run on the nd500x emulator) makes a byte-identical
  2,316,049-byte `.DOM`. It asks the file system with MON 62B GetBytesInFile.

## 4. Not known

1. **The writer's side of the size rule.** The monitor only displays; it never adjusts. The rule
   comes from files, and the monitor's reader uses the same last-number convention twice
   (`277B`=191 for the 192-byte record, `67B`=55 for the 56-byte entry), but the writer is NLL.
   NLL's PSEG is in `SINTRAN/ND500/nll-re/`.
2. **`MINPAGES` / `MAXPAGES` offsets** in the segment entry come from the order in the manual only; the monitor
   does not print them. The inner layout of a 12-byte `ADDSGELEM` element is from the manual only too.
3. **A DESC with a segment chain longer than one entry**, or a domain with children. All 13
   samples have neither, so that code is read in the monitor but no file shows it.

## 5. Traps when reading the monitor's listing

- The listing `SINTRAN/ND500/nd-500-mon/nd-500-mon-j04.prog.asm` **shows pointer words as instructions** (e.g. at
  `016277B` it prints `MIN ,B -44`, which is the pointer to the `DESCRIPTION-FILE` string). Literal
  pools at `014714B`-`014735B`, `013544B`-`013551B`, `016264B`-`016277B`, `016462B`-`016506B`.
- P-relative effective address = **address of the instruction** + displacement, not
  next-instruction-relative.
- `JPL` is opcode `0o134`, not `0o130`.
- `LDF`/`STF` in this program move 3-word PLANC descriptors (pointer + length), not floats.
- Bank 1 (code) and bank 2 (data) **both base at word 0**; a bank-1 pointer word holding `040734B`
  refers to the bank-2 string at that address. Load them as two programs.
