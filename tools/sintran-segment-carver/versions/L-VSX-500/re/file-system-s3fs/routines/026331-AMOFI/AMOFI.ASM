; AMOFI at 026331B, 3 words (to the next FILSYS label 026334B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

026331  012030  	STT ,X 30
026332  135101  	JPL I 101		; -> 026433   ; ptr 026433 holds 000374 = resident:7WHO/ER237/GET0/VDCSE
026333  124002  	JMP 2		; -> 026335
