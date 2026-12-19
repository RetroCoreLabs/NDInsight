; PPREF at 032532B, 16 words (to the next FILSYS label 032552B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

032532  146141  	RADD CLD SL DD
032533  135076  	JPL I 76		; -> 032631   ; ptr 032631 holds 040730 = OUTRC
032534  051145  	LDT I 145
032535  066557  	SUB ,X ,B 157
032536  072145  	AND ,X 145
032537  020163  	STD 163
032540  074563  	ORA ,B 163
032541  072145  	AND ,X 145
032542  066440  	SUB ,X ,B 40
032543  070162  	AND 162
032544  062546  	ADD ,X ,B 146
032545  064570  	SUB ,B 170
032546  035040  	LDF I 40
032547  020040  	STD 40
032550  023400  	STD I ,B ,X 0
032551  124345  	JMP -33		; -> 032516
