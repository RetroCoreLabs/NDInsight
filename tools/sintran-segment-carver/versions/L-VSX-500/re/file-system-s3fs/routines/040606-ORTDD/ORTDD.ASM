; ORTDD at 040606B, 8 words (to the next FILSYS label 040616B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

040606  021033  	STD I 33
040607  146145  	RADD CLD SL DA
040610  146131  	RADD CLD SB DD
040611  170021  	SAB 21
040612  135030  	JPL I 30		; -> 040642   ; ptr 040642 holds 003752 = resident:EMCOM/SPUSH
040613  171001  	SAT 1
040614  010420  	STT ,B 20
040615  124007  	JMP 7		; -> 040624
