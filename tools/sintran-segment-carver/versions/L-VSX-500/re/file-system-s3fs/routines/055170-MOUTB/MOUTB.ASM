; MOUTB at 055170B, 14 words (to the next FILSYS label 055206B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

055170  170771  	SAA -7
055171  125014  	JMP I 14		; -> 055205   ; ptr 055205 holds 003776 = resident:SPOP
055172  004402  	STA ,B 2
055173  124375  	JMP -3		; -> 055170
055174  147417  	ROP NOOP
055175  003752  	STZ I ,B ,X -26
055176  000000  	STZ 0
055177  050124  	LDT 124
055200  053246  	LDT I ,X -132
055201  000026  	STZ 26
055202  030104  	STF 104
055203  037447  	LDF I ,B ,X 47
055204  053721  	LDT I ,B ,X -57
055205  003776  	STZ I ,B ,X -2
