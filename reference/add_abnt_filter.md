# Add the ABNT citation filter to an output format

Appends the Lua filter `lua/abnt-ufpr.lua` to the filters of an output
format. The filter completes the style `csl/abnt-ufpr.csl` and resolves
the citations itself, so that it also works when pandoc receives
`--citeproc` after the filters, as rmarkdown does.

## Usage

``` r
add_abnt_filter(format)
```

## Arguments

- format:

  An rmarkdown output format.

## Value

The output format, with the filter appended when pandoc is 2.19.1 or
later and unchanged otherwise.
