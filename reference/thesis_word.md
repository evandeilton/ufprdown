# Render the thesis as a Word document

Output format for the `output` field of the YAML header of the main Rmd
file. It builds a Microsoft Word version of the thesis. Citations follow
the same ABNT style as
[`thesis_pdf`](https://evandeilton.github.io/ufprdown/reference/thesis_pdf.md).

## Usage

``` r
thesis_word(...)
```

## Arguments

- ...:

  Further arguments passed to
  [`word_document2`](https://pkgs.rstudio.com/bookdown/reference/html_document2.html).

## Value

A Word document.

## Examples

``` r
if (FALSE) { # \dontrun{
# In the YAML header:
# output:
#   ufprdown::thesis_word: default
} # }
```
