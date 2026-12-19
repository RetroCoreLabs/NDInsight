; PUTCH at 030100B, 4 words (to the next FILSYS label 030104B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

030100  144067  	SWAP ST DX
030101  142600  	SBYT
030102  144067  	SWAP ST DX
030103  146142  	EXIT
