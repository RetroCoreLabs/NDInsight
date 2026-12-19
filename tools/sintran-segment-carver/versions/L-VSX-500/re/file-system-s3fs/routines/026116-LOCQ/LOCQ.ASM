; LOCQ at 026116B, 7 words (to the next FILSYS label 026125B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

026116  044024  	LDA 24
026117  153122  	MON 122		; ReserveResource / RESRV (122B)
026120  172401  	AAA 1
026121  131160  	JAZ 160		; -> 026301
026122  045022  	LDA I 22
026123  146404  	RADD AD1 0 DL
026124  124155  	JMP 155		; -> 026301
