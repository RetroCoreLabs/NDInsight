; NDPIT at 034000B, 6 words (to the next FILSYS label 034006B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

034000  170770  	SAA -10
034001  125004  	JMP I 4		; -> 034005   ; ptr 034005 holds 003776 = resident:SPOP
034002  147417  	ROP NOOP
034003  003752  	STZ I ,B ,X -26
034004  033676  	STF I ,B ,X -102
034005  003776  	STZ I ,B ,X -2
