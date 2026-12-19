# SEPFS 042622B - split a file name string into name, type and version parts

S3FS (segment 006, L07), 042622B-043077B. Caller X (`,B0`) = the source string; T (`,B1`), A (`,B2`),
D (`,B3`) = three target areas, each with its length in its first word (read with `LDA I`). `GETCH`
and `PUTCH` move one character at a time; `,B7` is the source position.

## Steps (read in the bytes)
1. **Name part** (042627B-042715B): characters are copied to the T area until `:` (72B) or `;` (73B).
   A `'` (47B) stops the part and is stored as the part (so `'` means "keep the old part", see RNFIL).
   A `"` (42B) anywhere is **error 21B**. A part longer than its area ends with the next character
   checked: `:` skips it, `;` or `'` ends the part, anything else is **error 44B**.
2. **Type part** (042724B-043010B): the same into the A area, up to `;`; a `:` or `"` here is
   **error 21B**.
3. **Version part** (043011B-043064B): the same into the D area, to the end; `:` or `;` here is
   **error 21B**; a too long part not ended by `'` is **error 44B**.
4. Success: `MIN ,B4`.

Used by `RNFIL` for the new name (117526B).

NOT VALIDATED: what ends the version part when the string is shorter than the area (the end mark
`GETCH` gives was not read).

Error names from the ND-60.128.5 error table: 21B "Illegal character in parameter", 44B "Too long
parameter". Lane 2 gave the same text for a name in quotes to CREATE-FILE (nd-lang run S3GV1, first try).
