; WLOCQ at 026106B, 8 words (to the next FILSYS label 026116B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

026106  044033  	LDA 33
026107  153124  	MON 124		; ForceReserve / PRSRV (124B)
026110  044032  	LDA 32
026111  153123  	MON 123		; ReleaseResource / RELES (123B)
026112  044031  	LDA 31
026113  153122  	MON 122		; ReserveResource / RESRV (122B)
026114  044027  	LDA 27
026115  153123  	MON 123		; ReleaseResource / RELES (123B)
