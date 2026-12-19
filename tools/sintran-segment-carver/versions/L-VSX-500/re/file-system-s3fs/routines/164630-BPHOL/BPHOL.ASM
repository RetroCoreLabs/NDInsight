; BPHOL at 164630B, 12 words (to the next FILSYS label 164644B)
; cut from segments-ref/006-S3FS/006-S3FS.asm (nd100-dis, base 26000B).
; "ptr X holds Y = NAME": the JPL I / JMP I pointer word resolved one level, read from 006-S3FS.bin.
; A label does NOT prove a routine entry: some labels are tables or mid-routine entries.

164630  007772  	STA I ,B ,X -6
164631  057173  	LDX I ,X 173
164632  164704  	IOX 704
164633  000377  	STZ -1
164634  000133  	STZ 133
164635  055111  	LDX I 111
164636  053740  	LDT I ,B ,X -40
164637  055566  	LDX I ,B 166
164640  060151  	ADD 151
164641  055206  	LDX I -172
164642  120022  	MPY 22
164643  010500  	STT ,B 100
