# Builds one PDF per layout in fretboards/: fretboards/NAME.tex becomes fretboard-NAME.pdf.
#
#   make                          build every layout that is out of date
#   make fretboard-12edo.pdf      build one layout
#   make clean                    remove the .aux and .log files from these builds

LAYOUT_SRC := $(wildcard fretboards/*.tex)
LAYOUTS    := $(basename $(notdir $(LAYOUT_SRC)))

PDFLATEX := pdflatex -interaction=nonstopmode -file-line-error

.PHONY: all clean
# A failed build still writes a PDF, so delete it to make the next make retry.
.DELETE_ON_ERROR:

all: $(LAYOUTS:%=fretboard-%.pdf)

# A layout can \input another one, as 19edo-c-major does with 19edo, so every PDF depends on every layout file.
fretboard-%.pdf: fretboards/%.tex fretboard.tex $(LAYOUT_SRC)
	$(PDFLATEX) -jobname=fretboard-$* '\def\onlyfretboard{$*}\input{fretboard}'

clean:
	rm -f $(LAYOUTS:%=fretboard-%.aux) $(LAYOUTS:%=fretboard-%.log)
