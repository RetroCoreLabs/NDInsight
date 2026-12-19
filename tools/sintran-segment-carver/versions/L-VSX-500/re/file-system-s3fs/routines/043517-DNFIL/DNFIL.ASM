; DNFIL at 043517B, 14 words (to the next FILSYS label 043535B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043517  051525  	LDT I ,B 125
043520  047105  	LDA I ,X 105
043521  053440  	LDT I ,B ,X 40
043522  043111  	MIN I ,X 111
043523  046105  	LDA ,X 105
043524  020116  	STD 116
043525  040515  	MIN ,B 115
043526  042440  	MIN ,X ,B 40
043527  040516  	MIN ,B 116
043530  042040  	MIN ,X 40
043531  052131  	LDT ,X 131
043532  050105  	LDT 105
043533  035040  	LDF I 40
043534  023400  	STD I ,B ,X 0
