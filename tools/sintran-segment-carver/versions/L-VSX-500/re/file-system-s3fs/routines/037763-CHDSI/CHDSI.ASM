; CHDSI at 037763B, 13 words (to the next FILSYS label 040000B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

037763  021154  	STD I 154
037764  146145  	RADD CLD SL DA
037765  146131  	RADD CLD SB DD
037766  170020  	SAB 20
037767  135151  	JPL I 151		; -> 040140   ; ptr 040140 holds 003752 = resident:EMCOM/SPUSH
037770  135151  	JPL I 151		; -> 040141   ; ptr 040141 holds 050323 = GNFLA
037771  124144  	JMP 144		; -> 040135
037772  004416  	STA ,B 16
037773  175105  	BSKP ZRO 100 DA
037774  124135  	JMP 135		; -> 040131
037775  050401  	LDT ,B 1
037776  054144  	LDX 144
037777  146037  	RADD SB DX
