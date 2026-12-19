; BDUMP at 041723B, 7 words (to the next FILSYS label 041732B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

041723  021053  	STD I 53
041724  146145  	RADD CLD SL DA
041725  146131  	RADD CLD SB DD
041726  170011  	SAB 11
041727  135050  	JPL I 50		; -> 041777   ; ptr 041777 holds 003752 = resident:EMCOM/SPUSH
041730  010410  	STT ,B 10
041731  124007  	JMP 7		; -> 041740
