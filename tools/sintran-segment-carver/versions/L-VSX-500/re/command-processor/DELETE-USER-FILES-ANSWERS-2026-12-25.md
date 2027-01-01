# DELETE-USER-FILES in SINTRAN L07: where the Y/N answers come from

Read in `../006-S3FS.dis`, routine DEUFI 155466. Symbols from the L07 symbol lists. [V] read in the
bytes, [I] inferred, [OPEN] not read. Install jobs send lines such as `DELETE-USER-FILES FMAC:PROG Y Y Y Y Y Y Y Y`.

## Shared body [V]

DEUFI 155466, LIFIL 155476 (LIST-FILES) and FILST 155500 (FILE-STATISTICS) share one body. The mode is kept in
,B 174: DEUFI sets -1, LIFIL 0, FILST 1. All three read the file name with CLPAR (155521), split it with SEPOB
(155607) and walk the matching files in the same loop (155734-156060).

## The first answer: "MANUAL CHECK?" [V for the code, I for the prompt]

- After the file name, DEUFI calls TUSSY 053047 (155537), which tests the caller's user.
  - On a normal return, DEUFI reads a second parameter with CLPAR, T=3 (155542-155547). The prompt word points to
    the text "MANUAL CHECK? " [I]: the pointer is 044163, and the text appears there one byte in.
  - On a skip return, DEUFI goes straight to "check each file" (,B 174 = -2, 155554), with no question.
  - Which users get which return: see TUSSY below.
- The answer is compared with YES (symbol 010740) and NO (010742) using COMPS (155551, 155560):
  - YES: ,B 174 = -2, check each file.
  - NO: ,B 174 stays -1, which deletes every matching file with no question and no "FILE" line (156127-156132 jumps
    to 157142 before the line is printed).
  - Anything else: A = 174B and the command ends (155732, then the exit at 156070). That 174B is an error code is
    [I].

## Each file in "check each file" mode [V]

1. It prints the file line (156147-156206): OUTRC, the file number in decimal (DECIM 040450, "FILE nnn"), then the
   name.
2. Then it prints a short text and reads one answer with CLPAR, T=3 (157121-157130).
   - CLPAR is the normal parameter reader, so the answer comes from the rest of the command line while any is left,
     and only after that from the terminal [I, from how CLPAR is used elsewhere].
   - That means: one answer per file, in order. Extra answers are never read, so they give no message [I].
3. YES (157142): LOCK, then the access test GFIAC 057771.
   - On a refused access it prints the error (FERRO 046120), then " OBJECT INDEX(OCTAL): " and the index (OCTAL
     040336).
   - Otherwise DLOBJ 064146 deletes the object entry, and WBFBU 050565 writes the buffers back.
   - Then it goes on to the next file.
4. NO: on to the next file (156657 with ,B 147 = 0, then 156051).
5. Anything else: it reads the answer again (157140 goes back to 157121).

## What `DELETE-USER-FILES FMAC:PROG Y Y Y ...` does

- The first Y answers MANUAL CHECK, if the caller is asked it. Each further Y deletes one
  matching file, in the order the loop finds them. The loop runs by directory and object index (,B 155 and ,B 156)
  [V]. Whether that is the order of the file numbers is [I].
- **More answers than files:** the extra ones are left unread, with no message [I].
- **Fewer answers than files:** the next file asks at the terminal [I].
- `QQF:PROG Y Y Y` run as SYSTEM printed three FILE lines with no question (nd100x emulator). That fits the
  reading of TUSSY below.
- Which files the loop passes over is [OPEN]. It tests word 26 bit 15 (155762) and compares the name
  (155772); these tests were not decoded. A :TEMP file was seen left out.

## TUSSY 053047: who is asked "MANUAL CHECK?"

- [V] TUSSY calls GSYSI 055540. On success it compares GSYSI's answer (in T) with the word at CUSER (146274). If they are equal it takes the skip return (053061), so DEUFI asks no question and checks each file.
- [V] If they differ, it calls GDIRA 030225 and tests bit 11 (`BSKP ZRO 130`) of word 0 of the entry GDIRA returns. Bit clear: skip return. Bit set: A=25B and a normal return, so DEUFI reads the "MANUAL CHECK?" answer.
- [V] If GSYSI fails, A=147B or A=47B goes to the 053061 skip return. Any other error goes back through GDIRA (053064).
- [I] GSYSI gives the user index of SYSTEM, so a caller logged in as SYSTEM gets no "MANUAL CHECK?" question, and every file is asked about one at a time ("FILE nnn" and the name, then Y or N). What the bit-11 word stands for is not known.
