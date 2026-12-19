; NOMIR at 106176B, 12 words (to the next FILSYS label 106212B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

106176  147417  	ROP NOOP
106177  003752  	STZ I ,B ,X -26
106200  000021  	STZ 21
106201  000203  	STZ -175
106202  031075  	STF I 75
106203  000006  	STZ 6
106204  120067  	MPY 67
106205  117352  	FDV I ,X -26
106206  120470  	MPY ,B 70
106207  120236  	MPY -142
106210  120233  	MPY -145
106211  003776  	STZ I ,B ,X -2
