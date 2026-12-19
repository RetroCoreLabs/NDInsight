; TUSME at 164674B, 9 words (to the next FILSYS label 164705B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

164674  135040  	JPL I 40		; -> 164734   ; ptr 164734 holds 050124 = GDIRT
164675  124003  	JMP 3		; -> 164700
164676  135037  	JPL I 37		; -> 164735   ; ptr 164735 holds 010506 = resident:UNLOC/XUNLO
164677  040404  	MIN ,B 4
164700  044036  	LDA 36
164701  135034  	JPL I 34		; -> 164735   ; ptr 164735 holds 010506 = resident:UNLOC/XUNLO
164702  170613  	SAA -165
164703  125034  	JMP I 34		; -> 164737   ; ptr 164737 holds 003776 = resident:SPOP
164704  004402  	STA ,B 2
