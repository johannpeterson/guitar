# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

LaTeX sources for printable guitar reference sheets. There is no application code, test suite or linter. Each `.tex` file in the top folder is a standalone document that builds its own PDF, with no shared preamble. The only includes are the settings files in `fretboards/`, which `fretboard.tex` loads and which don't build on their own. PDFs are tracked in git, so rebuild and commit the PDF along with its source.

The sheets come in two families:

- **`guitarchordschemes` diagrams:** `chord sheet.tex` (scales), `triads 3x8.tex`, and the `blank chords` and `chords double slack F` files, which print empty chord grids to fill in by hand.
- **Hand-drawn TikZ fretboards:** `fretboard.tex`, `phin.tex`, `phin_page.tex` and `Segovia.tex`. `phin.tex` draws a 3-string phin with only some frets. `phin.tex`, `phin_page.tex` and `Segovia.tex` hard-code the 12edo fret ratio, and only `fretboard.tex` handles other tunings.

In `Segovia.tex`, each diagram is a call to `\drawfretboard{title}{notes}{roots}`, where notes and roots are comma-separated `string/fret/finger` lists.

The `.nb` files are Mathematica notebooks.

## Dropbox placeholders

This folder, including `.git/`, is in Dropbox, so files can become online-only placeholders: 0 bytes on disk, with a `com.dropbox.placeholder` xattr. Reading one returns nothing and does not download it. A 0-byte file here is not necessarily empty, so never overwrite, delete or commit one on that assumption, and don't report its contents as blank.

Check with `xattr <file>`. If a file you need is a placeholder, ask the user to make it available offline in Dropbox. If every git command fails with `not a git repository` even though `.git/` exists, its files are probably placeholders.

## Build

```sh
pdflatex -interaction=nonstopmode -file-line-error "chord sheet.tex"
```

- Quote filenames, since many contain spaces.
- Always pass `-interaction=nonstopmode`. Without it, a LaTeX error leaves `pdflatex` waiting for input at a prompt.
- The user compiles from TeXShop, which runs `pdflatex --file-line-error --synctex=1 --shell-escape <file>`.
- `chord sheet.tex` builds to 4 pages. Its roughly 17pt `Overfull \hbox` warnings, one per diagram, are expected.

## Scale diagrams (`chord sheet.tex`)

Each scale is a `\scales[...]` block from the `guitarchordschemes` package, wrapped in `\resizebox{\textwidth}{!}{...}` and separated by `\vspace{\baselineskip}`.

Notes in `finger` and `root` are written `fret/string:finger`:

- **String:** 1 is high E and 6 is low E.
- **Fret:** counted relative to the diagram's `position`, not the nut. In `position = II`, fret `1` is the 2nd fret, so `2/5` in C Major is C on the 5th string, 3rd fret. Fret `0` is an open string, as in `0/6`, which has no finger number.
- **Finger:** 1 to 4.
- **Roots:** root notes go in `root`, not `finger`.

`fret-number` sets how many frets the diagram shows, so it must be at least as large as the highest fret used.

## `fretboard.tex`

Draws a fretboard from scratch in TikZ rather than using `guitarchordschemes`, with the nut at x = 0. The picture is rotated -90 degrees, so x runs down the page and the nut is at the top. The drawing lives in the `\fretboard` macro. Each `\fretboardpage{name}` in the document body loads `fretboards/name.tex` and prints one page with a title and two identical boards side by side. `make` builds every layout in `fretboards/` to its own `fretboard-NAME.pdf`, and `make fretboard-NAME-ROOT.pdf` builds it on another root (see the `Makefile` header). To build one layout as `fretboard-12edo.pdf` without make, run `pdflatex -interaction=nonstopmode -file-line-error -jobname=fretboard-12edo '\def\onlyfretboard{12edo}\input{fretboard}'`. To add an instrument or tuning, add a file there and a `\fretboardpage` line; the comment above `\fretboardpage` lists the required and optional settings. Page layout settings such as `\stringspacing` stay in `fretboard.tex` and apply to every page.

`\notenames` is optional: it lists every scale note ascending, one entry per step of `\edo`, and the names are shown just above each fret. Each string's names start from its `\tuning` note, which must match a `\notenames` entry exactly, so `\tuning` and `\notenames` must be spelled the same way. The lookup helpers are written in expl3. The optional `\scaleroot` (a `\notenames` entry, or its filename spelling such as `Fsharp`; either half of a slashed entry also works) prints each note's degree under its name, counted in steps of `\edo` above the root. The optional `\scale` (degrees above the root) shades scale notes, outlines the root and grays out the rest. Both can be set in the layout file or in `\fretboardpage`'s optional argument, as in `\fretboardpage[\def\scaleroot{C}\def\scale{0,2,4,5,7,9,11}]{12edo}`. Scale layouts such as `fretboards/19edo-major.tex` default to C and use `\scaleroot` in `\boardtitle`, so one file serves every root; `\scaleroot` is resolved to its `\notenames` spelling before the title prints. Fret `n` sits at `\scalelength * (1 - 2^(-n / \edo))`, and `\scalelength` (cm) is computed so the board always fills `\boardheight`.

The optional `\fretdots` lists the frets that get a position dot. The dots sit left of the leftmost string, halfway between frets, so they stay clear of the note names. `12edo.tex` uses 3, 5, 7 and 9, and `19edo.tex` uses 5, 8, 11 and 14. `\fretdoubledots` works the same way but draws two dots side by side, at the octave: 12 in 12 EDO and 19 in 19 EDO.

Only the playable part is drawn: strings stop `\stringrunout` past the last fret. They are left open-ended, and no bridge is drawn; the true bridge would be at x = `\scalelength`, off the drawing.
