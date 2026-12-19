; UNLCQ at 034062B, 18 words (to the next FILSYS label 034104B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

034062  021014  	STD I 14
034063  146145  	RADD CLD SL DA
034064  146131  	RADD CLD SB DD
034065  170011  	SAB 11
034066  135011  	JPL I 11		; -> 034077   ; ptr 034077 holds 003752 = resident:EMCOM/SPUSH
034067  135011  	JPL I 11		; -> 034100   ; ptr 034100 holds 004735 = resident:M1MEX/MTOMA
034070  135011  	JPL I 11		; -> 034101   ; ptr 034101 holds 026277 = UNLQ
034071  055011  	LDX I 11
034072  002014  	STZ ,X 14
034073  040404  	MIN ,B 4
034074  170767  	SAA -11
034075  125006  	JMP I 6		; -> 034103   ; ptr 034103 holds 003776 = resident:SPOP
034076  147417  	ROP NOOP
034077  003752  	STZ I ,B ,X -26
034100  004735  	STA ,B -43
034101  026277  	LDD ,X -101
034102  004007  	STA 7
034103  003776  	STZ I ,B ,X -2
