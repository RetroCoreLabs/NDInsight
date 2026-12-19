; BMOFF at 026334B, 13 words (to the next FILSYS label 026351B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

026334  135077  	JPL I 77		; -> 026433   ; ptr 026433 holds 000374 = resident:7WHO/ER237/GET0/VDCSE
026335  170401  	SAA 1
026336  004421  	STA ,B 21
026337  000427  	STZ ,B 27
026340  045074  	LDA I 74
026341  131003  	JAZ 3		; -> 026344
026342  044073  	LDA 73
026343  124005  	JMP 5		; -> 026350
026344  045072  	LDA I 72
026345  135072  	JPL I 72		; -> 026437   ; ptr 026437 holds 010376 = resident:LOGPH
026346  131402  	JAF 2		; -> 026350
026347  135071  	JPL I 71		; -> 026440   ; ptr 026440 holds 000215 = resident:ER126/ERRFA
026350  125071  	JMP I 71		; -> 026441   ; ptr 026441 holds 026716 = YFPUT+116
