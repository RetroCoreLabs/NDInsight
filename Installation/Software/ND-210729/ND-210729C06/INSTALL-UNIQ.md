# INSTALL-UNIQ (UNIQUE C06): start with no floppy

> Status: PARTIAL. Only the start of the installer is recorded: it is started with no floppy entered, and left
> with ESC at its first question. The install itself has not been run on real SINTRAN or on sintranx.

## 1. Which file this is

`INSTALL-UNIQ:PROG`, 156710 bytes, md5 `373dcdde4b7efe86946ffa79b2c1975c`. The same file (by md5, extracted
from copies of the images) is user FLOPPY-USER's `INSTALL-UNIQ:PROG` on:

| Floppy | Image md5 (catalogue) |
|---|---|
| 210729C06-XX-01D | `2abd75c55fe3ead746551796bc111c1f` |
| 210729C06-XX-01D | `9591c485d18aa320bdd166f48b43fe5f` |
| 211245C06-XX-01D | `e430d2f4f464e3b600eaa32ee42134f3` |

Other UNIQUE floppies (C03, C11, C13) carry an `INSTALL-UNIQ:PROG` of another size. The product itself is
described in [../README.md](../README.md).

## 2. What was typed

As SYSTEM, the installer copied to user SYSTEM, no floppy entered:

1. `INSTALL-UNIQ`
2. ESC at the question `Directory name /Main directory/ : `

## 3. What it prints

```
Illegal user name
^ENTER def_user
               ^

First substring-expression equal to or less than zero!
^@delete-user-files <fullname(pos+1:<_find(fullname(pos:),':')>-4)>,n
                                                    ^

The first character in the symbol name must be a letter
^@delete-user-files <fullname(pos+1:<_find(fullname(pos:),':')>-4)>,n
                                                       ^

Second substring-expression less than zero!
^@delete-user-files <fullname(pos+1:<_find(fullname(pos:),':')>-4)>,n
                                    ^

ILLEGAL CHARACTER IN PARAMETER
^@delete-user-files !22D,n
 ^
____________________________________________________________
The user DIALOG-SYS must be created so that the installation
program may be loaded and executed from this user.
____________________________________________________________

On which directory do you want to give DIALOG-SYS pages.'
List of entered directories:


DIR INDEX 0 : DISC-75MB-1 UNIT 0 : PACK-ONE

Directory name /Main directory/ : 

>> ESCAPE <<

Exit from INSTALL before ending

You will need to run INSTALL:PROG again to complete process
```

The error lines come from the installer's own command language. Why they come is NOT VALIDATED; starting it
from the floppy by its full name has not been run.

## 4. Real SINTRAN and sintranx

| Step | Real SINTRAN (boot 98) | sintranx m23 | Same? |
|---|---|---|---|
| `INSTALL-UNIQ`, then ESC at the directory question | the text in 3 | the same | SAME (every byte from `Illegal user name` to `complete process`) |

## 5. Not measured yet

- The install from the floppy, started by its full name, up to its end.
- What it does when DIALOG-SYS already exists.

## 6. Sources

- Real SINTRAN: lane-2 boot 98 (row MLB98 in nd-lang `tools/image/lane2-commands`), a copy of the base8 pack
  (md5 `76b596e9e24c9029ed741b1387aa7eae`), SYSTEM, the installer put on SYSTEM from the sintranx test root.
- sintranx m23 (build md5 `4aa52e02b386bc2d3c48e92b182f4761`), a private copy of the test root, SYSTEM.
