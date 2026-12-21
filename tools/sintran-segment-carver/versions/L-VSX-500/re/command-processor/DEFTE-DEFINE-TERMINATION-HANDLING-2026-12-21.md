# DEFINE-TERMINATION-HANDLING (DEFTE 076206B), read 2026-12-21

How the S3CP command DEFINE-TERMINATION-HANDLING stores its command text, read in the L07 carve. All values are
octal. "Read" means read in `../003-S3CP.dis`; "measured" means seen on lane 2; anything else is marked NOT
RESOLVED.

The entry address comes from the command table: row 108, `052757`, `DEFINE-TERMINATION-HANDLING`, routine `076206`,
DEFTE (`cmdtable-L07.generated.md`).

## 1. The copy loop: the text is kept up to the CR

```
076240  LDX 73          X = word at 076313 (032451)
076241  LDT 65          T = word at 076326 (000374)
076242  SKP IF DT GRE SX
076243  JMP 13          -> 076256 (past the end)
076244  JPL I 63        call through 076327
076245  LDT 63          T = word at 076330
076246  BSET ZRO SSPTM
076247  SBYT            store the byte in A
076250  BSET ONE SSPTM
076251  SAT 15
076252  SKP IF DA UEQ ST
076253  JMP 5           -> 076260 when the byte is CR (015)
076254  AAX 1
076255  JMP -14         -> 076241, the next byte
076260  SAA 47
076261  LDT 47
076263  SBYT            store an apostrophe after the text
...
076274  LDA 36
076275  MON 164         WSEG, write the segment back
```

The loop stores byte after byte and stops only on CR (015). It has no test for a blank or for `!`, so blanks and
`!` are kept with the rest of the text. After the loop, an apostrophe is stored at the end of the text, and MON 164
writes the segment holding it. Around the whole command, MON 122 at 076211 reserves a resource and MON 123 at
076311 releases it. **Read.**

**Measured** (`new-planc` repository, `docs/measurements/user-entry-16-characters-lane2-2026-12-21.md` section 3,
and `termination-handling-lane2-2026-12-20.md`):
- `,B,NO TERMINATION DEFINED!` and `,B,UE-INSTALL-C ?/CONT` were each stored whole;
- a later DEFINE replaced the text;
- through 70B, nothing was printed and the return was at P+1.

## 2. NOT RESOLVED

- **The limit.** 076241 compares X with the word at 076326 (000374), and 076256 is the way out when X passes it.
  Whether 000374 is a byte count or an end address was not traced, so the longest text SINTRAN keeps is not known
  from the carve. ndmonlib stops by name on a text longer than it keeps.
- **Where the segment is,** and which word is the start of the text (076313, 076330). Not traced.
- **The error code 44 at 076227 and 076304** (`SAA 44`, `STA ,B -122`). It is stored on the paths after the calls
  through 076322 and 076323. Which input leads there was not traced.
- **How the stored text is run** after a user break or a fatal error. That is not in DEFTE, and it was not carved.
  ndmonlib stops by name there.
- **Why the @ prompt prints an empty line and 70B prints none** (both measured). The empty line is not in DEFTE.
