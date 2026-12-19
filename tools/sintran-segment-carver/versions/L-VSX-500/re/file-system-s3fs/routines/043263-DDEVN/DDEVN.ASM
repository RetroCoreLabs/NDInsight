; DDEVN at 043263B, 8 words (to the next FILSYS label 043273B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

043263  051501  	LDT I ,B 101
043264  042105  	MIN ,X 105
043265  053111  	LDT I ,X 111
043266  041505  	MIN I ,B 105
043267  020116  	STD 116
043270  040515  	MIN ,B 115
043271  042472  	MIN ,X ,B 72
043272  020047  	STD 47
