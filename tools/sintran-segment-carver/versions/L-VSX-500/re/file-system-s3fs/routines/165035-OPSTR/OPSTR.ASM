; OPSTR at 165035B, 11 words (to the next FILSYS label 165050B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

165035  170010  	SAB 10
165036  135043  	JPL I 43		; -> 165101   ; ptr 165101 holds 003752 = resident:EMCOM/SPUSH
165037  135043  	JPL I 43		; -> 165102   ; ptr 165102 holds 053047 = TUSSY
165040  124036  	JMP 36		; -> 165076
165041  044042  	LDA 42
165042  135042  	JPL I 42		; -> 165104   ; ptr 165104 holds 044777 = CLPAR
165043  124033  	JMP 33		; -> 165076
165044  130003  	JAP 3		; -> 165047
165045  170574  	SAA 174
165046  124030  	JMP 30		; -> 165076
165047  020406  	STD ,B 6
