; SLRMO at 027530B, 10 words (to the next FILSYS label 027542B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

027530  135006  	JPL I 6		; -> 027536   ; ptr 027536 holds 000374 = resident:7WHO/ER237/GET0/VDCSE
027531  044006  	LDA 6
027532  131003  	JAZ 3		; -> 027535
027533  044412  	LDA ,B 12
027534  005004  	STA I 4
027535  125004  	JMP I 4		; -> 027541   ; ptr 027541 holds 010341 = resident:RET
027536  000374  	STZ -4
027537  000004  	STZ 4
027540  146345  	RADD CM1 CLD SL DA
027541  010341  	STT -37
