# GFIAC 057771B - the access a user has to one file

S3FS (segment 006, L07), 057771B-060146B. The routine file holds only the first seven words; the rest
was read from `006-S3FS.dis`. In: caller X low byte = the asking user (`,B10`, X AND 377B), caller A
high byte = the file owner's user index (`,B6`), A:D = the object index. Out (link+1): A = five access
bits (bit 0 read, 1 write, 2 append, 3 common, 4 directory - the names in ndfs-c `object_entry.h`).

## Steps (read in the bytes)
1. `ROBJE`; `,B23` = entry word 15B (byte 26, the access word: own bits 0-4, friend 5-9, public
   10-14). `ROBJB`, then `GNFLA`.
2. If bit 3 of the `GNFLA` answer is clear, the access word is cut to read + common in all three
   tiers (AND 022451B, 060014B-060020B).
3. If the asking user equals the word that `LDA I` at 060021B reads through 060134B, the answer is the
   own tier (AND 37B, 060021B-060027B).
4. Otherwise (060030B-060112B), `GMAIN`, `TUSEN`/`GUSEN`/`GUSEI` and `RUSER` find the owner's user
   entry; its eight friend slots (from word 55B of the buffer `RUSER` returns in X - the constant at 060144B
   that `LDA 64` at 060060B reads) are searched for one whose user index
   matches and whose bit 15 (in use) is set. Found: answer = friend tier (`,B23` >> 5) AND that slot's
   own five bits (slot >> 8) (060076B-060110B).
5. No friend slot: the public tier (`,B23` >> 10 AND 37B, 060114B-060117B).
6. Errors from `ROBJE`, `GNFLA`, `GMAIN` and the user routines are passed back.

NOT VALIDATED: what `GNFLA` answers (by the name "get flags"; bit 3 may be "pack writable" or a
user flag); what the word at 060134B (146274B) is - the owner match for the own tier was not traced to
a named field; where in steps 3-4 the owner (`,B6`) is compared, so the rule "owner gets the own
tier" is not yet proved from the bytes.
