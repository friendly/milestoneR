#' Print reference entries in various formats
#'
#' Format and print reference entries from the milestones database as text,
#' HTML, or BibTeX.
#'
#' @param ref A data frame from the [reference()] table (one or more rows),
#'   or a numeric vector of reference IDs (rid) to look up
#' @param result Output format: "text" for plain text citation (default),
#'   "html" for HTML formatted citation, "md" or "markdown" for markdown format,
#'   or "bibtex" for BibTeX entry
#' @param bibtex Logical; if TRUE, output as BibTeX entry (overrides `result`).
#'   Default is FALSE.
#'
#' @return A character vector with the formatted references (invisibly). The
#'   formatted references are also printed to the console.
#'
#' @details
#' The function formats references according to the reference type (article, book,
#' incollection, inproceedings). When `bibtex = TRUE`, it generates a proper
#' BibTeX entry using the `bibtexkey` field.
#'
#' If multiple references are provided (either as multiple rows or multiple IDs),
#' each reference is printed on a separate line with a blank line between them.
#'
#' @export
#'
#' @examples
#' \dontrun{
#' # Get references and print the first one
#' refs <- reference()
#' print_reference(refs[1, ])
#'
#' # Print multiple references
#' print_reference(refs[1:3, ])
#'
#' # Print as HTML
#' print_reference(refs[1, ], result = "html")
#'
#' # Print as markdown
#' print_reference(refs[1, ], result = "md")
#'
#' # Print as BibTeX
#' print_reference(refs[1, ], bibtex = TRUE)
#'
#' # Look up by reference ID
#' print_reference(261)
#'
#' # Look up multiple IDs
#' print_reference(c(261, 262, 263))
#' }
#'
print_reference <- function(ref, result = c("text", "html", "md", "markdown", "bibtex"), bibtex = FALSE) {

  result <- match.arg(result)

  # Normalize markdown option
  if (result == "markdown") {
    result <- "md"
  }

  # If bibtex = TRUE, override result
  if (bibtex) {
    result <- "bibtex"
  }

  # If ref is numeric, look up the ID(s)
  if (is.numeric(ref)) {
    ref_ids <- ref  # Save the original IDs for error messages
    .ref.env <- new.env()
    utils::data(reference, package = 'milestoneR', envir = .ref.env)
    all_refs <- .ref.env$reference
    ref <- all_refs[all_refs$rid %in% ref_ids, ]

    # Check if any IDs were not found
    if (nrow(ref) == 0) {
      stop("Reference ID(s) not found: ", paste(ref_ids, collapse = ", "))
    }
    missing_ids <- setdiff(ref_ids, ref$rid)
    if (length(missing_ids) > 0) {
      warning("Reference ID(s) not found: ", paste(missing_ids, collapse = ", "))
    }
  }

  # Ensure we have at least one row
  if (!is.data.frame(ref) || nrow(ref) == 0) {
    stop("ref must be a data frame with at least one row, or a numeric vector of reference IDs")
  }

  # Process each reference
  outputs <- character(nrow(ref))
  for (i in 1:nrow(ref)) {
    outputs[i] <- switch(result,
      text = .format_text_reference(ref[i, ]),
      html = .format_html_reference(ref[i, ]),
      md = .format_markdown_reference(ref[i, ]),
      bibtex = .format_bibtex_reference(ref[i, ])
    )
  }

  # Print with blank lines between entries
  for (i in seq_along(outputs)) {
    cat(outputs[i], "\n")
    if (i < length(outputs)) {
      cat("\n")  # Blank line between entries
    }
  }

  invisible(outputs)
}


#' Format reference as plain text
#' @noRd
.format_text_reference <- function(ref) {
  .format_reference_with(ref, emph = function(x) paste0("_", x, "_"))
}


#' Format reference as HTML (simple semantic HTML without CSS classes)
#' @noRd
.format_html_reference <- function(ref) {
  ref <- .html_escape_df(ref)
  .format_reference_with(ref,
                         strong = function(x) paste0("<strong>", x, "</strong>"),
                         emph = function(x) paste0("<em>", x, "</em>"))
}


#' Format reference as Markdown
#' @noRd
.format_markdown_reference <- function(ref) {
  .format_reference_with(ref,
                         strong = function(x) paste0("**", x, "**"),
                         emph = function(x) paste0("*", x, "*"))
}


#' Format reference as BibTeX
#' @noRd
.format_bibtex_reference <- function(ref) {
  # Start with entry type and key
  entry_type <- as.character(ref$type)
  key <- if (!is.na(ref$bibtexkey)) ref$bibtexkey else paste0("ref", ref$rid)

  lines <- paste0("@", entry_type, "{", key, ",")

  # Helper to add field
  add_field <- function(field_name, field_value, comma = TRUE) {
    if (!is.na(field_value) && field_value != "NULL" && nchar(field_value) > 0) {
      value <- gsub('"', '\\\\"', field_value)  # Escape quotes
      ending <- if (comma) "," else ""
      paste0("  ", field_name, " = {", value, "}", ending)
    } else {
      NULL
    }
  }

  # Add fields based on type
  fields <- list(
    add_field("author", ref$author),
    add_field("title", ref$title),
    add_field("journal", ref$journal),
    add_field("booktitle", ref$booktitle),
    add_field("year", ref$year),
    add_field("volume", ref$volume),
    add_field("number", ref$number),
    add_field("pages", ref$pages),
    add_field("month", ref$month),
    add_field("publisher", ref$publisher),
    add_field("address", ref$address),
    add_field("editor", ref$editor),
    add_field("note", ref$note),
    add_field("abstract", ref$abstract, comma = FALSE)  # Last field, no comma
  )

  # Remove NULL entries and add to lines
  fields <- Filter(Negate(is.null), fields)
  if (length(fields) > 0) {
    # Remove comma from last field
    fields[[length(fields)]] <- sub(",$", "", fields[[length(fields)]])
    lines <- c(lines, unlist(fields))
  }

  lines <- c(lines, "}")

  paste(lines, collapse = "\n")
}


#' Format a reference, with the markup of one print format
#'
#' Shared by all the print formats, so that they show the same fields in the same way.
#' `strong()` and `emph()` add the markup of the format; the fields of `ref` must already be
#' escaped for it. The rules: an article or chapter title in quotes, a book title in italics;
#' the journal, or a booktitle that differs from the title, in italics; then editor, volume
#' and number, pages, address and publisher (for any type that has them), and the note.
#' An edited volume with no author leads with its editor(s), marked "(Ed.)" or "(Eds.)".
#' Parts are joined with ". ", or just " " after a part that already ends in a period (e.g.
#' an author "John, V." or a publisher "n.p.").
#' @noRd
.format_reference_with <- function(ref, strong = identity, emph = identity) {
  has <- function(x) {
    x <- as.character(x)
    length(x) == 1 && !is.na(x) && nzchar(x) && x != "NULL"
  }
  type <- if (has(ref$type)) as.character(ref$type) else ""
  is_part <- type %in% c("article", "inproceedings", "incollection")

  # each part, and its text without markup (to see whether it ends in a period)
  parts <- character()
  raw <- character()
  add <- function(part, plain = part) {
    parts <<- c(parts, part)
    raw <<- c(raw, plain)
  }

  # An edited volume with no author leads with its editor(s), e.g. "Thrower, N. J. W. (Ed.)"
  lead_editor <- !has(ref$author) && has(ref$editor)
  if (has(ref$author)) {
    add(strong(ref$author), ref$author)
  } else if (lead_editor) {
    ed <- paste(ref$editor, if (grepl("&| and ", ref$editor)) "(Eds.)" else "(Ed.)")
    add(strong(ed), ed)
  }
  if (has(ref$year)) add(paste0("(", ref$year, ")"))
  if (has(ref$title)) {
    if (is_part) add(paste0('"', ref$title, '"')) else add(emph(ref$title), ref$title)
  }

  if (has(ref$journal)) {
    add(emph(ref$journal), ref$journal)
  } else if (has(ref$booktitle) && !identical(ref$booktitle, ref$title)) {
    add(paste0("In: ", emph(ref$booktitle)), ref$booktitle)
  }
  if (has(ref$editor) && !lead_editor) add(paste0("(Ed. ", ref$editor, ")"))

  if (type == "article") {
    if (has(ref$volume)) {
      add(paste0(ref$volume, if (has(ref$number)) paste0("(", ref$number, ")")))
    }
  } else {
    if (has(ref$volume)) add(paste0("Vol. ", ref$volume))
    if (has(ref$number)) add(paste0("No. ", ref$number))
  }
  if (has(ref$pages)) add(paste0("pp. ", ref$pages))

  if (has(ref$publisher)) {
    add(if (has(ref$address)) paste0(ref$address, ": ", ref$publisher) else ref$publisher)
  } else if (has(ref$address)) {
    add(ref$address)
  }

  if (has(ref$note)) add(paste0("[", ref$note, "]"))

  if (length(parts) == 0) return("")
  sep <- ifelse(endsWith(raw[-length(raw)], "."), " ", ". ")
  paste0(c(rbind(parts, c(sep, ""))), collapse = "")
}
