; XCRLF at 171627B, 8 words (to the next FILSYS label 171637B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

171627  051040  	LDT I 40
171630  170415  	SAA 15
171631  153002  	MON 2		; OutByte / OUTBT (2B)
171632  153065  	MON 65		; ErrorMessage / QERMS (65B)
171633  170412  	SAA 12
171634  153002  	MON 2		; OutByte / OUTBT (2B)
171635  153065  	MON 65		; ErrorMessage / QERMS (65B)
171636  146142  	EXIT
