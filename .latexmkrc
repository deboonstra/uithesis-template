# latexmk settings for this thesis.
#
# Running `latexmk` (or `make`) in this folder uses these settings, so
# the command line and VS Code always build the same way.

# Build main.tex unless another file is named on the command line
@default_files = ('main.tex');

# 4 = LuaLaTeX, which this template requires for PDF tagging
$pdf_mode = 4;
$dvi_mode = 0;
$postscript_mode = 0;

# Flags passed to lualatex:
# -synctex=1: jump between the source and the PDF in VS Code
# -interaction=nonstopmode: don't stop and wait at errors
# -file-line-error: report errors as file:line, which editors link to
set_tex_cmds('-synctex=1 -interaction=nonstopmode -file-line-error %O %S');

# Cleanup (`latexmk -c`, `make clean`, and the VS Code clean command)
# - remove the .bbl too, since BibTeX can always rebuild it from ref.bib
# - remove the run.xml files some packages write
# - remove the .aux file that \include writes for each chapter
# (ch_01.aux, appendix_a.aux, ...), which latexmk would otherwise leave
# behind. Only .aux files with a matching .tex file are touched.
$bibtex_use = 2;
$clean_ext = 'run.xml';
push @std_small_cleanup_files,
  grep { (my $tex = $_) =~ s/\.aux$/.tex/; -e $tex } glob('*.aux');

# `latexmk -C` (and `make distclean`) also removes the SyncTeX file
$clean_full_ext = 'synctex.gz';
