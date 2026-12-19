; GETCH at 030062B, 6 words (to the next FILSYS label 030070B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

030062  144067  	SWAP ST DX
030063  142200  	LBYT
030064  175065  	BSKP ZRO 60 DA
030065  174055  	BSET ZRO 50 DA
030066  144067  	SWAP ST DX
030067  146142  	EXIT
