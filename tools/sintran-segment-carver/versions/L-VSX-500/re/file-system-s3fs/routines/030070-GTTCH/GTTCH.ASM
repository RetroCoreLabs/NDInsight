; GTTCH at 030070B, 8 words (to the next FILSYS label 030100B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

030070  144067  	SWAP ST DX
030071  174000  	BSET ZRO SSPTM
030072  142200  	LBYT
030073  174200  	BSET ONE SSPTM
030074  175065  	BSKP ZRO 60 DA
030075  174055  	BSET ZRO 50 DA
030076  144067  	SWAP ST DX
030077  146142  	EXIT
