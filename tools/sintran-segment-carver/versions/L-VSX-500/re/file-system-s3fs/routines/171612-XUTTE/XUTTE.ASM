; XUTTE at 171612B, 13 words (to the next FILSYS label 171627B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

171612  142200  	LBYT
171613  146161  	RADD CLD ST DD
171614  070052  	AND 52
171615  171047  	SAT 47
171616  142065  	SKP IF DA UEQ ST
171617  124007  	JMP 7		; -> 171626
171620  051047  	LDT I 47
171621  153002  	MON 2		; OutByte / OUTBT (2B)
171622  153065  	MON 65		; ErrorMessage / QERMS (65B)
171623  146116  	RADD CLD SD DT
171624  173401  	AAX 1
171625  124362  	JMP -16		; -> 171607
171626  146142  	EXIT
