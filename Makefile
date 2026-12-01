# Build the thesis from the command line.
# make: build main.pdf
# make watch: rebuild automatically whenever a file is saved
# make clean: remove auxiliary files, keep main.pdf
# make distclean: remove auxiliary files and main.pdf
# The LuaLaTeX settings live in .latexmkrc, so `latexmk` on its own
# (without make) builds the same way.

MAIN = main

.PHONY: all watch clean distclean

LATEXMK = latexmk

all:
	$(LATEXMK) $(MAIN).tex

watch:
	$(LATEXMK) -pvc -view=none $(MAIN).tex

clean:
	$(LATEXMK) -c $(MAIN).tex
	find . -type f \( \
		-name "*.aux" -o \
		-name "*.bbl" -o \
		-name "*.blg" -o \
		-name "*.bcf" -o \
		-name "*.run.xml" -o \
		-name "*.toc" -o \
		-name "*.lof" -o \
		-name "*.lot" -o \
		-name "*.out" -o \
		-name "*.log" -o \
		-name "*.fls" -o \
		-name "*.fdb_latexmk" \
	\) -exec rm -f {} +

distclean: clean
	$(LATEXMK) -C $(MAIN).tex
	rm -f $(MAIN).pdf $(MAIN).synctex.gz
