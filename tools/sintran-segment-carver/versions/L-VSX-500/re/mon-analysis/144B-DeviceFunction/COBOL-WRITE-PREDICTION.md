# COBOL-A's first WRITE: 144B function 1 on an open file, prediction for boot 8b

Read from L07 S3FS; see OPEN-FILE-FUNCTIONS.md for the front end. Meanings are [I] unless marked [V].

The list has 5 words: FUNC, CORAD, LOG.DEV, MAXWORDS and READWORDS (version-J comment).

## What happens [V bytes for the path]

1. **The split.** 026446-026454: LOG.DEV (,B 20) in 100B-177B takes the file path.
2. **The routine.** 026455-026465: FUNC (,B 25) = 1 puts WFILE 102132 in ,B 30. That is the
   same worker that MON 120B reaches [V: the same cell values 102130/102132 at 026557/026560].
3. **The lookup.** 026607-026622: the open-file lookup runs through resident 010376.
   - No such open file: **132B**.
4. **The access checks.** 026623-026637 test the file's words 7 and 3.
   - The access refused: **133B**. That this means "not open for write" is [I].
5. **The transfer.** 026640 loads word 4 and goes on to 026716. That code:
   - queues the request (026716-026736);
   - moves the list into the file system's message (MOVEW at 026750);
   - lets WFILE do the write.

## The 5 list words [I]

| Word | What SINTRAN does with it |
|---|---|
| FUNC = 1 | selects WFILE |
| LOG.DEV | the open-file number |
| CORAD | the buffer the words are taken from |
| MAXWORDS | how many words are written, at the file's current position (the next block) |
| READWORDS | most likely set to the count transferred |

For READWORDS: on the ND-500, PARA2 was not written (probe G144W). On the ND-100 this is [OPEN].

## The return [I]

- A = 0 when it worked; otherwise A = the error number (132B, 133B, or a WFILE error such as 57B,
  125B or 126B). Error 201B never comes here, because function 1 is legal.
- Whether the call returns at P+1 or skips was not followed [OPEN]. ndmonlib's measured 144B
  forms give the rule to copy.
