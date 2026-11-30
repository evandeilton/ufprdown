# Render the thesis as PDF

Output format for the `output` field of the YAML header of the main Rmd
file. It builds the PDF with the UFPR LaTeX template (class
`ppginf.cls`).

## Usage

``` r
thesis_pdf(
  toc = TRUE,
  toc_depth = 5,
  highlight = "monochrome",
  latex_engine = "pdflatex",
  citation_package = "default",
  pandoc_args = NULL,
  ...
)
```

## Arguments

- toc:

  Logical. If `TRUE`, includes the table of contents (default: `TRUE`).

- toc_depth:

  Positive integer, number of heading levels listed in the table of
  contents. The default, 5, lists all levels, from the primary to the
  quinary section, as the UFPR manual asks.

- highlight:

  Syntax highlighting style. The default, `"monochrome"`, prints code in
  black, as the UFPR manual asks for the text. Other options:
  `"default"`, `"tango"`, `"pygments"`, `"kate"`, `"espresso"`,
  `"zenburn"` and `"haddock"`. Use `NULL` to turn highlighting off.

- latex_engine:

  LaTeX engine. Only `"pdflatex"` is supported.

- citation_package:

  Citation processor. Only `"default"` (pandoc citeproc with the CSL
  style) is supported.

- pandoc_args:

  Character vector of additional command line arguments for pandoc.
  `--top-level-division=chapter` is always added.

- ...:

  Further arguments passed to
  [`pdf_book`](https://pkgs.rstudio.com/bookdown/reference/pdf_book.html).

## Value

A modified `pdf_document` output format based on the UFPR LaTeX
template.

## Details

Citations and the reference list follow the UFPR normalization manual
(2nd ed., 2024), which applies ABNT NBR 10520:2023 and NBR 6023:2018.
The style is `csl/abnt-ufpr.csl`, set in the `csl` field of the YAML
header, together with a Lua filter that the format adds on its own. The
filter resolves the citations and writes author-in-text citations as
"Nelder e Wedderburn (1972)", while citations in parentheses keep the
semicolon, "(Nelder; Wedderburn, 1972)". In the reference list it takes
the subtitle out of the bold and puts the first word of an entry by
title in capitals. The filter needs pandoc 2.19.1 or later.

The template is written for pdfLaTeX and for citations processed by
pandoc. Other LaTeX engines and the `natbib` and `biblatex` citation
packages are not supported and raise an error.

## Examples

``` r
if (FALSE) { # \dontrun{
# In the YAML header of index.Rmd:
# output:
#   ufprdown::thesis_pdf: default
# csl: csl/abnt-ufpr.csl

# Or from the R console:
bookdown::render_book("index.Rmd", "ufprdown::thesis_pdf")
} # }
```
