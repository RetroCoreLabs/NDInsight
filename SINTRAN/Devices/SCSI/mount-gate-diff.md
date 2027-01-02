# How COLDE handles an SMD disc and a SCSI disc (SINTRAN III VSX/500 K)

`@ENTER-DIRECTORY` takes two different ways through the routine `COLDE` (cold-enter-directory) for an SMD disc (`DISC-75-1`)
and a SCSI disc (`DISC-SCSI-1`). This page tells where the ways part, which values are tested, and what each way does. Both
ways are normal: the branch does **not** refuse the SCSI disc.

If a SCSI mount stops after the read of the last block, this branch is not the reason. Look at the size check and the `RDIV`
instruction: [SCSI-ENTER-DIRECTORY-COMPLETE.md](SCSI-ENTER-DIRECTORY-COMPLETE.md).

**Sources.** Two instruction traces of SINTRAN III K on an emulator, one with each disc (the traces are not in this repository),
the carved segment `tools/sintran-segment-carver/versions/K-VSX-500/segments/006-S3FS.bin` (load base 26000B), and the symbols in
`SINTRAN/NPL-SOURCE/SYMBOLS/K05/`. All numbers are octal unless marked. L07 symbols do not fit K: the same address has another name there.

| Routine | K05 address |
|---|---|
| `ENDIR` | 127774 |
| `COLDE` | 125270 |
| `RCBLO`, read disc block | 032433 |

`ENDIR` runs once in both traces, and `RCBLO` 13 to 15 times.

---

## The branch at 126305

```
126277  174200   BSET ONE SSPTM
126300  131047   JAZ 47
126301  004430   STA 30,B          ; mem[B+30] := A
126302  044425   LDA 25,B          ; A := mem[B+25], the logical device number
126303  171400   SAX 0             ; X := 0
126304  053067   LDT ,X I *67      ; T := 001100 in both traces
126305  140065   SKP IF DA EQL ST  ; skip the next instruction if A == T
126306  124004   JMP *4            ; A != T: to 126312
126307                             ; A == T: go on here
```

The words are the same in the carved segment. It is executed once in each mount, at program level 1.

| | SMD `DISC-75-1` | SCSI `DISC-SCSI-1` |
|---|---|---|
| `A = mem[B+25]` (B = 132473) | 001100 | 002210 |
| `T` | 001100 | 001100 |
| way | skip, 126307 | jump, 126312 |
| what follows | directory read at once | general device connect |

001100 (576 decimal) and 002210 (1160 decimal) are the logical device numbers of the two discs. The same value is loaded earlier, at 126016
`LDA 34,B`. What the 001100 that T is compared with stands for is not known. It is the same for both discs, so it does not come from the directory
that is entered; it may be the device of the main directory (a guess). In the SINTRAN source 1100 is the SMD controller's entry, `BIGDI,1100,17` with
ident code 17 (`SINTRAN/NPL-SOURCE/NPL/PH-P2-START-BASE.NPL`).

The branch comes long before the first SCSI command (INQUIRY) in the trace, so nothing the disc answers can change it.

## The way for a SCSI disc

1. The subroutine at 011577 splits the logical device number 002210 into device group 22 and unit.
2. `011634 LDX ,X I *11` looks the group up in the device table, and gives the SCSI device datafield 031600, which is stored at 126320
   (`STA 31,B`).
3. The flags word of the datafield is used (126276 reads it, 126327 stores it): see below.
4. At 130015 the work is handed over. The process goes back to the scheduler (026000 `MST PID`) and waits: the connect is asynchronous.
5. The SCSI driver does INQUIRY and READ CAPACITY, and reads the last block of the disc (129311 decimal, the control record, with a good
   checksum).
6. When that is finished and the size is accepted, block 0 with the directory master is read.

## The flags word of the device datafield

| Device | Word 0 of the datafield | Hex |
|---|---|---|
| SCSI, `mem[164414]` | 103325 | 0x86D5 |
| SMD | 012314 | 0x14CC |

The bits that differ (SCSI/SMD): 15 (1/0), 12 (0/1), 9 (1/0), 4 (1/0), 3 (0/1), 0 (1/0). The word is already in memory when the mount starts. It is set
at boot or at system generation, and does not depend on what the disc holds. What each bit means is not known.

## Two things to know when traces are compared

- The same virtual address holds different code at different times, because of the overlays in PIT and S3SRPIT. Compare the instruction word
  as well as the address. At 032704 and 044767 the two traces have different code.
- The name lookup at 027074 (12 times) and the loop 126033-126152 (112000 to 114042) are the same for both discs.
