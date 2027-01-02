# Logical unit 2240B and its datafield: what ENNS0 reserves

Which SINTRAN unit the COSMOS Ethernet server ENNS0 reserves, and the code that does it. Read from
`Installation/Communication/Ethernet/x/encos-err-i-b01.brf` (MAIN=ENNS0 @031655) and
`Reference-Manuals/ND-860228-2-EN SINTRAN III Monitor Calls.md`.

`[V]` = decoded bytes or read manual, `[I]` = inferred.

**In short:** 2240B is the logical unit of Ethernet controller 0. ENNS0 reserves its input part. The
number is not written in the program; it is worked out at run time. That ENNS0 waits on it is normal
([ROOT-CAUSE-ENNS0-HANGS-INPUT-WAIT-LU2240B-2026-07-23.md](ROOT-CAUSE-ENNS0-HANGS-INPUT-WAIT-LU2240B-2026-07-23.md)).

---

## 1. The code [V]

Monitor calls: MON 322 = **GSGNO** GetSegmentNo; MON 124 = **PRSRV** ForceReserve
`(DeviceNo, IOflag, RTProgram, Stat)`; MON 125 = **PRLS** ForceRelease. PRSRV works **only on
peripheral devices and semaphores** (manual line 8967).
```
030375  153322  MON 322      ; [V] GSGNO GetSegmentNo ; A -> STA -118,B
030376  004612  STA -118,B
...
030405  045042  LDA I *42 =030447  ; param staging for the reserve
030406..030426  (compute DeviceNo/IOflag param block; DD MGRE byte-extract idiom)
030426  044607  LDA -121,B          ; A = DeviceNo argument for PRSRV
030427  153124  MON 124      ; [V] PRSRV ForceReserve(DeviceNo, IOflag, RTProgram, Stat)
030430  004616  STA -114,B          ; save returned Stat
030431  044616  LDA -114,B          ; A = Stat
030432  131012  JAZ  030444         ; [V] if Stat==0 (OK) -> jump to OK path @030444
                                    ;     if Stat!=0 (error) -> fall through @030433
--- PRSRV-NONZERO (error) path -------------------------------------------------
030433  044016  LDA *16 =030451     ; A = word@030451 = 030147
030434  054602  LDX -126,B          ; X = POSU context block ptr
030435  006006  STA 6,X             ; block[6] = 030147
030436  170462  SAA 50              ; A = 50B (=40 dec)
030437  006007  STA 7,X             ; block[7] = 50B
030440  135012  JPL I *12 =030452   ; <== RESUME-P. indirect via word@030452 = 0146547
030441  135012  JPL I *11 =030453
030442  170400  SAA 0
030443  135011  JPL I *11 =030454
--- OK path --------------------------------------------------------------------
030444  170401  SAA 1
030445  135007  JPL I *7 =030454
030446  001761              ; data
030447  001756  -> POSUERR   ; [V] POSUERR datafield pointer (001756B)
030450  044511
030451  030147              ; block[6] value used above
030452  146547              ; [V] pointer -> 0146547B (OUTSIDE ENNS0 image)
```

`[V]` The image occupies 001756B..073116B, so `0146547B` is **not ENNS0 code**. It is an external routine;
which one is not known. The block around it has the form this program uses after every monitor call to
report an error; `030447 = 001756 = POSUERR` is the error code variable.

PRSRV parameters (manual 8975-8978, `[V]`): 1 = logical device number, 2 = IOflag (0 = input part /
1 = output part), 3 = RT-description address (0 = own program), 4 = Stat (0 = OK; negative = *device
already reserved*).

---

## 2. What does not fit

`[V]` `JAZ 030444` (@030432) jumps to the OK path when Stat = 0. The waiting program shows P = 030440,
which is reached only by falling through, that is when Stat is not 0. The RT description at the same
time says that datafield 103356B is reserved by ENNS0. Two explanations are possible, and neither is
checked: the unit was already reserved (by an earlier start of ENNS0), or 103356B was reserved by an
earlier call and this PRSRV is for another unit.

T = 2 in the register list is not explained. Parameters of monitor calls are not passed in T here, so it
may be a leftover.

---

## 3. The unit and its datafield

- Datafield 103356B lies in the resident POF area 100000-110000B, for which
  `SINTRAN/OS/00-SINTRAN-ARCHITECTURE-OVERVIEW.md` section 5.3 gives *"Error device, line printers,
  SINTRAN communication, SIBAS internal devices."* `[V]` So it is a communication device, not a terminal
  or a disk.
- The COSMOS Ethernet option needs an "Ethernet Interface datafield" in the SINTRAN generation
  (ND-210580, page 1).
- The card: device numbers 140360B-140363B, ident code 140034B, interrupt level 12.
- 2240B (1184 decimal) is a logical number given at the SINTRAN generation. In the ENNS0 image the one
  word `002240` is the instruction `STZ -96,X` at 030327, and `103356` does not occur. `[V]`
- TCPP, the TCP/IP program, holds the same unit for Ethernet controller 0
  ([RUNNING-TCPIP-ON-RETROCORE.md](../../../../../Installation/Communication/TCP/RUNNING-TCPIP-ON-RETROCORE.md)).

Sources for the monitor calls: `Reference-Manuals/ND-860228-2-EN SINTRAN III Monitor Calls.md` lines
1442-1445, 2537, 8963-8978.
