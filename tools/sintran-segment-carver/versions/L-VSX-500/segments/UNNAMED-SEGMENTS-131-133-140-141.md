# L07 segments 131, 133, 140, 141 (octal) - what they are

Segment numbers in this file are octal. Word offsets are octal, counted from the start of the
carved `.bin` (big-endian 16-bit words). Byte counts and page counts are decimal.

Checked 2026-12-12.

## Summary

| Seg (oct) | Pages | What it is | How sure |
|---|---|---|---|
| 131 | 9 | The QED line editor (same code as `QED-1644L:BPUN`) | Byte match, 16956 bytes |
| 133 | 72 | Not known. Holds the text `(X-APPL)REMOTE2` and a Swedish menu program | Text only, no file to compare |
| 140 | 113 | COSMOS file server `FA-SERVER-TAD`, file `COS-FA-SERV-E04:PROG` | Byte match, every byte of the program |
| 141 | 37 | COSMOS `FS-ADMINISTRATOR`, file `COS-FS-ADMIN-E02:PROG` | Byte match up to word 110515 |

## Why they have no name and no load address

- The names in the carve come from the live `@RT-LOADER LIST-SEGMENT`
  ([../inputs/list-segment.txt](../inputs/list-segment.txt)). That list has 130 CFT, 132 CCT,
  134 SNA3270, 135 XFTRAD, 136 FSASG, 137 COSPOOL and nothing at 131, 133, 140 or 141. So the carver
  named them `SEGnnn`, and `reconcile.py` (lines 93-94) marks each "not in live LIST-SEGMENT" with
  confidence low ([../segment-facts.json](../segment-facts.json)).
- The load address comes only from the address range in manual section 8.3 (`reconcile.py`
  lines 83-85, `load=range_base(rng)`). None of the segments above 127 has a row there, so
  `load_address` is null for all ten of them (CFT, CCT, SNA3270, ... as well as these four). It is a
  gap in the input, not a fault in these segments.
- They do have rows in the segment table: flag 000121, and their disk places run on from their
  neighbours (130 at page 8001 + 37 = 131 at 8038; 131 + 9 = 132 at 8047; 132 + 48 = 133 at 8095;
  137 at 8354 + 18 = 140 at 8372; 140 + 113 = 141 at 8485).
- A lead, NOT VALIDATED: the COSMOS install mode file
  [cos-hent-e04.mode](../../../../../Installation/Communication/COSMOS%20Basic/x/cos-hent-e04.mode)
  dumps CONNECT-TO and TRANSFER-FILE as reentrant programs WITH a segment name (line 14
  `... COS-CONN-TO-E:PROG CCT`, line 22 `... COS-FILE-TRA-E:PROG CFT`), but dumps FA-SERVER-TAD and
  FS-ADMINISTRATOR WITHOUT one (lines 46-47). That fits 140 and 141 having no name in the list. I
  have not checked in SINTRAN or a manual that a reentrant segment dumped without a name is left
  out of `LIST-SEGMENT`, and I have not checked that the L07 pack was set up with this mode file.

## Segment 131 - QED editor

- Bytes 0-16955 of `131-SEG131.bin` are identical to the bytes from offset 435 onward of
  [QED-1644L.BPUN](../../../../../SINTRAN/XMSG/nd-files/QED-1644L.BPUN) (17520 bytes). The first
  435 bytes of the `:BPUN` are its loader part. The 129 bytes after that differ (the end of the
  `:BPUN` file; not decoded).
- Text in the segment (7-bit, bit 7 masked): word 003763 `QED 4.3`; also `NO MORE BUFFER SPACE`,
  `STACK OVERFLOW`, `PARITY ERROR AT LINE`, ` WORDS READ`, ` WORDS WRITTEN`, `STRING NOT FOUND`,
  `WRITE ... FORGOTTEN ?`. The QED line editor is described in
  [ND-60.031.04 EN QED User Manual](../../../../../Reference-Manuals/ND-60.031.04%20EN%20QED%20User%20Manual.md).
- After the QED code (from byte 17085) there are 1298 non-zero bytes. Among them, word 021673:
  `COS-FA-SERV-E04'` (a COSMOS file name). What this left-over part is: not known.
- Not known: how QED came to be in a segment on L07 (which command put it there).

## Segment 133 - not known

What was tried and what was found:

- Word 000001 onward reads `(X-APPL)REMOTE2'` (plain words 024130 026501 050120 046051 051105
  046517 052105 031047 = `(X-APPL)REMOTE2'`). Word 000000 is 000000. The header does not look like
  the 125002/125001 words that start 131, 136, 140 and 141.
- Plain ASCII Swedish menu text from word 200356: `Vilken scriptfil vill du g} via ?`,
  `Vilket program vill du starta ?`, `Ange sintran anv{ndare`, `Vilken maskin ska du till ?`,
  `Du {r redan uppkopplad till en annan maskin.` (questions about which machine and program to go
  to). Also `LOGOUT`, `USERNAME`, XMSG routine names at word 202033 (`XMFFREL XMFFREA XMFFRCV
  XMFROUT XMFFWRI XMFFGET XMFFOPN XMFBRDY XMFBAIN XMFBAST XMFBINI`), `*** JOB ABORTED ***`, and the
  FORTRAN / PLANC run library messages (`FATAL FORMATTING SYSTEM ERROR`, `PLANC EXCEPTION INDICATOR
  ARRAY`, from word 211530).
- A program called REMOTE2 is in a Swedish X.25 PAD kit in this repository:
  [INSTALL.MODE.txt](../../../../../Installation/Communication/X.25/KBS-X29-PAD-GATE-A00/readable/SYSTEM/INSTALL.MODE.txt)
  lines 7 and 10 (`@DELETE-REEN REMOTE2`, `@DUMP-PROG-REEN REMOTE2-B02 (UTIL)REMOTE-B02`), and
  `remote2` lines in `XCL001FD.CONF.txt` lines 19-28. The REMOTE2 program file itself is NOT in
  the kit, so no byte compare was possible. `KBS-PAD-GATE-A00.PROG` from the kit is not segment 133
  (6 of 202 sampled 64-byte pieces match).
- No COSMOS Basic `:PROG` and not the QED `:BPUN` matches it (at most 4 sampled pieces).
- Not tried: listing `(X-APPL)` on the L07 pack with ndtool - the pack image path is not written in
  the L07 README or `EXTRACTING-SEGMENTS.md` (it only says `SMD0.IMG`).
- So: name and purpose not known. The text says a Swedish terminal menu program that uses XMSG,
  and the name `(X-APPL)REMOTE2`, but that is text in the bytes, not a proof of what the segment is.

## Segment 140 - COSMOS file server FA-SERVER-TAD

- `140-SEG140.bin` (231424 bytes) is identical to
  [cos-fa-serv-e04.prog](../../../../../Installation/Communication/COSMOS%20Basic/x/cos-fa-serv-e04.prog)
  (231424 bytes) from file offset 512: all 230912 compared bytes equal, 0 different.
- Text: word 302054 `FA-server XX unavail. ver. E04`, `FA-server XX active,vers. E04.`; the
  function names `Open-file`, `Close-file`, `Read-file`, `Write-file`, `Create-file`.
- The install guide lists `COS-FA-SERV-E04:PROG` as "File-Server (FA-SERVER-TAD) program"
  ([COSMOS-Basic-Install-Guide.md](../../../../../Installation/Communication/COSMOS%20Basic/COSMOS-Basic-Install-Guide.md)
  line 153), and `cos-hent-e04.mode` line 46 dumps it as the reentrant program `FA-SERVER-TAD`.

## Segment 141 - COSMOS FS-ADMINISTRATOR

- `141-SEG141.bin` (75776 bytes) equals
  [cos-fs-admin-e02.prog](../../../../../Installation/Communication/COSMOS%20Basic/x/cos-fs-admin-e02.prog)
  (77824 bytes) from file offset 512, word for word up to word 110515. From word 110516 the
  segment is zero and the file still has data (688 words differ, all in that tail). The segment's
  last non-zero word is 110515. Why the tail is missing: not known.
- Text: word 004657 `COSMOS File Server Administrator - Version: E02 - `, word 004712
  `OCTOBER 7, 1987`; the commands `SELECT-FSA`, `START-SERVERS`, `TERMINATE-SERVER`,
  `ABORT-SERVER`, `SERVER-STATUS`, `LIST-OPEN-FACS`, `CLOSE-FAC`, `LIST-SERVERS`,
  `DUMP-ERROR-LOG`, `SET-POLL-INTERVAL`, `EXIT`; and `*FA-FSA`.
- Install guide line 155: `COS-FS-ADMIN-E02:PROG` "File-Server administrator program";
  `cos-hent-e04.mode` line 47 dumps it as `FS-ADMINISTRATOR`; `cos-fa-serv-e04.mode` lines 7-8
  run `@FS-ADMINISTRATOR` then `SELECT-FSA`.

## M06 and K05

- M06: the names in `../../M-VSX-500/segments/` were copied from L07 by number (M-VSX-500 README
  line 12), so they mean nothing there. By MD5:
  - M06 `131-SEG131.bin` (37 pages) is identical to L07 `130-CFT.bin`
    (5918b7f5fe51c02e4c9a720b36a80411) - COSMOS TRANSFER-FILE (145 of 146 sampled pieces of
    `cos-file-tra-e02.prog` match).
  - M06 `133-SEG133.bin` (18 pages) is identical to L07 `137-COSPOOL.bin`
    (6818884b912fc7c48bbba8fa7a6d0b2a).
  - M06 has no carved segment 140 or 141.
  - So in M06 the neighbouring names (130 CFT, 132 CCT, 134-136) are probably wrong too. NOT
    CHECKED here.
- K05: the K `LIST-SEGMENT` ([../../K-VSX-500/inputs/list-segment.txt](../../K-VSX-500/inputs/list-segment.txt))
  ends at 66 (SXMFIDO) and no segment above 65 is carved, so there is nothing at 131, 133, 140 or
  141 to compare. SINTRAN/OS/30 section 3.5 (line 230) lists K segments 115-133 as user segments
  named by number by the RT loader.

## How the matches were made

64-byte pieces taken every 512 bytes from each candidate file (pieces that are mostly zero
skipped) were searched for in each segment; where nearly all matched, the whole file was compared
byte by byte at the offset found. Strings were read with bit 7 masked, then the hits re-read as
plain words.
