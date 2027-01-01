<!--
FLOPPY INSTALL RECORD TEMPLATE - copy to
  Installation/Software/<ND-XXXXX>/<ND-XXXXXv>/INSTALL-FROM-FLOPPY.md
One page per product version that has been installed from its floppy for a test, on real
SINTRAN III (booted on nd100x, or a real machine) and/or on sintranx. Add a row for it to the
"Installed from floppy for a test" table in Installation/Software/README.md.

Rules:
- The page is for a stranger who wants to install the product. Log folders, command files, run
  numbers, dates of test runs and bug ids are working notes: keep them outside this repository.
- Say once, near the top, which machine or emulator the results are from.
- A fact that was not measured is written "not measured yet". Never fill a gap with a guess.
- No drive letters, home folders or names of private repositories.
- Keep the dialogue exactly as the screen printed it.
-->
# Installing <product name> <version> from floppy

> Status: <COMPLETE (installed and checked) | PARTIAL (see "Not measured yet") | FAILED (see "Known problems")>
> Version page: [README.md](README.md) - Product: [../README.md](../README.md)

## 1. The floppy

| Volume name | Catalogue id | Image md5 | Disk n of m |
|---|---|---|---|
| `<vol>` | `<nd-xxxxx-vNN-dN-xxxxxxxx>` | `<md5>` | <1 of 1> |

Source: norskdata-software-archive `catalog/floppies.json`. Installer program on the floppy:
`<(FLOPPY-USER)NAME:PROG>` or "none".

## 2. Before you start

- **Pack / root used:** <SINTRAN version and generation, or sintranx>.
- **Products that must be installed first:** <e.g. reentrant ND-500 monitor, LINKAGE-LOADER>.
- **Users and space:** <users that must exist, pages given>.
- **Logged in as / terminal type:** <SYSTEM, type 93>.

## 3. What was typed, and every question with its answer

```
<command typed at @>
<question exactly as printed>        -> <answer typed, or RETURN>
...
```

Floppy changes: <at which prompt each floppy was put in>.

## 4. Files the install made

| User | File (name:type) | Pages or bytes | md5 |
|---|---|---|---|
| <SYSTEM> | <NAME:PSEG> | <n> | <md5 or "not measured yet"> |

Files changed (not new): <e.g. (SYSTEM)DESCRIPTION-FILE:DESC md5 a to b>.
How the list was made: <ndtool -t before/after diff | not measured yet>.

## 5. How to check it worked

<The command and what it printed: e.g. LIST-STANDARD-DOMAINS line, a compile of a small
source with its result line.>

## 6. Real SINTRAN and sintranx

| Step | Real SINTRAN | sintranx | Same? |
|---|---|---|---|
| <step> | <what it printed> | <what it printed, or "not run yet"> | <SAME / DIFFERS / -> |

## 7. Known problems

- <the problem, in one line: what was typed and what came back>.

## 8. Not measured yet

- <every gap, one per line>.

## 9. Sources

- <manual, product sheet, file on the floppy or public repository - something the reader can open>.
