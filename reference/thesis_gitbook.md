# Render the thesis as a web page (gitbook)

Output format for the `output` field of the YAML header of the main Rmd
file. It builds an interactive web version of the thesis. Citations
follow the same ABNT style as
[`thesis_pdf`](https://evandeilton.github.io/ufprdown/reference/thesis_pdf.md).

## Usage

``` r
thesis_gitbook(...)
```

## Arguments

- ...:

  Further arguments passed to
  [`gitbook`](https://pkgs.rstudio.com/bookdown/reference/gitbook.html).

## Value

A gitbook web page.

## Examples

``` r
if (FALSE) { # \dontrun{
# In the YAML header:
# output:
#   ufprdown::thesis_gitbook: default
} # }
```
