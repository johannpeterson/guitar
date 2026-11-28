# Builds PDFs from the layouts in fretboards/.
#
#   make                                     every layout, on its own root, as fretboard-NAME.pdf
#   make fretboard-12edo.pdf                 one layout
#   make fretboard-19edo-major-Fsharp.pdf    one layout on another root
#   make all-roots LAYOUT=19edo-major        one layout on every note of its \notenames
#   make clean                               remove the .aux and .log files from these builds
#   make help                                show this help and the available layouts
#
# Roots are spelled as in a filename: C, Fsharp, Bflat. For a note with two names, such as
# E♯/F♭ in 19 EDO, either spelling works (Esharp or Fflat).

LAYOUT_SRC := $(wildcard fretboards/*.tex)
LAYOUTS    := $(basename $(notdir $(LAYOUT_SRC)))

PDFLATEX := pdflatex -interaction=nonstopmode -file-line-error

.PHONY: all all-roots clean help
# A failed build still writes a PDF, so delete it to make the next make retry.
.DELETE_ON_ERROR:

all: $(LAYOUTS:%=fretboard-%.pdf)

# fretboard-NAME.pdf builds fretboards/NAME.tex. If there's no such file, the part after the
# last dash is the root: fretboard-19edo-major-Fsharp.pdf is fretboards/19edo-major.tex on F#.
# A layout can \input another one, as 19edo-major does with 19edo, so every PDF depends on every layout file.
fretboard-%.pdf: fretboard.tex $(LAYOUT_SRC)
	@stem='$*'; \
	if [ -f "fretboards/$$stem.tex" ]; then layout="$$stem"; root=''; \
	else \
	  layout="$${stem%-*}"; root="$${stem##*-}"; \
	  [ -f "fretboards/$$layout.tex" ] || { echo "No layout for $@: there is no fretboards/$$stem.tex or fretboards/$$layout.tex" >&2; exit 1; }; \
	fi; \
	setroot=''; [ -z "$$root" ] || setroot='\def\onlyroot{'"$$root"'}'; \
	echo "$(PDFLATEX) -jobname=fretboard-$$stem '\\def\\onlyfretboard{$$layout}$$setroot\\input{fretboard}'"; \
	$(PDFLATEX) -jobname="fretboard-$$stem" '\def\onlyfretboard{'"$$layout"'}'"$$setroot"'\input{fretboard}'

# Asks LaTeX for the layout's notes, then builds the layout on each one.
all-roots:
	@[ -n "$(LAYOUT)" ] || { echo 'Name a layout, as in: make all-roots LAYOUT=19edo-major' >&2; exit 1; }
	@roots=$$($(PDFLATEX) -jobname=fretboard-roots '\def\onlyfretboard{$(LAYOUT)}\def\listroots{}\input{fretboard}' | sed -n 's/^FRETBOARDROOT: //p'); \
	rm -f fretboard-roots.aux fretboard-roots.log fretboard-roots.pdf; \
	[ -n "$$roots" ] || { echo "Couldn't list the notes of fretboards/$(LAYOUT).tex; it needs \\notenames" >&2; exit 1; }; \
	$(MAKE) $$(for r in $$roots; do printf 'fretboard-%s-%s.pdf ' '$(LAYOUT)' "$$r"; done)

clean:
	rm -f fretboard-*.aux fretboard-*.log

# Prints the comment at the top of this file, then the layouts in fretboards/.
help:
	@sed -n '/^#/!q; s/^# \{0,1\}//p' $(firstword $(MAKEFILE_LIST))
	@echo
	@echo 'Layouts:'
	@printf '  %s\n' $(sort $(LAYOUTS))
