#' A milestone's record, as an editor sees it
#'
#' Gathers everything stored for one milestone: every field with its stored value, the
#' authors, references, keywords, aspects and subjects it links to (by their keys, as in the
#' YAML files), its media items, credit for contributors, and a list of **flags** for
#' problems worth fixing. Printing it gives a compact view that fits one console screen.
#'
#' This is the editor's view of a milestone. For the reader's view (formatted text,
#' references in full), use [print_milestone()].
#'
#' The record can come from the package data (`dir = NULL`) or from a folder of YAML files
#' as written by [export_milestones_yaml()] (`dir = "data-raw/yaml"` in a clone of the
#' package's repository), so an editor can see a file as it is now, before the package data
#' are rebuilt. From a YAML folder, only the milestone's own file and the shared files
#' (`authors.yaml`, `references.yaml`, `vocabulary.yaml`) are read, so a problem in another
#' milestone's file does not stop it, as it would stop [read_milestones_yaml()].
#'
#' @section Flags:
#' A flag is added for each of these:
#'
#' * no `tag`, `description` or `location`; a missing or unreadable `date`;
#' * no image among the media items (a link to a web page is not an image);
#' * no `added` or `modified` date, or one that can't be read as a date;
#' * a `status` other than `draft` or `published`;
#' * an author, reference, keyword, aspect or subject that is not in the shared files (or,
#'   in the package data, a link to an id that is not in its table);
#' * an HTML entity (`&eacute;`, `&#039;`) or LaTeX markup (`\emph{...}`, `` \`e ``) left in
#'   the text of the milestone, its media items, or the references it cites. Braces alone
#'   are not flagged: in BibTeX they keep capital letters, as in `{P}aris`;
#' * a quotation mark without a partner in the text of the milestone or its media items. A
#'   straight double quote opens or closes a quotation; ``` `` ``` and a curly left quote
#'   open one, `''` and a curly right quote close one. Mixed pairs are accepted, so
#'   `"Histories''` (common in the old database) is not flagged;
#' * a media item of type `link` with a `file:` path. In the database these links had the
#'   images folder put in front of their address by mistake;
#' * from a YAML folder, a file whose name does not match its `slug`.
#'
#' @param x One milestone: its id (`mid`, a number) or its `slug` (a string, e.g.
#'   `"1786Playfair"`).
#' @param dir `NULL` (the default) to use the package data, or the folder of YAML files to
#'   read: the folder holding `milestones/`, `authors.yaml`, `references.yaml` and
#'   `vocabulary.yaml`.
#'
#' @return An object of class `"milestone_record"`: a list with elements `slug`, `id`,
#'   `date` (one number, or two for a range), `date_label`, `tag`, `description`,
#'   `location`, `aspect`, `subject`, `status`, `added`, `modified` (ISO dates, as
#'   strings), `note`, `extra`, `authors`, `keywords` (character vectors), `references` (a
#'   data frame with `key` and `extra`), `media` (a data frame with `type`, `file`, `url`,
#'   `title`, `caption`, `source`), `nomination`, `contributors` (a data frame with `name`,
#'   `affiliation`, `github`, `role`), `flags` (a character vector, empty if there are no
#'   problems) and `source` (`"package data"`, or the path of the YAML file). Missing values
#'   are `NA`, or empty vectors and data frames.
#'
#'   The `print()` method shows it on one screen, with long text cut short; use
#'   `print(x, full = TRUE)` to see all of it.
#'
#' @seealso [print_milestone()] for the reader's view; [read_milestones_yaml()] to check a
#'   whole YAML folder.
#' @export
#'
#' @examples
#' rec <- milestone_record("1786Playfair")
#' rec
#' rec$flags
#'
#' # by id
#' milestone_record(53)
#'
#' # from a folder of YAML files, here exported to a temporary folder
#' dir <- file.path(tempdir(), "milestones-yaml")
#' export_milestones_yaml(dir, overwrite = TRUE)
#' milestone_record("1786Playfair", dir = dir)
milestone_record <- function(x, dir = NULL) {
  if (length(x) != 1 || is.na(x) || !(is.numeric(x) || is.character(x)))
    stop("`x` must be one milestone id (a number) or one slug (a string).", call. = FALSE)
  rec <- if (is.null(dir)) .record_from_data(x) else .record_from_yaml(x, dir)
  rec$flags <- c(rec$flags, .record_flags(rec))
  rec$cited <- NULL
  structure(rec, class = "milestone_record")
}


#' @param full Logical. If `FALSE` (the default), long text is cut short and at most six
#'   media items are listed, so the record fits one screen; if `TRUE`, show everything.
#' @param ... Not used.
#' @rdname milestone_record
#' @export
print.milestone_record <- function(x, full = FALSE, ...) {
  width <- max(40L, getOption("width", 80L))
  out <- character(0)
  add <- function(...) out <<- c(out, ...)
  na  <- function(v) if (!length(v) || all(is.na(v))) "-" else paste(v[!is.na(v)], collapse = "; ")
  field <- function(label, value) add(.wrap_field(label, na(value), width))
  # wrapped text under a heading, cut to `n` lines unless full
  block <- function(label, text, n) {
    if (!length(text) || is.na(text)) return(field(label, NA))
    lines <- unlist(lapply(strsplit(text, "\n", fixed = TRUE)[[1]], function(p)
      if (nzchar(p)) strwrap(p, width - 2) else ""))
    if (!full && length(lines) > n)
      lines <- c(lines[seq_len(n - 1)], paste0(lines[n], " ..."))
    add(paste0(label, ":"), paste0("  ", lines))
  }

  add(.rule(paste0(" ", x$slug, " (id ", na(x$id), ") "), width))
  date <- paste(format(x$date, scientific = FALSE, trim = TRUE), collapse = " to ")
  if (!all(is.na(x$date_label)))
    date <- paste0(date, "  (shown as \"", paste(unique(x$date_label), collapse = " to "), "\")")
  field("date", date)
  field("tag", x$tag)
  field("location", x$location)
  field("aspect", x$aspect)
  field("subject", x$subject)
  field("status", paste0(na(x$status), ", added ", na(x$added), ", modified ", na(x$modified)))
  block("description", x$description, 4)
  if (!is.na(x$note)) block("note", x$note, 3)
  if (!is.na(x$extra)) block("extra", x$extra, 2)

  field("authors", x$authors)
  field("keywords", x$keywords)
  refs <- if (nrow(x$references))
    ifelse(is.na(x$references$extra), x$references$key,
           paste0(x$references$key, " (", x$references$extra, ")"))
  field("references", refs)

  med <- x$media
  add(paste0("media (", nrow(med), "):"))
  shown <- if (full) nrow(med) else min(nrow(med), 6L)
  for (i in seq_len(shown)) {
    where <- if (!is.na(med$file[i])) med$file[i] else med$url[i]
    item  <- paste0(format(med$type[i], width = 5), " ", na(where))
    if (!is.na(med$title[i])) item <- paste0(item, "  \"", med$title[i], "\"")
    add(.cut(paste0("  ", i, ". ", item), width))
    if (full) {
      if (!is.na(med$caption[i])) add(.wrap_field("     caption", med$caption[i], width))
      if (!is.na(med$source[i]))  add(.wrap_field("     source", med$source[i], width))
    }
  }
  if (shown < nrow(med)) add(paste0("  ... and ", nrow(med) - shown, " more"))

  ctb <- x$contributors
  credit <- if (nrow(ctb))
    paste0(ctb$name, ifelse(is.na(ctb$role), "", paste0(" (", ctb$role, ")")))
  field("credit", credit)
  if (!is.na(x$nomination)) field("nomination", x$nomination)

  if (length(x$flags)) {
    add(paste0("flags (", length(x$flags), "):"))
    for (f in x$flags) {
      lines <- strwrap(f, width - 4)
      add(paste0(c("  ! ", rep("    ", length(lines) - 1)), lines))
    }
  } else add("flags: none")
  add(.rule(paste0(" from ", x$source, " "), width))

  cat(out, sep = "\n")
  invisible(x)
}


## ---- building the record -----------------------------------------------------------

.empty_record <- function() {
  list(slug = NA_character_, id = NA_real_, date = NA_real_, date_label = NA_character_,
       tag = NA_character_, description = NA_character_, location = NA_character_,
       aspect = character(0), subject = character(0), status = NA_character_,
       added = NA_character_, modified = NA_character_, note = NA_character_,
       extra = NA_character_, authors = character(0), keywords = character(0),
       references = data.frame(key = character(0), extra = character(0)),
       media = data.frame(type = character(0), file = character(0), url = character(0),
                          title = character(0), caption = character(0), source = character(0)),
       nomination = NA_character_,
       contributors = data.frame(name = character(0), affiliation = character(0),
                                 github = character(0), role = character(0)),
       flags = character(0), source = NA_character_,
       # the reference entries cited, for the markup check (not part of the record)
       cited = list())
}

# One milestone from the package data, in the shape of its YAML file.
.record_from_data <- function(x) {
  ms <- .ms_data("milestone")
  i  <- if (is.numeric(x)) which(ms$mid == x) else which(ms$slug == x)
  if (!length(i)) .not_found(x, ms$slug)
  m   <- ms[i[1], ]
  id  <- m$mid
  rec <- .empty_record()
  rec$source <- "package data"
  flags <- character(0)

  rec$slug <- m$slug
  rec$id   <- id
  num <- c(m$date_from_numeric, m$date_to_numeric)
  txt <- c(m$date_from, m$date_to)
  rec$date <- if (identical(num[1], num[2])) num[1] else num
  if (!anyNA(num) && !identical(txt, as.character(as.integer(num))))
    rec$date_label <- if (identical(txt[1], txt[2])) txt[1] else txt
  for (f in c("tag", "description", "location", "status", "note", "extra"))
    rec[[f]] <- .clean_txt(.chr(m[[f]]))
  for (f in c("added", "modified")) {
    col <- if (f == "added") "add_date" else "modified_date"
    d <- tryCatch(.mdy_to_iso(m[[col]]), error = function(e) NA_character_)
    if (is.na(d) && !is.na(m[[col]]) && m[[col]] != "0000-00-00")
      flags <- c(flags, paste0("`", f, "` date can't be read: ", .q(m[[col]])))
    rec[[f]] <- d
  }

  # linked items: by name or key; a link to an id that is not in its table is flagged
  linked <- function(link, idcol, tab, tabid, key, what) {
    ids <- unique(link[[idcol]][link$mid == id])
    j <- match(ids, tab[[tabid]])
    if (anyNA(j))
      flags <<- c(flags, paste0("link to ", what, " ", idcol, " ",
                                paste(ids[is.na(j)], collapse = ", "), ", not in the ", what,
                                " table"))
    key[j[!is.na(j)]]
  }
  au  <- .ms_data("author")
  kw  <- .ms_data("keyword")
  asp <- .ms_data("aspect")
  sub <- .ms_data("subject")
  rec$aspect   <- linked(.ms_data("milestone2aspect"), "asid", asp, "asid", asp$name, "aspect")
  rec$subject  <- linked(.ms_data("milestone2subject"), "sid", sub, "sid", sub$name, "subject")
  rec$keywords <- linked(.ms_data("milestone2keyword"), "kid", kw, "kid", kw$name, "keyword")
  rec$authors  <- linked(.ms_data("milestone2author"), "aid", au, "aid",
                         .author_name(au$lnames, au$givennames), "author")

  # references: keys as export_milestones_yaml() writes them (a duplicated bibtexkey gets
  # the suffix -<rid>)
  ref <- .ms_data("reference")
  key <- ref$bibtexkey
  dup <- duplicated(key)
  key[dup] <- paste0(key[dup], "-", ref$rid[dup])
  m2r <- .ms_data("milestone2reference")
  m2r <- m2r[m2r$mid == id & !duplicated(m2r[, c("mid", "rid")]), , drop = FALSE]
  j <- match(m2r$rid, ref$rid)
  if (anyNA(j))
    flags <- c(flags, paste0("link to reference rid ", paste(m2r$rid[is.na(j)], collapse = ", "),
                             ", not in the reference table"))
  rec$references <- data.frame(key = key[j[!is.na(j)]],
                               extra = .clean_txt(as.character(m2r$extra[!is.na(j)])))
  rec$cited <- lapply(j[!is.na(j)], function(k) as.list(ref[k, setdiff(names(ref), "rid")]))
  names(rec$cited) <- rec$references$key

  med <- .ms_data("mediaitem")
  med <- med[med$mid == id, , drop = FALSE]
  med <- med[order(med$miid), , drop = FALSE]
  local <- !is.na(med$url) & startsWith(med$url, .media_prefix)
  rec$media <- data.frame(
    type    = as.character(med$type),
    file    = as.character(ifelse(local, substring(med$url, nchar(.media_prefix) + 1), NA)),
    url     = as.character(ifelse(local, NA, med$url)),
    title   = .clean_txt(as.character(med$title)),
    caption = .clean_txt(as.character(med$caption)),
    source  = .clean_txt(as.character(med$source)))

  rec$flags <- flags
  rec
}

# One milestone from a folder of YAML files: its own file, and the shared files.
.record_from_yaml <- function(x, dir) {
  ms_dir <- file.path(dir, "milestones")
  if (!dir.exists(ms_dir))
    stop("No `milestones` folder in ", .q(dir), ".", call. = FALSE)
  file <- .find_milestone_file(x, ms_dir)
  m <- yaml::read_yaml(file, fileEncoding = "UTF-8")
  rd <- function(f) {
    p <- file.path(dir, f)
    if (!file.exists(p)) stop("No ", f, " in ", .q(dir), ".", call. = FALSE)
    yaml::read_yaml(p, fileEncoding = "UTF-8")
  }
  au   <- rd("authors.yaml")
  refs <- rd("references.yaml")
  voc  <- rd("vocabulary.yaml")

  rec <- .empty_record()
  rec$source <- file
  flags <- character(0)
  chr <- function(v) .clean_txt(.chr(v))

  rec$slug <- chr(m$slug)
  rec$id   <- .num(m$id)
  if (!is.na(rec$slug) && !identical(gsub("[^A-Za-z0-9_.-]", "", rec$slug),
                                     sub("\\.ya?ml$", "", basename(file))))
    flags <- c(flags, paste0("file name ", basename(file), " does not match the slug ",
                             .q(rec$slug)))
  date <- suppressWarnings(as.numeric(unlist(m$date)))
  if (length(date) && !anyNA(date)) rec$date <- date[seq_len(min(2, length(date)))]
  if (length(m$date_label)) rec$date_label <- as.character(unlist(m$date_label))
  for (f in c("tag", "description", "location", "status", "note", "extra", "nomination"))
    rec[[f]] <- chr(m[[f]])
  for (f in c("added", "modified")) {
    d <- chr(m[[f]])
    if (!is.na(d) && is.na(tryCatch(as.Date(d, format = "%Y-%m-%d"), error = function(e) NA)))
      flags <- c(flags, paste0("`", f, "` date can't be read: ", .q(d)))
    rec[[f]] <- d
  }

  # names and keys, each checked against the shared files
  known <- function(field, keys, what) {
    v <- as.character(unlist(m[[field]]))
    bad <- v[!v %in% keys]
    if (length(bad))
      flags <<- c(flags, paste0("unknown ", what, " ", .q(bad)))
    v
  }
  au_names <- vapply(au, function(a) .chr(a$name), character(1))
  rec$aspect   <- known("aspect",   as.character(unlist(voc$aspect)),  "aspect")
  rec$subject  <- known("subject",  as.character(unlist(voc$subject)), "subject")
  rec$keywords <- known("keywords", as.character(unlist(voc$keyword)), "keyword")
  rec$authors  <- known("authors",  au_names, "author")

  r <- m$references
  key   <- vapply(r, function(e) if (is.list(e)) .chr(e$key) else .chr(e), character(1))
  extra <- vapply(r, function(e) if (is.list(e)) .chr(e$extra) else NA_character_, character(1))
  rec$references <- data.frame(key = as.character(key), extra = .clean_txt(as.character(extra)))
  ref_keys <- vapply(refs, function(e) .chr(e$key), character(1))
  j <- match(key, ref_keys)
  if (anyNA(j)) flags <- c(flags, paste0("unknown reference ", .q(key[is.na(j)])))
  rec$cited <- lapply(refs[j[!is.na(j)]], function(e) e[setdiff(names(e), c("key", "id"))])
  names(rec$cited) <- key[!is.na(j)]

  md <- m$media
  if (length(md)) {
    col <- function(f) vapply(md, function(e) chr(e[[f]]), character(1))
    rec$media <- data.frame(type = col("type"), file = col("file"), url = col("url"),
                            title = col("title"), caption = col("caption"),
                            source = col("source"))
  }

  cc <- m$contributors
  if (length(cc)) {
    cc <- lapply(cc, function(e) if (is.list(e)) e else list(name = e))
    col <- function(f) vapply(cc, function(e) chr(e[[f]]), character(1))
    rec$contributors <- data.frame(name = col("name"), affiliation = col("affiliation"),
                                   github = col("github"), role = col("role"))
    if (anyNA(rec$contributors$name)) flags <- c(flags, "a contributor without a `name`")
  }

  rec$flags <- flags
  rec
}

# The file of milestone `x` (a slug or an id) in `ms_dir`: by file name first, then by
# the `slug:` or `id:` line in each file, so a misnamed file is still found.
.find_milestone_file <- function(x, ms_dir) {
  files <- list.files(ms_dir, "\\.ya?ml$", full.names = TRUE)
  if (is.character(x)) {
    f <- file.path(ms_dir, paste0(gsub("[^A-Za-z0-9_.-]", "", x), c(".yaml", ".yml")))
    if (any(file.exists(f))) return(f[file.exists(f)][1])
  }
  field <- if (is.character(x)) "slug" else "id"
  value <- vapply(files, function(f) {
    l <- grep(paste0("^", field, ":"), readLines(f, n = 5, encoding = "UTF-8", warn = FALSE),
              value = TRUE)
    if (length(l)) gsub("^['\"]|['\"]$", "", trimws(sub("^[a-z]+:", "", l[1]))) else NA_character_
  }, character(1))
  hit <- if (is.character(x)) which(value == x) else which(suppressWarnings(as.numeric(value)) == x)
  if (!length(hit)) {
    slugs <- sub("\\.ya?ml$", "", basename(files))
    .not_found(x, slugs, where = paste0(" in ", ms_dir))
  }
  files[hit[1]]
}

.not_found <- function(x, slugs, where = "") {
  msg <- paste0("No milestone with ", if (is.character(x)) "slug " else "id ",
                if (is.character(x)) .q(x) else x, where, ".")
  if (is.character(x)) {
    near <- slugs[agrep(x, slugs, max.distance = 2, ignore.case = TRUE)]
    if (length(near)) msg <- paste0(msg, " Did you mean ",
                                    paste(.q(utils::head(near, 3)), collapse = ", "), "?")
  }
  stop(msg, call. = FALSE)
}


## ---- flags -------------------------------------------------------------------------

# HTML entities, and LaTeX commands and accents. Braces alone are fine (BibTeX case
# protection, as in {P}aris), and a backslash before a quote is how YAML and R escape it.
.re_entity <- "&(#[0-9]+|#[xX][0-9A-Fa-f]+|[A-Za-z][A-Za-z0-9]*);"
.re_latex  <- "\\\\[A-Za-z]+\\{|\\\\['`^\"~=.][A-Za-z{]|\\{\\\\[A-Za-z]"

.record_flags <- function(rec) {
  flags <- character(0)
  missing_txt <- function(v) !length(v) || is.na(v) || !nzchar(trimws(v))
  for (f in c("tag", "description", "location"))
    if (missing_txt(rec[[f]])) flags <- c(flags, paste("no", f))
  if (anyNA(rec$date)) flags <- c(flags, "missing or bad `date`")
  for (f in c("added", "modified"))
    if (is.na(rec[[f]])) flags <- c(flags, paste0("no `", f, "` date"))
  if (!is.na(rec$status) && !rec$status %in% c("draft", "published"))
    flags <- c(flags, paste0("status ", .q(rec$status), " is not draft or published"))
  else if (is.na(rec$status)) flags <- c(flags, "no status")

  med <- rec$media
  where <- ifelse(is.na(med$file), med$url, med$file)
  img <- med$type %in% "image" |
    grepl("\\.(gif|png|jpe?g|svg|webp|tiff?)$", where, ignore.case = TRUE)
  if (!any(img)) flags <- c(flags, "no image")
  # a link stored under the images folder: in the database its URL had the images folder put
  # in front of another path (e.g. .../uploads/images/uploads/files/re-minard.html)
  for (i in which(med$type %in% "link" & !is.na(med$file)))
    flags <- c(flags, paste0("media ", i, " is a link with a `file:` path: ", med$file[i]))

  # text with markup left in it, named by where it is
  check <- list(tag = rec$tag, description = rec$description, location = rec$location,
                note = rec$note, extra = rec$extra)
  for (i in seq_len(nrow(med)))
    for (f in c("title", "caption", "source"))
      check[[paste0("media ", i, " ", f)]] <- med[[f]][i]
  for (i in seq_len(nrow(rec$references)))
    check[[paste0("reference ", rec$references$key[i], " (extra)")]] <- rec$references$extra[i]
  for (k in names(rec$cited))
    for (f in names(rec$cited[[k]]))
      check[[paste0("reference ", k, " (", f, ")")]] <- .chr(rec$cited[[k]][[f]])
  for (w in names(check)) {
    v <- check[[w]]
    if (!length(v) || is.na(v)) next
    v <- as.character(v)
    if (grepl(.re_entity, v))
      flags <- c(flags, paste0("HTML entity in ", w, ": ", regmatches(v, regexpr(.re_entity, v))))
    if (grepl(.re_latex, v))
      flags <- c(flags, paste0("LaTeX markup in ", w, ": ",
                               .markup_context(v, regexpr(.re_latex, v))))
    # quotes, in the milestone's own text (BibTeX entries have their own quoting rules)
    if (!startsWith(w, "reference ") && !is.na(pos <- .unbalanced_quote(v)))
      flags <- c(flags, paste0("unbalanced quote in ", w, ": ", .quote_context(v, pos)))
  }
  flags
}

# Position of the first quote mark without a partner, or NA. A straight double quote opens
# or closes a quotation; `` and a curly left quote open one, '' and a curly right quote
# close one. Mixed pairs count: the old database often has "...'' (a fault of style, not a
# lost quote).
.unbalanced_quote <- function(v) {
  m <- gregexpr("``|''|\"|\u201c|\u201d", v)[[1]]
  if (m[1] == -1) return(NA_integer_)
  tok <- regmatches(v, list(m))[[1]]
  open <- NA_integer_
  for (k in seq_along(tok)) {
    if (tok[k] %in% c("''", "\u201d")) {
      if (is.na(open)) return(m[k])
      open <- NA_integer_
    } else if (tok[k] %in% c("``", "\u201c") || is.na(open)) {
      if (!is.na(open)) return(open)
      open <- m[k]
    } else open <- NA_integer_
  }
  open
}

# a little of the text around position `pos`
.quote_context <- function(v, pos) {
  from <- max(1, pos - 15)
  to   <- min(nchar(v), pos + 25)
  paste0(if (from > 1) "...", substr(v, from, to), if (to < nchar(v)) "...")
}

# the matched markup, with a little of what follows it
.markup_context <- function(v, m) {
  s <- substr(v, m, m + attr(m, "match.length") + 11)
  if (m + attr(m, "match.length") + 11 < nchar(v)) paste0(s, "...") else s
}


## ---- printing helpers --------------------------------------------------------------

.rule <- function(title, width) {
  title <- .cut(title, width - 6)
  paste0("--", title, strrep("-", max(2, width - 2 - nchar(title))))
}

.cut <- function(s, width)
  ifelse(nchar(s) > width, paste0(substr(s, 1, width - 3), "..."), s)

# "label       value", wrapped under the value; one entry per value
.wrap_field <- function(label, value, width) {
  pad <- 13
  unlist(lapply(value, function(v) {
    lines <- strwrap(v, width = width - pad)
    if (!length(lines)) lines <- ""
    c(paste0(formatC(label, width = -(pad - 1)), " ", lines[1]),
      if (length(lines) > 1) paste0(strrep(" ", pad), lines[-1]))
  }))
}

# single quotes on every platform (shQuote() uses double quotes on Windows)
.q <- function(x) paste0("'", x, "'")
