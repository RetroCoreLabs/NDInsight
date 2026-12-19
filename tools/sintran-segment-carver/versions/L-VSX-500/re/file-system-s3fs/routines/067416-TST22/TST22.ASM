; TST22 at 067416B, 12 words (to the next FILSYS label 067432B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

067416  171022  	SAT 22
067417  140065  	SKP IF DA EQL ST
067420  124002  	JMP 2		; -> 067422
067421  146142  	EXIT
067422  004402  	STA ,B 2
067423  050403  	LDT ,B 3
067424  135005  	JPL I 5		; -> 067431   ; ptr 067431 holds 067612 = FCLOS
067425  124310  	JMP -70		; -> 067335
067426  124307  	JMP -71		; -> 067335
067427  146345  	RADD CM1 CLD SL DA
067430  067050  	SUB I ,X 50
067431  067612  	SUB I ,B ,X -166
