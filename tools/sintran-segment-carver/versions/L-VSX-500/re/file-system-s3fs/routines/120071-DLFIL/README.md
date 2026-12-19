# DLFIL 120071B - the delete command: delete a run of versions

S3FS (segment 006, L07), 120071B-120232B. Frame 120B words.

## Steps (read in the bytes)
1. 120071B sets SSK, so the name is parsed with `FLPAR`; a caller entering at 120072B with SSK
   clear gets `CLPAR` instead (120105B-120113B).
2. `REMCH`: a name on another machine goes to the resident `FILUS` (120114B-120125B).
3. `GFILI` finds the file: T = directory, and through X two object indexes, a first one
   (`,B111:B112`) and a last one (`,B114:B115`) (120126B-120142B).
4. Loop (120143B-120171B), from the first index:
   - `GNEXV` gives the next version (kept in `,B116:B117`);
   - `GFIAC` gives the caller's access to it; **bit 4 clear = error 70B** (ndfs-c calls access
     bit 4 "directory / delete", `NDFS_ACC_DIRECTORY`);
   - **`DLOBJ`** deletes it (see `routines/064146-DLOBJ/README.md`; error 105B if it is open);
   - stop after the last index, else go on with the next version.
5. `WBFBU` (the bit file), `GDIRA`, unlock the directory.

So one DELETE-FILE can delete several versions, one by one, each checked for access first; an
error stops the loop with the earlier versions already gone.

Measured on lane 2 (nd-lang run S3GV1, `docs/measurements/s3fs-vs-ndfs-c-2026-12-19.md`): with `;v`
only version v is deleted; with no version all of them. The version number is the place in the version
list: after deleting `;2` of three, the old `;3` is shown as `;2`.