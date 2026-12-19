; REMSG at 136603B, 8 words (to the next FILSYS label 136613B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

136603  021041  	STD I 41
136604  146145  	RADD CLD SL DA
136605  146131  	RADD CLD SB DD
136606  170016  	SAB 16
136607  135036  	JPL I 36		; -> 136645   ; ptr 136645 holds 003752 = resident:EMCOM/SPUSH
136610  004412  	STA ,B 12
136611  146105  	RADD CLD 0 DA
136612  124010  	JMP 10		; -> 136622
