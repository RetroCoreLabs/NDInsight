# RNFIL 117354B - rename a file (one version or all of them)

S3FS (segment 006, L07), 117354B-120036B. Old name by `CLPAR`/`FLPAR`, new name by `CLPAR`/`DLPAR`,
remote names to `FILUS` (via `REMCH`). `GFILI` gives the first (`,B140:B141`) and last (`,B142:B143`)
version the old name covers.

## Steps (read in the bytes)
1. `SEPFS` splits the new name. The first version is read (`ROBJE`); open count (entry word 22B) not 0
   is **error 105B** (117535B-117540B).
2. A new-name part given as `'` (GETCH = 47B) is filled from the old entry with `COPYS`: the name
   (4 words at 117551B-117557B) and the type (20B at 117573B-117601B) (NOT VALIDATED which word
   counts these are in bytes or words).
3. `GOBJI` looks the new name up. Success with T = 0: **error 76B**; success with T not 0: go on
   (117614B-117617B). By the error name (76B, "file already exists" in the manual) T = 0 means the
   name is taken - NOT VALIDATED, the T answer of `GOBJI` for this call was not traced. Errors 56B/57B from `GOBJI`
   (the abbreviation errors) count as "not found" and the rename goes on (120017B-120025B); any other
   error is returned.
4. **Old name gives one version** (first = last, 117643B):
   - `GFIAC` bit 4 (delete) clear: **error 70B**;
   - `CHNAM` puts the new name in the entry; the entry's next/prev (words 13B/14B) are set to itself,
     and its old neighbours are re-linked to each other (117665B-117747B).
   So renaming one version of a file with several takes it out of the version list as a separate file.
5. **Old name gives several versions** (117751B-120002B): for each, from first to last along the next
   links: access bit 4 or **error 70B**, `CHNAM`, `WOBJE`. The links are kept, so the versions stay
   together under the new name.
6. Unlock the directory; success.

NOT VALIDATED: what `CHNAM` writes besides the name (not read); `SEPFS`/`DLPAR` details.

