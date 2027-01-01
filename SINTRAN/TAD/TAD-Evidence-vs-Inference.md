# What the TAD pages rest on: source code, standards and guesses

The TAD protocol itself is read from SINTRAN's own source. How TAD is carried over X.25 is not. This page says, subject by
subject, what the statements in this folder rest on, so you know how far to trust them.

| Subject | Rests on | Where |
|---------|----------|-------|
| TAD message types | SINTRAN source | `MP-P2-TAD.NPL:328-338`, `RP-P2-TAD.NPL:508-527` |
| Message header | SINTRAN source | `RP-P2-TAD.NPL:162-178` |
| XMSG calls | SINTRAN source | `MP-P2-TAD.NPL:384` and on |
| Buffer pool | SINTRAN source | `RP-P2-TAD.NPL:44-56` |
| Datafield fields | SINTRAN source | both files |
| Connection set-up and take-down | SINTRAN source | `MP-P2-TAD.NPL:382-409` |
| HDLC frame format | the standard, and captured frames | `SINTRAN/Devices/HDLC/` |
| X.25 packet format for TAD | the X.25 standard; no SINTRAN source found | inferred |
| How TAD or XMSG maps to X.25 packets | reasoning only | a guess |
| Call User Data (CUD) layout and protocol ID values for TAD | nothing | **made up as an example - do not use** |

---

## 1. Read from the source

### Message types

`MP-P2-TAD.NPL:328-338`:

```npl
SYMBOL EBUFF=7DUMM\0         % DUMMY-MESSAGE 0 (EMPTY BUFFER)
SYMBOL BDESC=7ESCA\0         % ESCAPE-MESSAGE
SYMBOL RLOCA=7RLOC\0         % REMOTE LOCAL (RUBOUT NORD-NET)
SYMBOL BDDIS=7DCON\0         % DISCONNECT-MESSAGE
SYMBOL CESCR=7CERS\0         % CESC-RESP MESSAGE
SYMBOL RESCF=7RECO\0         % RESET-CONF MESSAGE
SYMBOL NWREM=7NWRE\0         % NOWAIT RESTART MESSAGE
SYMBOL ISZRS=7ISRS\2         % ISIZE RESPONSE MESSAGE
SYMBOL ERRSP=7ERRS\2         % ERROR-RESPONSE MESSAGE
SYMBOL TREPS=7TREP\2         % TREPP STATUS MESSAGE
```

In `RP-P2-TAD.NPL`:
- `7BDAT` - data message (line 508)
- `7TMOD` - terminal mode (line 509)
- `7TTYP` - terminal type (line 512)
- `78MOD` - 8-bit mode (line 515)
- `7DESC` - define escape (line 518)
- `7OPSV` - OPSYS version (line 524)
- `7REJE` - reject (line 527)
- `7RFI` - ready for input (line 1115)

### Message header

`RP-P2-TAD.NPL:162-178` (`WRMHEAD`):

```npl
WRMHEAD: A=:D; T:=TDTAFI; X:=TDTALA
         IF TDBTPT BIT "0" THEN                    % ODD START, CREATE PAD BYTE
            A SHZ -1; X+A; *LDATX
            A/\177400; *STATX
            MIN TDBTPT; REMSIZ-1=:REMSIZ
         FI
         X:=TDTALA
         TDBTPT SHZ -1; X+A; D=:A; *STATX          % WRITE IN BUFFER
         TDBTPT+2=:TDBTPT; REMSIZ-2=:REMSIZ
         EXIT
```

- If TDBTPT is odd, a pad byte (0x00) is put in.
- The header is 2 bytes: message type and byte count.
- TDBTPT and REMSIZ are moved on after the write.

### XMSG

`MP-P2-TAD.NPL:382-395` (`INIBDR`):

```npl
INIBDR: CALL STADIWINDOW
        IF PORTNO=0 THEN
          0=:TDRADDR.BXTADD; T:=XFOPN; CALL MXMSG; GO IERR    % OPEN PORT
          A=:PORTNO
          A:=0=:D; AD=:OTAD.POOLLI                            % POOL EMPTY
          T:=XFALM; FBSIZ; X:=NOBUFF; CALL MXMSG; GO IERR     % ALLOCATE
          FOR X:=1 TO NOBUFF DO; X=:XRSA
             T:=XFGET; A:=FBSIZ; CALL MXMSG; GO IERR          % RESERVE BUFFERS
             % ... add to pool ...
          OD
        FI
```

TAD opens a port with `XFOPN`, allocates message space with `XFALM`, reserves buffers with `XFGET` and sends with `XFSND`
(lines 404, 478 and others).

### Buffer pool

`RP-P2-TAD.NPL:44-56` (`GETPOOL`):

```npl
GETPOOL: *IOF
         IF BUFFID=0 THEN
            POOLLI; IF A=0 AND D=0 GO NOPOL           % POOL EMPTY
            A=:T; D=:X; *LDDTX                        % GET NEXT IN CHAIN
            AD=:POOLLI                                % UPDATE POOL POINTER
            T=:A; X=:D; *STZTX                        % ENSURE REF&FUNC IS ZERO
            AD=:TDTADD; X+2; *LDATX                   % SAVE ADDRESS AND GET BUFFID
            A=:BUFFID; BUDIS=:TDBTPT                  % SET BUFFID AND BYTE POINTER
            41ITAD.FBSIZ-BUDIS=:REMSIZ                % SET REMAINING SIZE
         FI; *ION
         EXITA
```

The pool is a linked list from POOLLI. A buffer has BUFFID, TDTADD, TDBTPT and REMSIZ. Interrupts are off (IOF) while the pool is changed.

### Fields of the input datafield

- `BUFFID` - buffer ID
- `TDTADD` (TDTAFI:TDTALA) - buffer address
- `TDBTPT` - byte pointer
- `REMSIZ` - remaining size
- `CURMES` - current message type
- `REMBYT` - remaining bytes in message
- `PORTNO` - XMSG port number
- `PARTNER` - partner port address
- `DFLAG` - datafield flags
- `FLAGB` - more flags
- `CESCP` - escape character
- `CTTYP` - terminal type
- `OSVTPN` - OS version and TAD protocol

---

## 2. Inferred

**X.25 packets.** The packet layout in [TAD-HDLC-Encapsulation.md](TAD-HDLC-Encapsulation.md) is the one of the X.25 standard:

```
┌──────┬──────┬────────┬──────────┬───────────┬──────────┐
│ GFI  │ LCN  │ Packet │  Called  │  Calling  │   CUD    │
│ (1)  │ (1)  │ Type   │  Address │  Address  │  (var)   │
└──────┴──────┴────────┴──────────┴───────────┴──────────┘
```

No SINTRAN source that makes or reads X.25 packets was found. That TAD uses such packets is an inference.

**HDLC.** The frame (flag, address, control, packet, FCS, flag) is the standard one and is seen in captured frames. TAD calls XMSG, and XMSG uses HDLC
links between systems; the TAD source itself says nothing about HDLC.

---

## 3. Guessed: the Call User Data field

[TAD-X25-CUD-Specification.md](TAD-X25-CUD-Specification.md) gives this layout:

```
Protocol ID: 0x01 0x02 0x00 0x00 (TAD)
Service Type: 0x00 (Interactive)
Terminal Type: 0x0100 (Generic)
Options: 0x40 (Remote echo)
```

X.25 does have a CUD field, but these values have no source behind them. Captured PAD frames hold the bytes `04 00 DA 10` and `04 00 DA 14`; what
they mean is not known. Do not build on the CUD values.

---

## 4. Not known from the source

1. How XMSG maps to X.25 packets, if it does at all for TAD.
2. What a CUD field for TAD holds, and whether the TAD version in `OSVTPN` has any part in it.
3. How a receiver tells TAD, routing and PAD traffic apart at the X.25 level. Captures show different frame formats.

An implementation can avoid these questions by working at the level of the XMSG calls. To settle them takes a capture of a real X.25 Call Request for
a TAD connection, or the X.25 source.
