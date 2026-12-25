# MON 120B with a file number below 100B (73B, 1, 0): prediction for probe MF120

All code is read from L07 S3FS (base 026000). The meanings are [I] unless marked [V].

## The path [V bytes]

- **Entry.** MON 120B enters XWFIL 026407: `SAA 1; STZ ,X 27; STA ,X 25`, so function word
  ,25 = 1 (write). Through the cell at 026444 it reaches the same front end as 144B, at 026446.
- **026446 splits on the number in ,B 20.**
  - 100B-177B (an open file) takes the file path at 026455.
  - Anything else, below 100B or above 177B, takes the **device path** at 026470.
  - That ,B 20 holds 120B's file-number parameter is [I], by the shared front end.
- **The device path (026470-026553):**
  1. ,B 30 gets 121252, a device routine.
  2. The function code is checked against 77B. A write (1) passes.
  3. The logical unit is looked up through the resident routine 010376.
  4. **The lookup fails: error 132B** (`SAA 132` at 026513).
  5. **The lookup finds it:** flag tests on the unit's words 7 and 3.
     - Bit 10 of word 3 clear gives **error 174B** (`SAA 174` at 026530), "not a device for
       this call" in the 144B list.
     - Some other bit patterns, and the second check at 026547-026551, also give 174B.
     - Otherwise 026553 goes to 026716, which queues the transfer.

## Prediction per number [I]

| Number | Expected |
|---|---|
| 73B | 132B if the system has no logical unit 73B; otherwise 174B or the device write |
| 1 | the terminal's logical unit, so the lookup finds it: either 174B or the device write, by the unit's flag bits. Not 132B |
| 0 | 132B if logical unit 0 does not exist [OPEN: which units exist depends on the system] |

- **ndmonlib's 132B for every number below 100B** fits the lookup-fails case only.
- **Number 1 is the best test:** a 132B there on lane 2 would prove this reading wrong.
- **[OPEN]** I did not read the bit meanings of the unit words 7 and 3, and did not read 010376.
