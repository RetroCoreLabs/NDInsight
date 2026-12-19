; DMULT at 033761B, 15 words (to the next FILSYS label 034000B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

033761  021021  	STD I 21
033762  146145  	RADD CLD SL DA
033763  146131  	RADD CLD SB DD
033764  170010  	SAB 10
033765  135016  	JPL I 16		; -> 034003   ; ptr 034003 holds 003752 = resident:EMCOM/SPUSH
033766  146157  	RADD CLD SA DX
033767  146115  	RADD CLD SD DA
033770  135014  	JPL I 14		; -> 034004   ; ptr 034004 holds 033676 = MPYAT
033771  020406  	STD ,B 6
033772  146175  	RADD CLD SX DA
033773  135011  	JPL I 11		; -> 034004   ; ptr 034004 holds 033676 = MPYAT
033774  146117  	RADD CLD SD DX
033775  024406  	LDD ,B 6
033776  146075  	RADD SX DA
033777  020402  	STD ,B 2
