; TINFI at 164747B, 5 words (to the next FILSYS label 164754B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

164747  135047  	JPL I 47		; -> 165016   ; ptr 165016 holds 003752 = resident:EMCOM/SPUSH
164750  135047  	JPL I 47		; -> 165017   ; ptr 165017 holds 053047 = TUSSY
164751  124042  	JMP 42		; -> 165013
164752  044046  	LDA 46
164753  135046  	JPL I 46		; -> 165021   ; ptr 165021 holds 044777 = CLPAR
