# University of Iowa Thesis Template (LaTeX)

A LaTeX template for University of Iowa theses and dissertations. It follows the Graduate College formatting rules, including the readability standards introduced in fall 2026, and builds a tagged, accessible PDF with LuaLaTeX.

The example chapters are short and double as documentation. Each one shows a feature you will likely need (headings, citations, equations, figures with alt text, tagged tables, appendices). The equations, figures, and tables use an ordinary least squares (OLS) regression fit to R's `iris` data as a running example, and `script.R` shows how an analysis writes figures and tables straight into the thesis. Read them once, then replace them with your own writing.

## Requirements

- **TeX Live 2025 or newer** (or MacTeX 2026+). PDF tagging needs LaTeX 2026-06-01 or later, and the build stops with a clear message if your version is older. MiKTeX should also work if it's fully up to date.
- **LuaLaTeX** and **latexmk**, both included in TeX Live and MacTeX.
- **make** (optional). It comes with macOS (Xcode command line tools) and Linux. On Windows you can skip it and use `latexmk` directly.
- **R** with the **ggplot2**, **knitr**, and **kableExtra** packages (optional), to rerun `script.R`. Without R the thesis still builds from the figures and tables already in the folder.
- **VS Code** or **Positron** with the **LaTeX Workshop** extension (optional).
- **tex-fmt** (optional), for formatting `.tex` files in VS Code or **Positron**. See [Formatting](#formatting).

Check your TeX version with `lualatex --version`.

## Building from the command line

From the template folder:

```sh
make # build main.pdf
make watch # rebuild every time you save a file
make clean # remove auxiliary files, keep main.pdf
make distclean # remove auxiliary files and main.pdf
```

No make? Run latexmk directly. It reads `.latexmkrc`, so the result is the same:

```sh
latexmk # build main.pdf
latexmk -c # clean up
```

Building the PDF never runs R. When you change the analysis, run `script.R` yourself (for example `Rscript script.R` in a terminal, or source it in Positron or RStudio), then rebuild. The thesis picks up the new figures and tables.

latexmk runs LuaLaTeX and BibTeX as many times as needed, so references and cross-references always resolve.

## Building in VS Code or Positron

Positron reads the same `.vscode/settings.json`, so these steps work in both.

1. Open the template folder (File > Open Folder).
2. Install LaTeX Workshop when VS Code or Poistron suggests it (it's listed in `.vscode/extensions.json`).
3. Open any `.tex` file and build with **Ctrl+Alt+B** (**Cmd+Option+B** on a Mac), the green play button in the LaTeX Workshop sidebar, or the command palette.
4. View the PDF with **Ctrl+Alt+V** (**Cmd+Option+V**). Ctrl+click (Cmd+click) in the PDF jumps to the matching line in the source.

`.vscode/settings.json` sets up two recipes:

- **make** (default) runs `make`, exactly like the command line.
- **latexmk (no make)** runs `latexmk` directly, for Windows or anywhere `make` isn't installed. Pick it with "LaTeX Workshop: Build with recipe" from the command palette, or move it to the top of the recipe list to make it the default.

To update the figures and tables, source `script.R` in Positron's R console (or run it however you like) before building. It expects the thesis folder as the working directory, which is the default when you open the folder. `script.R` also utilizes the **here** R package to manage file locations. For **here**, ensure your thesis directory includes either `.here` or `.git`.

Other settings worth knowing:

- Builds only happen when you ask. To rebuild on every save, change `latex-workshop.latex.autoBuild.run` from `"never"` to `"onSave"`.
- `main.tex` is always the root file, even when a chapter is open. If you put the thesis inside a subfolder of a bigger repository, update `latex-workshop.latex.search.rootFiles.include` to point at it (for example, `"thesis/main.tex"`).

## List of files

```
main.tex              preamble and the list of chapters; start here
front.tex             title, author, committee, abstracts, dedication
ch_01.tex ... ch_04.tex   chapters
back.tex              turns off numbering before the references
references.tex        bibliography setup
appendix_a.tex        appendix
ref.bib               your references
script.R              example OLS analysis that writes the figures and tables
latex/
  uithesis26.sty      page layout, headings, front matter (rarely edited)
  commands.tex        your custom commands, plus \thesisfig and thesistbl
  chicago.bst         Chicago author-year bibliography style
figures/ch-03/ ...    figures, one folder per chapter (written by script.R)
tables/ch-03/ ...     tables written by R or other software (script.R)
.latexmkrc            build settings shared by make, latexmk, and VS Code
Makefile              command-line build
.vscode/              VS Code or Poistron settings and recommended extensions
```

## Getting started

1. **Fill in `front.tex`.** Title, name, degree, department, graduation date, committee, abstracts, acknowledgments, and dedication. Turn optional pages on or off with the `\...true` / `\...false` switches at the top.
2. **Update the PDF metadata in `main.tex`.** The `\hypersetup` block holds the title, author, subject, and keywords that show up in the PDF properties. The readability standards require these.
3. **Write your chapters.** Replace the example text. Each chapter starts with `\doublespace` and `\Chapter{Title} \label{ch:...}`.
4. **Add references to `ref.bib`.** Cite with `\citet{key}` or `\citep{key}`.

### Adding a chapter or appendix

1. Copy a chapter file, for example `ch_04.tex` to `ch_05.tex`.
2. Add `ch_05` to the `\includeonly` list **and** add `\include{ch_05}` in the document body of `main.tex`.
3. For a second appendix, start `appendix_b.tex` with `\Appendix{Title}` only. `\appendix` goes in the first appendix and nowhere else.

### Faster builds while writing

Comment out chapters in the `\includeonly` list in `main.tex` to skip them. Page numbers and cross-references stay as they were in the last full build. Put everything back before you submit.

## Figures, tables, and accessibility

- **Figures:** use `\thesisfig[alt text]{ch-03/file.pdf}` instead of `\includegraphics`. Alt text is plain text describing what the figure shows. If you leave it out, the log warns you, which makes it easy to find what's missing.
- **Tables:** wrap them in `\begin{thesistbl}[\small] ... \end{thesistbl}` and caption them with `\captionof{table}{...}`. The first row is tagged as the header. For two header rows, add `\tagpdfsetup{table/header-rows={1,2}}` inside the environment.
- **Tables from R:** write just the `tabular` to a file, then `\input` it inside `thesistbl`. `script.R` does this with `knitr::kable(format = "latex")` and `kableExtra::kable_styling(table.envir = NULL)`, then removes the empty `\begin{}` and `\end{}` that kableExtra leaves behind.
- **Before you submit,** check the final PDF with the free [PAC](https://pac.pdf-accessibility.org/) checker or Adobe Acrobat's accessibility check.

## Formatting

The VS Code settings format `.tex` files with [tex-fmt](https://github.com/WGUNDERWOOD/tex-fmt). On MacOS, install it with `brew install tex-fmt`, `cargo install tex-fmt`, or a binary from its releases page. If you'd rather not, change `"latex-workshop.formatting.latex"` to `"latexindent"` in `.vscode/settings.json`, which ships with TeX Live.

## Troubleshooting

- **"This document requires LaTeX 2026-06-01 or later."** Update TeX Live (`tlmgr update --self --all`) or install the current release.
- **References show as `??`.** Run `make` again, or `make clean && make` if it persists.
- **VS Code builds the wrong file or can't find `make`.** Check the root file setting above, or switch to the "latexmk (no make)" recipe.
- **Strange errors after moving files around.** Run `make clean` and rebuild. Stale `.aux` files cause most mysterious LaTeX errors.

## Credits

The style file goes back to Larry Peterson (1998), with revisions by John Castelloe (1999), Patrick Breheny (2009), and Daniel Erik Boonstra (2026), who updated it for the fall 2026 readability standards and PDF tagging. Check the current Graduate College thesis requirements before you submit. This template is a starting point, not a guarantee of approval.
