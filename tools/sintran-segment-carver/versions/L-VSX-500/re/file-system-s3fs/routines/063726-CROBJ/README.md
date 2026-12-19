# CROBJ 063726B - create an object (a new file name, or a new version)

S3FS (segment 006, L07), 063726B-064145B; the code runs across the label `NIPIT` 064000B.

Steps (read in the bytes):
1. `SEPOB` splits the file spec into directory/user/name; `,B41` = directory, `,B42` = user,
   `,B43` = caller's D (063733B-063742B).
2. `GUSAC`: if its A has bit 4 set: error 70B. `GNFLA`: if its A has bit 3 set: error 70B
   (063743B-063756B). What the bits mean is NOT VALIDATED.
3. Fields of the name descriptor set to 20B, 4, 5 (063757B-063767B, same constants as `GFILI`),
   `SEPFS` splits name/type/version, `GVERS` gives the version asked for (`,B50`, 1 if none).
4. If the spec starts with `'` (47B): `DLPAR` (063777B-064025B).
5. `GOBJI`: is the name there already? Found and T not 0: error 76B; found and T = 0: go on.
   Not found with error 56B or 57B: go on. Other errors: return them (064034B-064050B).
6. `COBJE` makes the entry (see `../061502-COBJE`); `,B46` = (block, index). Then for versions 2..
   the number asked: `CNEWV` once each (064057B-064071B).
7. Return T = directory, A and D = the addresses of two double words in its own frame (,B44 and
   ,B46: the entry of the last version made and of the first), X = caller's D (064072B-064105B).
   How callers use those addresses is NOT VALIDATED.

Errors leave through `GDIRA` + `XUNLO` (064112B-064117B): on error CROBJ lets go of the directory lock (word 3 of what `GDIRA` gives), so the lock is held from earlier while it runs.

NOT VALIDATED: the texts of 70B, 76B; what `CNEWV` does (makes one more version).
