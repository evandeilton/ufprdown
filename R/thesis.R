#' Render the thesis as PDF
#'
#' Output format for the \code{output} field of the YAML header of the main
#' Rmd file. It builds the PDF with the UFPR LaTeX template (class
#' \code{ppginf.cls}).
#'
#' Citations and the reference list follow the UFPR normalization manual
#' (2nd ed., 2024), which applies ABNT NBR 10520:2023 and NBR 6023:2018. The
#' style is \code{csl/abnt-ufpr.csl}, set in the \code{csl} field of the YAML
#' header, together with a Lua filter that the format adds on its own. The
#' filter resolves the citations and writes author-in-text citations as
#' "Nelder e Wedderburn (1972)", while citations in parentheses keep the
#' semicolon, "(Nelder; Wedderburn, 1972)". In the reference list it takes
#' the subtitle out of the bold and puts the first word of an entry by title
#' in capitals. The filter needs pandoc 2.19.1 or later.
#'
#' The template is written for pdfLaTeX and for citations processed by
#' pandoc. Other LaTeX engines and the \code{natbib} and \code{biblatex}
#' citation packages are not supported and raise an error.
#'
#' @export
#'
#' @param toc Logical. If \code{TRUE}, includes the table of contents
#'   (default: \code{TRUE}).
#' @param toc_depth Positive integer, number of heading levels listed in the
#'   table of contents. The default, 5, lists all levels, from the primary
#'   to the quinary section, as the UFPR manual asks.
#' @param highlight Syntax highlighting style. The default,
#'   \code{"monochrome"}, prints code in black, as the UFPR manual asks for
#'   the text. Other options: \code{"default"}, \code{"tango"},
#'   \code{"pygments"}, \code{"kate"}, \code{"espresso"}, \code{"zenburn"}
#'   and \code{"haddock"}. Use \code{NULL} to turn highlighting off.
#' @param latex_engine LaTeX engine. Only \code{"pdflatex"} is supported.
#' @param citation_package Citation processor. Only \code{"default"}
#'   (pandoc citeproc with the CSL style) is supported.
#' @param pandoc_args Character vector of additional command line arguments
#'   for pandoc. \code{--top-level-division=chapter} is always added.
#' @param ... Further arguments passed to \code{\link[bookdown]{pdf_book}}.
#'
#' @return A modified \code{pdf_document} output format based on the UFPR
#'   LaTeX template.
#'
#' @examples
#' \dontrun{
#' # In the YAML header of index.Rmd:
#' # output:
#' #   ufprdown::thesis_pdf: default
#' # csl: csl/abnt-ufpr.csl
#'
#' # Or from the R console:
#' bookdown::render_book("index.Rmd", "ufprdown::thesis_pdf")
#' }
thesis_pdf <- function(toc = TRUE, toc_depth = 5, highlight = "monochrome",
                       latex_engine = "pdflatex", citation_package = "default",
                       pandoc_args = NULL, ...) {
  # The template loads pdfLaTeX-only packages (inputenc, mathptmx, helvet).
  if (!identical(latex_engine, "pdflatex")) {
    stop(
      "ufprdown::thesis_pdf() supports only latex_engine = \"pdflatex\".",
      call. = FALSE
    )
  }
  # The template has no natbib or biblatex setup; the ABNT style is CSL.
  if (!identical(citation_package, "default")) {
    stop(
      "ufprdown::thesis_pdf() supports only citation_package = \"default\"; ",
      "citations are formatted by pandoc with csl/abnt-ufpr.csl.",
      call. = FALSE
    )
  }

  base <- bookdown::pdf_book(
    template = "template.tex",
    toc = toc,
    toc_depth = toc_depth,
    highlight = highlight,
    keep_tex = TRUE,
    latex_engine = latex_engine,
    citation_package = citation_package,
    # Primary sections are LaTeX chapters; user arguments come after.
    pandoc_args = c("--top-level-division=chapter", pandoc_args),
    ...
  )

  base <- add_abnt_filter(base)

  # The LaTeX cleanup does not know the lists of quadros and of algorithms.
  post <- base$post_processor
  base$post_processor <- function(metadata, input, output, clean, verbose) {
    out <- post(metadata, input, output, clean, verbose)
    if (clean) {
      unlink(paste0(sub("\\.[^.]*$", "", basename(output)), c(".loq", ".loa")))
    }
    out
  }

  # Default knitr chunk options
  base$knitr$opts_chunk$comment <- NA

  old_opt <- getOption("bookdown.post.latex")
  options(bookdown.post.latex = fix_envs)
  on.exit(options(bookdown.post.latex = old_opt))

  base
}

#' Render the thesis as a web page (gitbook)
#'
#' Output format for the \code{output} field of the YAML header of the main
#' Rmd file. It builds an interactive web version of the thesis. Citations
#' follow the same ABNT style as \code{\link{thesis_pdf}}.
#'
#' @param ... Further arguments passed to \code{\link[bookdown]{gitbook}}.
#'
#' @export
#' @return A gitbook web page.
#'
#' @examples
#' \dontrun{
#' # In the YAML header:
#' # output:
#' #   ufprdown::thesis_gitbook: default
#' }
thesis_gitbook <- function(...) {
  base <- bookdown::gitbook(
    split_by = "chapter+number",
    config = list(toc = list(
      collapse = "section",
      before = '<li><a href="./">Tese UFPR</a></li>',
      after = '<li><a href="https://github.com/rstudio/bookdown" target="blank">Publicado com bookdown</a></li>',
      ...
    ))
  )

  base <- add_abnt_filter(base)
  base$knitr$opts_chunk$comment <- NA
  base$knitr$opts_chunk$fig.align <- "center"

  base
}

#' Render the thesis as a Word document
#'
#' Output format for the \code{output} field of the YAML header of the main
#' Rmd file. It builds a Microsoft Word version of the thesis. Citations
#' follow the same ABNT style as \code{\link{thesis_pdf}}.
#'
#' @param ... Further arguments passed to
#'   \code{\link[bookdown]{word_document2}}.
#'
#' @export
#' @return A Word document.
#'
#' @examples
#' \dontrun{
#' # In the YAML header:
#' # output:
#' #   ufprdown::thesis_word: default
#' }
thesis_word <- function(...) {
  base <- bookdown::word_document2(...)

  base <- add_abnt_filter(base)
  base$knitr$opts_chunk$comment <- NA
  base$knitr$opts_chunk$fig.align <- "center"

  base
}

#' Render the thesis as an ebook (epub)
#'
#' Output format for the \code{output} field of the YAML header of the main
#' Rmd file. It builds an ebook (epub) version of the thesis. Citations
#' follow the same ABNT style as \code{\link{thesis_pdf}}.
#'
#' @param ... Further arguments passed to
#'   \code{\link[bookdown]{epub_book}}.
#'
#' @export
#' @return An ebook in epub format.
#'
#' @examples
#' \dontrun{
#' # In the YAML header:
#' # output:
#' #   ufprdown::thesis_epub: default
#' }
thesis_epub <- function(...) {
  base <- bookdown::epub_book(...)

  base <- add_abnt_filter(base)
  base$knitr$opts_chunk$comment <- NA
  base$knitr$opts_chunk$fig.align <- "center"

  base
}

#' Add the ABNT citation filter to an output format
#'
#' Appends the Lua filter \code{lua/abnt-ufpr.lua} to the filters of an
#' output format. The filter completes the style \code{csl/abnt-ufpr.csl}
#' and resolves the citations itself, so that it also works when pandoc
#' receives \code{--citeproc} after the filters, as rmarkdown does.
#'
#' @param format An rmarkdown output format.
#' @return The output format, with the filter appended when pandoc is
#'   2.19.1 or later and unchanged otherwise.
#' @keywords internal
add_abnt_filter <- function(format) {
  # The filter calls pandoc.utils.citeproc(), available from pandoc 2.19.1.
  if (!rmarkdown::pandoc_available("2.19.1")) {
    return(format)
  }
  filter <- system.file("lua", "abnt-ufpr.lua", package = "ufprdown", mustWork = TRUE)
  format$pandoc$lua_filters <- c(format$pandoc$lua_filters, filter)
  format
}

#' Corrige ambientes LaTeX
#'
#' Função interna que remove linhas em branco extras ao redor de ambientes
#' LaTeX gerados pelo pandoc, evitando espaçamento indesejado no PDF.
#'
#' @param x Vetor de caracteres com as linhas do arquivo LaTeX.
#' @return Vetor de caracteres modificado.
#' @keywords internal
fix_envs <- function(x) {
  beg_reg <- "^\\s*\\\\begin\\{.*\\}"
  end_reg <- "^\\s*\\\\end\\{.*\\}"
  i3 <- if (length(i1 <- grep(beg_reg, x))) (i1 - 1)[grepl("^\\s*$", x[i1 - 1])]

  i3 <- c(
    i3,
    if (length(i2 <- grep(end_reg, x))) (i2 + 1)[grepl("^\\s*$", x[i2 + 1])]
  )
  if (length(i3)) x <- x[-i3]
  x
}
