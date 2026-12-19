# GOBJI 056326B - find a file of a user by name (abbreviations allowed)

S3FS (segment 006, L07), 056326B-056643B. Frame 44B words.

In: T = directory; A = user; X = the name to look for (as `COMPS`/`GETCH` take it).
Out: +1 with A:D = the object index (A = block, D = user*256 + e) and T = 1 for an exact match,
T = 0 for a single abbreviation; +0 error, A = number.

## Steps (read in the bytes)
1. `GDIRT` field 0 of the directory; bit 15 set: error **26B** (056333B-056341B).
2. `RUSER`; blocks to search = (user entry word 27B AND 17B) + 1, the allocated count
   (056342B-056350B).
3. For each block b (`,B35`) from 0: first page = b*2048 + user*8 (056357B-056364B; `SAD ZIN SHR 5`
   of (b : user<<8)); `GDDRT` field 15B (object file pointer); `RINDX` reads the 8 page pointers.
4. For each page (pointer 0: skip its 32 entries), `RBLOC` it, and for each of its 32 entries:
   - skip unless word 0 bit 15 is set (in use), word 21B = user*256 + e (its own index) and
     word 16B >> 12 = b (056453B-056470B);
   - `COMPS` the name (16 words from entry word 1) with the one asked for:
     - equal, and `TSTPR` on what follows says the whole name was given: **found**, return it
       with T = 1 at once (056500B-056523B);
     - the asked name is the start of the entry's name (and `TSTPR` agrees): a candidate,
       counted in `,B41`, the last one kept (056524B-056543B).
5. After every block: no candidate = error **56B**; more than one = error **57B**; exactly one =
   return it with T = 0 (056576B-056613B).

So a file can be named by any start of its name that fits only one file of that user; an exact
name always wins. `CROBJ` (create) refuses with 76B only when T = 1 (an exact match exists).

NOT VALIDATED: the texts of errors 26B, 56B and 57B; what `TSTPR` tests exactly (by its use: the
character after the matched part); what `GDIRT` field 0 bit 15 means.
