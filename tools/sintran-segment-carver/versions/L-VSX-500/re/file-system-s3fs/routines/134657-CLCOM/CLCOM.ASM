; CLCOM at 134657B, 9 words (to the next FILSYS label 134670B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

134657  021031  	STD I 31
134660  146145  	RADD CLD SL DA
134661  146131  	RADD CLD SB DD
134662  170006  	SAB 6
134663  135026  	JPL I 26		; -> 134711   ; ptr 134711 holds 003752 = resident:EMCOM/SPUSH
134664  044402  	LDA ,B 2
134665  135033  	JPL I 33		; -> 134720   ; ptr 134720 holds 136506 = CLPRT
134666  135031  	JPL I 31		; -> 134717   ; ptr 134717 holds 134721 = WNKER
134667  124361  	JMP -17		; -> 134650
