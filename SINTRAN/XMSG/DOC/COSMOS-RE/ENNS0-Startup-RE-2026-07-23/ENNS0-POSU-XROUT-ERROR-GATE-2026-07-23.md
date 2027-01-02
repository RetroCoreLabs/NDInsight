# ENNS0 start: the error messages and the steps that can fail

The start-up part ("POSU") of the ND-100 program ENNS0 (`encos-err-i-b01.brf`): its messages, the order
of its steps, and the one wait in it. **[V]** = decoded bytes or read source, **[I]** = reasoned.

**In short:** ENNS0 starts the card through SINTRAN's PIOCM driver (MON 255B). If a step gives a bad
status, the program goes to its error path and the later steps are not done. The wait in the start is
SINTRAN's own poll of the card's memory for PRKEY, 3 seconds, not a wait for an interrupt.

---

## 1. Where the messages are

### 1a. The message list in `encos-err-i-b01.brf` [V]

```
014642  ENNS0-POSU ... ENCOSS0            (banner root)
014675  Undefined MON PIOC error.
014712  No answer from interface.
014727  Insufficient priviledge. / Interface not started. / Illegal function code.
        / Slot already occupied. / Illegal slot number. / Slot is not reserved.
015031  Mailbox is not empty.
015044  Mailbox is empty.
015055  Illegal LDN. Order new SINTRAN with PIOC/Ethernet.
        / Interface not initiated. / Complete interface memory not fixed. Change size.
015153  Check if RTCOMMON is in interface memory.
015200  Illegal segment. / Check list-file from loading.
015227  Segment not loaded.
015241  Attempt to fix demand segment. / ...
```
[V] These are consecutive strings in one catalog; their content shows they are
**PIOCM (MON 255B) return-status messages** - i.e. the text printed when the
kernel interface driver returns a non-OK status to ENNS0.

[V] `POSUERR` (ENTR @ **001756**) is a **data label** (a zeroed COMMON/BSS cell,
disassembly = all STZ/zero words), i.e. the POSU error-code variable, not a
routine. The formatting is done by the `UEIxMSG/UEERxMSG` UE-library routines
(symbols `UEIDMSG/UEIFMSG/UEIOMSG/...` @ 033323+).

### 1b. The message file `ue-ermsg-en-b03.err` [V]

```
@A Error during startup.          <- the POSU top-level line
@A Unexpected status from XMSG.
@A Unexpected status from PIOCOS. Contact ND.
Error in communication with XMSG. @A
Unknown msg form XROUTE.
XROUT or File Server
+The User Environment system is not running.
?Data communication (XMSG) error in the User Environment system.
```
[V] A text "Error in communicating with XROUT" is in neither of these files. It is in the program
XMSG-COMMAND, which prints "Error in communicating with XROUT." (word address 0o27510, see
[XMSG-COMMAND-START-NETWORK-SERVER-DECODE-2026-07-23.md](XMSG-COMMAND-START-NETWORK-SERVER-DECODE-2026-07-23.md)).

### 1c. The `getMagic` / `XROUT ID` texts belong to a trace viewer
[V] At 021063 (`" XROUT   ID  "`, `" subfunction getMagic"`, `"**SUBFUNCTION UNKNOWN**"`,
`" MONTR   ID  "`) is a table of labels for the COSMOS server's trace listing. It is not code that
builds a request to XROUT.

---

## 2. The steps of the start

[V] The whole linked image has IOX = 0, IOXT = 0, **MON 200 two times** and **MON 255 ten times**. The two
MON 200 are XFDUM and XFDCT, so ENNS0 itself cannot create a name in XROUT. All access to the card
goes through the PIOCM wrappers at 032703-033147
([ENNS0-PIOCM-START-FINDINGS-2026-07-23.md](ENNS0-PIOCM-START-FINDINGS-2026-07-23.md)).

[V] The start is a line of steps at **030200-030710**. Monitor calls in order: `MON 135` (030222),
`MON 200` twice (030230/030233), `MON 322` (030375), `MON 124` (030427), `MON 125` (030472), then a
**retry loop at 030657-030700** (`JMP *-17` backward, count set with `SAA 4`), with the loading and
starting of the card (`SEGLOAD`, `START_P`).

[V] Each step has the PLANC form
`<operation> ; SKP IF DB UEQ SP ; JPL I *nn (error handler) ; ... ; STF *147 (next step)`.
[I] On a bad status the step goes to an error handler, which stores a number for the message, and the
remaining steps are skipped. Which status gives which message has not been decoded: the code calls
through pointer words that lie between the instructions (for example 030777->030416, 031000->030277).

---

## 3. The wait for the card

[V] In `PISTA` (MON 255B function 6, `RP-P2-PIOC.NPL`):
```
114715  PWCR := 60B   (IOXT HDEV+3)   ; HALT AND RESET the controller
114721  PWCR := 0     (IOXT)          ; INITIATE   (the one doorbell)
114724  -3 =: TMR                     ; arm 3-SECOND timeout
        DO  spin ; X:=1002; CALL PREAD  ; poll PIOC DRAM word 1002B
        WHILE A = 0  OD
114737  IF A >< PRKEY THEN error; GO PIRET FI   ; must == 052163B
        ... only THEN write MPIOC/TRIG and ring start doorbell 11B ...
```
It is done by the kernel for ENNS0, which calls `START_P` (T=6) and reads the status back. No message
"wait 10 sec" is in `encos-err-i`; that text is in XMSG-COMMAND. How long ENNS0's own retry loop lasts is
not known.

[I] When PISTA gives a bad status, `START_P` returns it in T and the program prints
`"Error during startup."` with the text for the status: `"No answer from interface."`,
`"Interface not started."`, `"Interface not initiated."` or
`"Check if RTCOMMON is in interface memory."`

For the card to write PRKEY again, `PWCR=60B` (halt and reset) must really restart the 68000 at its reset
vector.

---

## 4. The RTCOMMON message

[V] `"Check if RTCOMMON is in interface memory."` (015153) is a text in the list of PIOCM status
messages, next to `"Complete interface memory not fixed. Change size."` and
`"Interface not initiated."`. ENNS0 has no test of its own for RTCOMMON. [I] The text is a hint to the
operator when the driver reports a fault with the interface memory.

---

## 5. Addresses (octal)

- Steps of the start: **030200-030710**, retry loop 030657-030700. [V]
- `START_P` (T=6 -> PISTA): **033124-033136**. [V]
- Status messages: **014642-015250**. [V]
- `POSUERR` (the error code variable): **001756**. [V]
- PRKEY poll: `RP-P2-PIOC.NPL` at 114703-115103, TMR=-3, PRKEY=052163B. [V]
