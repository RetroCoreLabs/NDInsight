; XTAKQ at 026136B, 8 words (to the next FILSYS label 026146B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

026136  170400  	SAA 0
026137  174020  	BSET ZRO SSK
026140  124010  	JMP 10		; -> 026150
026141  164640  	IOX 640	; TERM33 Read Input Data (Read)
026142  164632  	IOX 632
026143  164635  	IOX 635
026144  165110  	IOX 1110	; TERM38 Read Input Data (Read)
026145  165117  	IOX 1117	; TERM38 Write Output Control (Write) [b0=Enable interrupt on ready for transfer; b1-15=(unused)]
