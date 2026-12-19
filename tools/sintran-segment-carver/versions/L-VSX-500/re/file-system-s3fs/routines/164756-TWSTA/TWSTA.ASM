; TWSTA at 164756B, 17 words (to the next FILSYS label 164777B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

164756  170574  	SAA 174
164757  124034  	JMP 34		; -> 165013
164760  020411  	STD ,B 11
164761  045041  	LDA I 41
164762  135041  	JPL I 41		; -> 165023   ; ptr 165023 holds 010500 = resident:LOCK/XLOCK
164763  024411  	LDD ,B 11
164764  146154  	RADD CLD SA DL
164765  146116  	RADD CLD SD DT
164766  025036  	LDD I 36
164767  146061  	RADD ST DD
164770  147155  	RADD ADC CLD SA DA
164771  146045  	RADD SL DA
164772  021032  	STD I 32
164773  044032  	LDA 32
164774  171400  	SAX 0
164775  006406  	STA ,X ,B 6
164776  044030  	LDA 30
