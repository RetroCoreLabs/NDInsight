; RNGCL at 077770B, 7 words (to the next FILSYS label 077777B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

077770  135026  	JPL I 26		; -> 100016   ; ptr 100016 holds 027542 = RSCAL
077771  054417  	LDX ,B 17
077772  050416  	LDT ,B 16
077773  044422  	LDA ,B 22
077774  135020  	JPL I 20		; -> 100014   ; ptr 100014 holds 011236 = resident:DBTRA
077775  050413  	LDT ,B 13
077776  135017  	JPL I 17		; -> 100015   ; ptr 100015 holds 001224 = resident:COPYB
