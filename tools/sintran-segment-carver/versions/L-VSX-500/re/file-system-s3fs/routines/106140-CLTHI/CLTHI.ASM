; CLTHI at 106140B, 12 words (to the next FILSYS label 106154B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

106140  171001  	SAT 1
106141  140065  	SKP IF DA EQL ST
106142  124006  	JMP 6		; -> 106150
106143  044040  	LDA 40
106144  146035  	RADD SB DA
106145  135040  	JPL I 40		; -> 106205   ; ptr 106205 holds 117352 = MRENF
106146  124026  	JMP 26		; -> 106174
106147  124022  	JMP 22		; -> 106171
106150  044523  	LDA ,B 123
106151  171002  	SAT 2
106152  140065  	SKP IF DA EQL ST
106153  124005  	JMP 5		; -> 106160
