# GDDRT 050121B, GDIRT 050124B, PDDRT 050127B, PDIRT 050132B - the directory table

Four doors into one body at 050134B-050217B. Each door sets two status bits and jumps in:

| Door | M | K | Does |
|---|---|---|---|
| GDIRT 050124B | 0 | 0 | get one word |
| GDDRT 050121B | 1 | 0 | get two words |
| PDIRT 050132B | 0 | 1 | put one word |
| PDDRT 050127B | 1 | 1 | put two words |

In: T = directory index, X = field number. Get: the value comes back in A (and D). Put: A (and
D) are stored.

Address of the field = 130143B + directory * 30B + field (050146B-050152B; the constants
000030B and 130143B are the words at 050213B and 050214B). So each directory has a 24-word
record. The address must be at least 130143B (else error 174B) and below 132263B (else error
304B), the words at 050214B and 050215B, 050216B.

## Fields seen so far
- 15B-16B: the object file's pointer (TAOBL gives it to FINDX as a file pointer).
- 17B-20B: read by RUSER before RINDX fills the user-file page addresses (so: the user file's
  pointer, NOT VALIDATED until RINDX is read).

## NOT VALIDATED
- 130143B lies inside S3FS's own address range (in RETDI's span), so at run time another page
  table must be mapped there. Which one is not read yet.
- The upper bound allows (132263B-130143B)/30B = 46 records; whether that is the number of
  directories SINTRAN can have entered at once is not checked.
