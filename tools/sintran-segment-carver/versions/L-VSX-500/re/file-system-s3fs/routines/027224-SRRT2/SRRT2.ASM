; SRRT2 at 027224B, 9 words (to the next FILSYS label 027235B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

027224  046001  	LDA ,X 1
027225  174375  	BSET ONE 170 DA
027226  006001  	STA ,X 1
027227  044166  	LDA 166
027230  153422  	IRW 20 DP
027231  170404  	SAA 4
027232  150306  	MST PID
027233  150307  	MST PIE
027234  150402  	ION
