; ISTCK at 054724B, 13 words (to the next FILSYS label 054741B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

054724  044431  	LDA ,B 31
054725  156410  	SHA ZIN 10
054726  060430  	ADD ,B 30
054727  004401  	STA ,B 1
054730  040404  	MIN ,B 4
054731  124006  	JMP 6		; -> 054737
054732  044426  	LDA ,B 26
054733  131403  	JAF 3		; -> 054736
054734  170447  	SAA 47
054735  124002  	JMP 2		; -> 054737
054736  170445  	SAA 45
054737  004402  	STA ,B 2
054740  124256  	JMP -122		; -> 054616
