; CLEAS at 142574B, 16 words (to the next FILSYS label 142614B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

142574  146141  	RADD CLD SL DD
142575  135015  	JPL I 15		; -> 142612   ; ptr 142612 holds 040730 = OUTRC
142576  022040  	STD ,X 40
142577  020040  	STD 40
142600  020040  	STD 40
142601  020047  	STD 47
142602  146114  	RADD CLD SD DL
142603  146142  	EXIT
142604  000003  	STZ 3
142605  050124  	LDT 124
142606  010506  	STT ,B 106
142607  141566  	USER5
142610  033646  	STF I ,B ,X -132
142611  003776  	STZ I ,B ,X -2
142612  040730  	MIN ,B -50
142613  142063  	SKP IF DB UEQ ST
