# COSMOS X.29 Server (ND 10578) - what we know

The product that lets a terminal on an X.29 PAD log in to SINTRAN over X.25. **No copy has been
found.** This page collects everything known about it, with where each fact comes from.

## What it is

From the product sheet [ND-10578-A1-EN](../../Product-Info/ND-10578-A1-EN.md) (verified, read
2026-11-17):

- It is the host side of Triple-X (X.3, X.28, X.29). A PAD packs a terminal's characters into
  X.25 packets; the X.29 Server unpacks them and hands them to SINTRAN as terminal input, and packs
  the answers going back. The PAD need not be on an ND machine; a PTT PAD service works.
- It is **an RT program using page table 2**. It talks to a **TAD** (Terminal Access Device, the
  "port" into SINTRAN) through XMSG. So each X.29 caller becomes a TAD session, like a COSMOS
  `@CONNECT-TO` session from another ND machine.
- One server can give access to several hosts in a COSMOS network: the server on the machine
  that has the X.25 gateway finds which host the call is for, and COSMOS routes it there.
- Optional caller check: a table of up to 64 DTE numbers; any other caller gets an X.25 clear and
  is logged. It can also run with no check at all.
- Accounting: every X.29 login is logged (login time, user name, caller's DTE number, characters
  and packets each way, duration). Rejected calls are logged too. Two accounting files, used in
  turn; when one fills, a message on the SINTRAN error device asks the supervisor to save it.
- A log facility the supervisor turns on and off; the log file is plain text.
- 5 simultaneous calls to begin with; "may be increased by changing a single parameter".
- The X.25 call stays up after a logout, so a PAD user can log in and out several times on one
  call.
- Handles all SINTRAN echo and break strategies, so screen programs run, but the sheet warns
  that X.29 was made for line terminals and screen work may be slow.

Requirements (sheet): **ND 10374 COSMOS Basic Module** and **ND 10573 COSMOS X.25 Network Option**
"with prerequisites". The X.25 option read out of a SINTRAN K pack is in
[COSMOS-X25-OPTION-C00/](COSMOS-X25-OPTION-C00/README.md) and runs on the test machine.

## Product numbers

| Number | Where |
|---|---|
| ND 10578 | the product sheet itself (sheet code `10578.7000-1184`) |
| 210578 | Product Information ND-895398-01A (COSMOS X.25 Option for PIOC), list of related products, next to the X.29 PAD 210405 |

Other sheets name it only as a family member, "X.29 SERVER for serving incoming PADs":
ND-3391, ND-5171, ND-5371, ND-5372, ND-9801, ND-9871, ND-9873, ND-9881 in
[Product-Info](../../Product-Info/README.md). ND-9801 adds "Connection to ND databases with X.29
Server over X.25". The ND-10573 sheet (the X.25 option) says the option is the prerequisite for
X.29 and points to both the PAD and the Server sheets.

Do not confuse with **ND 110578**, which is the OpenLAN Network Control Server, a different
product.

## Manuals

No manual for the Server has been found or is listed. The Server sheet lists "COSMOS X.29 PAD User
Guide ND-60.192", but the Documentation Catalogue ND-40.004.7 describes ND-60.192 as the manual
for the **PAD** (product 210405, Sep. 84, 125 pages), not the Server. The other manuals the sheet
lists are general: SINTRAN III Reference Manual ND-60.128, System Supervisor ND-60.103, COSMOS
Operator's Guide ND-30.025, COSMOS X.25 Option Operator's Guide ND-30.034 (in
[Operations/Cosmos](../../../Operations/Cosmos/)). The X.25 Option Operator's Guide does not
mention the X.29 Server.

The ordering guide ND-30.053.01 ("SINTRAN III - How to order it") section 4.9: X.29 is ticked on
the order form and needs at least one HDLC-DMA; "the rest of the requirements will be generated
automatically".

## What happens today without it

Measured 2026-11-17 on the test machine (SINTRAN K, X.25 option as DTE 234200000006, RetroX25
switch): a PAD call arrives as an X.25 INCOMING CALL with X.29 call user data `01 00 00 00`, and
SINTRAN answers at once with a CLEAR REQUEST, cause 0, diagnostic 0. The X.25 path works end to
end; nothing on SINTRAN takes the call. Details in the option's README, section "PAD call result".
UNVERIFIED: that the missing Server is the reason; cause 0 / diagnostic 0 names none.

## Where it has been looked for

- **All 366 readable NDFS disk images** in the local ND image archive, file by file (2026-11-17):
  no X.29 Server program, mode file or data file.
- **A raw byte search of every file in that archive** (all images, also unreadable ones), for
  `X29`, `X.29`, `X-29`, `10578` and the names from the listing page below, both plain and with the
  ND parity bit set. No Server found. What it did find:
  - product-name lists ("X.29 PAD", "X.29 Server") in menu and help text on several packs;
  - a register named X29 in an emulator program, assembler labels `TEX29`, Fortran variables
    `X29`, error-message files;
  - random matches inside compressed zip files.
- **Not searched:** the inside of the zip archives. All but one are packed copies of images that
  were searched unpacked; the exception is `20922.zip` in the archive's `110.2` folder, which has no
  unpacked copy we know of.

## Things that are NOT the Server

- **KBS-PAD-GATE** ("COSMOS BYGG-PAD B02Prel"), from the Tor disk: an X.29 PAD that calls OUT.
  Its text has no incoming-call handling (no listen, accept-call, login or TAD wording). Tested
  working for call-out: [KBS-X29-PAD-GATE-A00/](KBS-X29-PAD-GATE-A00/README.md).
- **The address books** `COS-X29-PAD-B02:ADDR` and `KBS-X29-PAD-A00:ADDR`: they belong to that PAD.
- **One page of a PLANC compiler listing** left inside the unused part of
  `(UTILITY)XMSG-IN-L03:PROG` on two packs (the same page on both). Lines 1837-1870, routine
  `computeCost`, flags `X29Atrace` and `X29AZero`. Its own comments say "Cost zone number of the
  called host", "DNIC of the called host" and "Minimum # segments/bytes to be charged for each
  connection": it prices calls going OUT. That fits the PAD's accounting server, which the PAD
  program reaches by the XMSG name `*X29ACC`, not the Server. UNVERIFIED: which program this
  listing is from; only that it charges the called side.
- **X25NS**, the X.25 Network Server of the X.25 option: it carries XMSG between ND machines over
  X.25 (`*X25GATE`), not terminals.

## Not known

- The Server's file names, its RT program name, and the XMSG name it registers.
- Whether it needs anything in SINTRAN beyond the Basic Module and the X.25 option (for example
  a number of free TADs).
- Its accounting and DTE table file names and formats.
