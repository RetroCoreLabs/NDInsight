# FOPEN 067432B - give an opened file a file number (outline)

S3FS (segment 006, L07), 067432B-067571B. Frame 6 words.

Read in the bytes:
1. Walks a table of two-word slots from the address in 067563B (147515B, resident) up to the
   address in 067564B (147715B), with a number starting at 100B: the first slot with both words
   0 is taken. None free: error **122B** (067437B-067456B).
2. `FCON` (067002B) does the opening with the caller's T, A, X (067457B-067463B).
3. The number `FCON` gives back is checked to lie from 100B up to 100B + a count read through
   067566B; the slot's open-file block (slot word 1) needs block word 6 bit 2 set for the next
   part, which looks in two further resident slots (067504B-067551B) and answers 120B or 121B.
4. Out: +1 with A = the file number.

NOT VALIDATED: what the resident table is per terminal or per program; what the 120B/121B
answers in step 3 are. `FCON` is not read yet.