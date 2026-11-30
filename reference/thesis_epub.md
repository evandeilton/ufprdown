# Render the thesis as an ebook (epub)

Output format for the `output` field of the YAML header of the main Rmd
file. It builds an ebook (epub) version of the thesis. Citations follow
the same ABNT style as
[`thesis_pdf`](https://evandeilton.github.io/ufprdown/reference/thesis_pdf.md).

## Usage

``` r
thesis_epub(...)
```

## Arguments

- ...:

  Further arguments passed to
  [`epub_book`](https://pkgs.rstudio.com/bookdown/reference/epub_book.html).

## Value

An ebook in epub format.

## Examples

``` r
if (FALSE) { # \dontrun{
# In the YAML header:
# output:
#   ufprdown::thesis_epub: default
} # }
```
