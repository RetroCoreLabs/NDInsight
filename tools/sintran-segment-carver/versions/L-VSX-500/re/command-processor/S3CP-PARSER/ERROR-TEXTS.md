# Error number -> text: the table in 014-S3ERRP

All numbers octal. Segment `segments/014-S3ERRP.bin`, load base 030000 (`014-S3ERRP.meta.json`).

## The table [byte]

**The text of error n is at the address in word `034253 + n`.** Proven by six texts, each found by
searching the segment for a word holding the text's address; all six fit the one base:

| n | Pointer word | Text address | Text |
|---|---|---|---|
| 21 | `034274` | `036125` | ILLEGAL CHARACTER IN PARAMETER |
| 23 | `034276` | `036145` | NOT DECIMAL NUMBER |
| 24 | `034277` | `036157` | NOT OCTAL NUMBER |
| 44 | `034317` | `036463` | TOO LONG PARAMETER |
| 341 | `034614` | `043512` | AMBIGUOUS COMMAND |
| 342 | `034615` | `043523` | PROTECTED COMMAND |

So the open item of `../ITEM3-ILLEGAL-COMMAND-AND-ERRORS-341-342.md` section 4 is closed: 341B is
AMBIGUOUS COMMAND and 342B is PROTECTED COMMAND [byte].

Other entries read from the same table [byte]: 1 BAD FILE NUMBER, 2 END OF FILE, 22 NO SUCH PAGE,
25 YOU ARE NOT AUTHORIZED TO DO THIS, 26 DIRECTORY NOT ENTERED, 45 AMBIGUOUS USER NAME, 46 NO SUCH
USER NAME, 117 NO SUCH USER INDEX, 174 ILLEGAL PARAMETER, 336 ILLEGAL SEGMENT NAME, 337 NOT OCTAL
NUMBER, 340 NOT CONTIGUOUS FILE, 343 AMBIGUOUS SUBSYSTEM, 344 NO MORE SPOOLING PAGES LEFT. Unused
numbers point at `036110` ERROR CODE OUTSIDE RANGE.

Script used (one-off, not kept): read the segment big-endian, take word `034253 - 030000 + n`, print
the text from that address to the `'`.

## Which reader gives which error [byte]

| Error | Given by |
|---|---|
| 21 | CLPAR: a character not allowed for the type (`CLPAR.md` 5, 7) |
| 23 | CLPAR: not a decimal digit |
| 24 | CLPAR: not an octal digit |
| 44 | CLPAR: longer than the output buffer |
| 174 | GPAR: number not ended by space/comma/CR, unknown descriptor, name not found |
| 336 | GPAR `G`: bad segment name |
| 337 | GPAR: digit 8 or 9 in an octal number |
| 341, 342 | SINCO (`LOOKUP.md`) |
| 343, 342 | RECOVER (`RECOVER-AND-CC.md`) |

## PARAMETER NO. n IS ILLEGAL

Not in S3CP, S3FS or S3ERRP. The pieces `' IS ILLEGAL$'` and `'$PARAMETER NO.'` are in
`037-S3RTD` (the RT loader) at word offset `7415` [byte, text search of every segment]. So that
message belongs to the RT loader's own parameter reader, not to the command processor. Its code was
not read.

## How MON 64 frames a text

Not read (MON 64 is outside these segments). Measured on lane 2: AMBIGUOUS COMMAND comes with an empty
line before and after (V12); TOO LONG PARAMETER with an empty line before (V10).
