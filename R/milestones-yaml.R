#' Export the Milestones database to YAML files
#'
#' Writes the Milestones Project data to a folder of plain-text YAML files: one file per
#' milestone, plus shared files for authors, references and the controlled vocabularies
#' (aspects, subjects, keywords). The files are meant to be the editable, version-controlled
#' source of the data. [read_milestones_yaml()] reads them back into the package's tables.
#'
#' The layout is:
#'
#' ```
#' <dir>/
#'   milestones/<slug>.yaml   one per milestone, e.g. 1786Playfair.yaml (characters other
#'                            than letters, digits, `_`, `.`, `-` are dropped from the name)
#'   authors.yaml             all authors, keyed by "Family, Given"
#'   references.yaml          all references, keyed by BibTeX key
#'   vocabulary.yaml          aspect, subject and keyword names, with their ids
#' ```
#'
#' Within a milestone file, authors, references, keywords, aspects and subjects are given by
#' name or key, not by integer id. Database ids (`mid`, `aid`, `rid`) are kept as `id:`
#' fields so the tables can be rebuilt exactly. New items can leave them out.
#'
#' Some cleaning is applied on export:
#'
#' * Text fields have `\r\n` converted to `\n` and trailing white space removed. Values that
#'   are then empty become missing and are omitted.
#' * Author family names come from the cleaned `lnames` column (no HTML entities).
#' * Duplicate rows in the link tables are dropped, as are links to authors not in the
#'   author table (in the database, `aid` 1 is "Unknown"). A milestone without `authors:`
#'   has unknown author(s).
#' * A duplicated `bibtexkey` gets the suffix `-<rid>` to make the key unique, and the
#'   original value is kept in a `bibtexkey` field.
#' * `add_date` and `modified_date` (`m/d/yy` in the database) are written as ISO dates.
#'   The MySQL "zero date" `0000-00-00` is treated as missing.
#' * Image URLs under `http://datavis.ca/milestones/uploads/images/` are written as a `file:`
#'   path relative to that folder.
#'
#' @param dir Folder to write into. It is created if needed.
#' @param overwrite Logical. If `FALSE` (the default), stop if `dir` already contains
#'   milestone files. If `TRUE`, replace them, and remove any milestone files in
#'   `<dir>/milestones/` that are not part of this export (e.g. the file of a milestone
#'   whose slug has changed), so that the folder holds exactly the current milestones.
#' @param quiet Logical. If `TRUE`, don't report what was written.
#'
#' @return The paths of the files written, invisibly.
#' @seealso [read_milestones_yaml()]
#' @export
#'
#' @examples
#' \dontrun{
#' dir <- file.path(tempdir(), "milestones-yaml")
#' export_milestones_yaml(dir)
#' list.files(dir, recursive = TRUE)[1:5]
#' cat(readLines(file.path(dir, "milestones", "1786Playfair.yaml")), sep = "\n")
#' }
export_milestones_yaml <- function(dir, overwrite = FALSE, quiet = FALSE) {
  ms   <- .ms_data("milestone")
  au   <- .ms_data("author")
  ref  <- .ms_data("reference")
  med  <- .ms_data("mediaitem")
  kw   <- .ms_data("keyword")
  asp  <- .ms_data("aspect")
  subj <- .ms_data("subject")

  ms_dir <- file.path(dir, "milestones")
  if (!overwrite && length(list.files(ms_dir, "\\.ya?ml$")))
    stop("`", ms_dir, "` already contains milestone files. Use `overwrite = TRUE` to replace them.",
         call. = FALSE)
  dir.create(ms_dir, recursive = TRUE, showWarnings = FALSE)

  # link tables, de-duplicated, in their original row order
  dedup <- function(x, cols) x[!duplicated(x[, cols]), , drop = FALSE]
  m2a  <- dedup(.ms_data("milestone2author"),    c("mid", "aid"))
  m2k  <- dedup(.ms_data("milestone2keyword"),   c("mid", "kid"))
  m2r  <- dedup(.ms_data("milestone2reference"), c("mid", "rid"))
  m2as <- dedup(.ms_data("milestone2aspect"),    c("mid", "asid"))
  m2s  <- dedup(.ms_data("milestone2subject"),   c("mid", "sid"))

  # links to authors that are not in the author table (aid 1 = "Unknown" in the database,
  # or deleted authors) are dropped: a milestone with no `authors:` has unknown author(s)
  # (and likewise for the other link tables, e.g. asid/sid 0 = none)
  drop_orphans <- function(x, id, ids, what) {
    orphan <- !x[[id]] %in% ids
    if (any(orphan))
      warning(sum(orphan), " milestone-", what, " link(s) to ", id, "(s) not in the ", what,
              " table dropped: ", id, " ", paste(sort(unique(x[[id]][orphan])), collapse = ", "),
              call. = FALSE)
    x[!orphan, , drop = FALSE]
  }
  m2a  <- drop_orphans(m2a,  "aid",  au$aid,   "author")
  m2k  <- drop_orphans(m2k,  "kid",  kw$kid,   "keyword")
  m2r  <- drop_orphans(m2r,  "rid",  ref$rid,  "reference")
  m2as <- drop_orphans(m2as, "asid", asp$asid, "aspect")
  m2s  <- drop_orphans(m2s,  "sid",  subj$sid, "subject")

  # keys used in place of ids
  au_name <- .author_name(au$lnames, au$givennames)
  if (anyDuplicated(au_name))
    stop("Author names are not unique: ", paste(unique(au_name[duplicated(au_name)]), collapse = ", "),
         call. = FALSE)
  ref_key <- ref$bibtexkey
  dup <- duplicated(ref_key)
  if (any(dup)) {
    warning("Duplicated bibtexkey made unique: ",
            paste0(ref_key[dup], " -> ", ref_key[dup], "-", ref$rid[dup], collapse = ", "),
            call. = FALSE)
    ref_key[dup] <- paste0(ref_key[dup], "-", ref$rid[dup])
  }
  # file names: the slug without characters that are awkward in file names (e.g. spaces)
  fname <- gsub("[^A-Za-z0-9_.-]", "", ms$slug)
  bad <- duplicated(ms$slug) | duplicated(fname) | !nzchar(fname)
  if (any(bad))
    stop("Slugs must be unique, also as file names: ", paste(ms$slug[bad], collapse = ", "),
         call. = FALSE)

  # --- one file per milestone ---
  files <- character(nrow(ms))
  for (i in seq_len(nrow(ms))) {
    m  <- ms[i, ]
    id <- m$mid

    num  <- as.integer(c(m$date_from_numeric, m$date_to_numeric))
    txt  <- c(m$date_from, m$date_to)
    date  <- if (num[1] == num[2]) num[1] else num
    label <- if (identical(txt, as.character(num))) NULL
             else if (identical(txt[1], txt[2])) txt[1] else txt

    refs <- m2r[m2r$mid == id, ]
    refs <- lapply(seq_len(nrow(refs)), function(j) {
      key   <- ref_key[match(refs$rid[j], ref$rid)]
      extra <- .clean_txt(refs$extra[j])
      if (is.na(extra)) key else list(key = key, extra = extra)
    })

    md <- med[med$mid == id, ]
    md <- md[order(md$miid), ]
    media <- lapply(seq_len(nrow(md)), function(j) {
      url   <- md$url[j]
      local <- startsWith(url, .media_prefix)
      .compact(list(type    = md$type[j],
                    file    = if (local) substring(url, nchar(.media_prefix) + 1),
                    url     = if (!local) url,
                    title   = .nn(md$title[j]),
                    caption = .nn(md$caption[j]),
                    source  = .nn(md$source[j])))
    })

    rec <- .compact(list(
      slug        = m$slug,
      id          = as.integer(id),
      date        = date,
      date_label  = label,
      tag         = .nn(m$tag),
      description = .nn(m$description),
      location    = .nn(m$location),
      aspect      = .nn_vec(asp$name[match(m2as$asid[m2as$mid == id], asp$asid)]),
      subject     = .nn_vec(subj$name[match(m2s$sid[m2s$mid == id], subj$sid)]),
      keywords    = .nn_list(kw$name[match(m2k$kid[m2k$mid == id], kw$kid)]),
      authors     = .nn_list(au_name[match(m2a$aid[m2a$mid == id], au$aid)]),
      references  = if (length(refs)) refs,
      media       = if (length(media)) media,
      status      = .nn(m$status),
      added       = .verbatim(.mdy_to_iso(m$add_date)),
      modified    = .verbatim(.mdy_to_iso(m$modified_date)),
      note        = .nn(m$note),
      extra       = .nn(m$extra)
    ))
    files[i] <- file.path(ms_dir, paste0(fname[i], ".yaml"))
    .write_yaml(rec, files[i])
  }

  # Remove milestone files left from an earlier export that no longer belong to a
  # milestone (e.g. the slug changed, or the milestone was dropped); otherwise they would
  # be read back as extra milestones.
  stale <- setdiff(list.files(ms_dir, "\\.ya?ml$"), basename(files))
  if (length(stale)) {
    unlink(file.path(ms_dir, stale))
    if (!quiet)
      message("Removed ", length(stale), " milestone file(s) no longer in the data: ",
              paste(stale, collapse = ", "))
  }

  # --- authors ---
  life <- function(date, place, lat, long)
    .compact(list(date = .verbatim(as.character(date)), place = .nn(place),
                  lat = .verbatim(lat), long = .verbatim(long)))
  authors <- lapply(seq_len(nrow(au)), function(i) {
    a <- au[i, ]
    born <- life(a$birthdate, a$birthplace, a$birthlat, a$birthlong)
    died <- life(a$deathdate, a$deathplace, a$deathlat, a$deathlong)
    .compact(list(name = au_name[i], id = as.integer(a$aid), prefix = .nn(a$prefix),
                  suffix = .nn(a$suffix), lived = .nn(a$lived),
                  born = if (length(born)) born, died = if (length(died)) died,
                  note = .nn(a$note)))
  })
  f_au <- file.path(dir, "authors.yaml")
  .write_yaml(authors, f_au)

  # --- references ---
  fields <- setdiff(names(ref), c("rid", "bibtexkey"))
  references <- lapply(seq_len(nrow(ref)), function(i) {
    r <- ref[i, ]
    rec <- list(key = ref_key[i],
                bibtexkey = if (!identical(ref_key[i], r$bibtexkey)) r$bibtexkey,
                id = as.integer(r$rid))
    for (f in fields) rec[[f]] <- .nn(as.character(r[[f]]))
    .compact(rec)
  })
  f_ref <- file.path(dir, "references.yaml")
  .write_yaml(references, f_ref)

  # --- vocabulary ---
  voc <- function(id, name) stats::setNames(as.list(name), as.integer(id))
  f_voc <- file.path(dir, "vocabulary.yaml")
  .write_yaml(list(aspect  = voc(asp$asid, asp$name),
                   subject = voc(subj$sid, subj$name),
                   keyword = voc(kw$kid, kw$name)), f_voc)

  if (!quiet)
    message("Wrote ", length(files), " milestone files to ", ms_dir, "\n",
            "  and authors.yaml (", length(authors), "), references.yaml (", length(references),
            "), vocabulary.yaml to ", dir)
  invisible(c(files, f_au, f_ref, f_voc))
}


#' Read Milestones YAML files into the package's data tables
#'
#' Reads a folder written by [export_milestones_yaml()] (and possibly edited since) and
#' rebuilds the Milestones tables: `milestone`, `author`, `reference`, `mediaitem`,
#' `keyword`, `aspect`, `subject` and the `milestone2*` link tables. They have the same
#' columns as the datasets in this package.
#'
#' Authors, references, keywords, aspects and subjects named in a milestone file must exist
#' in `authors.yaml`, `references.yaml` and `vocabulary.yaml`. Every problem found is
#' reported in one error message. Milestones, authors or references without an `id:` get
#' the next free id. Media item ids (`miid`) are assigned in order, so they are not stable
#' across edits.
#'
#' @param dir Folder containing `milestones/`, `authors.yaml`, `references.yaml` and
#'   `vocabulary.yaml`.
#'
#' A milestone file may also give credit to the people who nominated or edited it, in
#' `contributors:` (each with `name`, and optionally `affiliation`, `github` and `role`) and
#' `nomination:` (the URL of the nomination issue). These are returned in an extra table,
#' `contributor`, with one row per milestone and contributor. It has no counterpart among
#' the package's datasets.
#'
#' @return A named list of data frames: the 12 tables above, plus `contributor` (columns
#'   `mid`, `slug`, `name`, `affiliation`, `github`, `role`, `nomination`).
#' @seealso [export_milestones_yaml()]
#' @export
#'
#' @examples
#' \dontrun{
#' dir <- file.path(tempdir(), "milestones-yaml")
#' export_milestones_yaml(dir, overwrite = TRUE)
#' tabs <- read_milestones_yaml(dir)
#' names(tabs)
#' head(tabs$milestone)
#' }
read_milestones_yaml <- function(dir) {
  rd <- function(f) yaml::read_yaml(file.path(dir, f), fileEncoding = "UTF-8")
  files <- sort(list.files(file.path(dir, "milestones"), "\\.ya?ml$", full.names = TRUE))
  if (!length(files)) stop("No milestone files found in ", file.path(dir, "milestones"), call. = FALSE)
  recs <- lapply(files, yaml::read_yaml, fileEncoding = "UTF-8")
  au   <- rd("authors.yaml")
  refs <- rd("references.yaml")
  voc  <- rd("vocabulary.yaml")
  problems <- character(0)

  # --- vocabularies ---
  vtab <- function(v, id, col) {
    x <- data.frame(as.numeric(names(v)), as.character(unlist(v)))
    names(x) <- c(id, col)
    x
  }
  aspect  <- vtab(voc$aspect,  "asid", "name")
  subject <- vtab(voc$subject, "sid",  "name")
  keyword <- vtab(voc$keyword, "kid",  "name")

  # --- authors ---
  aid  <- .fill_ids(vapply(au, function(a) .num(a$id), numeric(1)))
  name <- vapply(au, function(a) .chr(a$name), character(1))
  fam  <- sub(",.*", "", name)
  giv  <- ifelse(grepl(",", name), trimws(sub("^[^,]*,", "", name)), NA_character_)
  life <- function(f, part)
    vapply(au, function(a) .chr(a[[f]][[part]]), character(1))
  author <- data.frame(
    aid = aid,
    prefix = vapply(au, function(a) .chr(a$prefix), character(1)),
    givennames = giv, lname = fam,
    suffix = vapply(au, function(a) .chr(a$suffix), character(1)),
    lived = vapply(au, function(a) .chr(a$lived), character(1)),
    birthdate = as.Date(life("born", "date")), birthplace = life("born", "place"),
    birthlat = as.numeric(life("born", "lat")), birthlong = as.numeric(life("born", "long")),
    deathdate = as.Date(life("died", "date")), deathplace = life("died", "place"),
    deathlat = as.numeric(life("died", "lat")), deathlong = as.numeric(life("died", "long")),
    note = vapply(au, function(a) .chr(a$note), character(1)),
    lnames = fam)
  if (anyDuplicated(name)) problems <- c(problems, paste("duplicated author:", name[duplicated(name)]))

  # --- references ---
  rkey <- vapply(refs, function(r) .chr(r$key), character(1))
  rid  <- .fill_ids(vapply(refs, function(r) .num(r$id), numeric(1)))
  rcol <- function(f) vapply(refs, function(r) .chr(r[[f]]), character(1))
  reference <- data.frame(rid = rid, type = factor(rcol("type")))
  for (f in c("author", "title", "journal", "month", "year", "volume", "number", "pages",
              "publisher", "address", "editor", "booktitle"))
    reference[[f]] <- rcol(f)
  reference$bibtexkey <- ifelse(is.na(rcol("bibtexkey")), rkey, rcol("bibtexkey"))
  reference$abstract  <- rcol("abstract")
  reference$note      <- rcol("note")
  if (anyDuplicated(rkey)) problems <- c(problems, paste("duplicated reference key:", rkey[duplicated(rkey)]))

  # --- milestones ---
  slug <- vapply(recs, function(m) .chr(m$slug), character(1))
  mid  <- .fill_ids(vapply(recs, function(m) .num(m$id), numeric(1)))
  if (anyDuplicated(slug)) problems <- c(problems, paste("duplicated slug:", slug[duplicated(slug)]))
  if (anyDuplicated(mid))  problems <- c(problems, paste("duplicated milestone id:", mid[duplicated(mid)]))

  rows <- lapply(seq_along(recs), function(i) {
    m <- recs[[i]]
    num <- as.numeric(unlist(m$date))
    if (!length(num) || anyNA(num)) {
      problems <<- c(problems, paste0(slug[i], ": missing or bad `date`"))
      num <- NA_real_
    }
    num <- rep_len(num, 2)
    lab <- if (is.null(m$date_label)) as.character(num) else rep_len(as.character(unlist(m$date_label)), 2)
    data.frame(mid = mid[i], slug = slug[i],
               date_from_numeric = num[1], date_from = lab[1],
               date_to_numeric = num[2], date_to = lab[2],
               tag = .chr(m$tag), description = .chr(m$description), location = .chr(m$location),
               add_date = as.Date(.chr(m$added)), modified_date = as.Date(.chr(m$modified)),
               status = .chr(m$status), note = .chr(m$note), extra = .chr(m$extra))
  })
  milestone <- do.call(rbind, rows)

  # link tables: look names up, collecting problems
  lookup <- function(field, keys, ids, what) {
    out <- lapply(seq_along(recs), function(i) {
      v <- as.character(unlist(recs[[i]][[field]]))
      if (!length(v)) return(NULL)
      j <- match(v, keys)
      if (anyNA(j)) problems <<- c(problems, paste0(slug[i], ": unknown ", what, " ", shQuote(v[is.na(j)])))
      data.frame(mid = mid[i], id = ids[j], name = v)[!is.na(j), , drop = FALSE]
    })
    do.call(rbind, out)
  }
  l_au <- lookup("authors",  name,          aid,          "author")
  l_kw <- lookup("keywords", keyword$name,  keyword$kid,  "keyword")
  l_as <- lookup("aspect",   aspect$name,   aspect$asid,  "aspect")
  l_su <- lookup("subject",  subject$name,  subject$sid,  "subject")

  milestone2author  <- data.frame(mid = l_au$mid, aid = l_au$id)
  milestone2keyword <- data.frame(mid = l_kw$mid, kid = l_kw$id, keyword = l_kw$name)
  milestone2aspect  <- data.frame(mid = l_as$mid, asid = l_as$id, aspect = l_as$name)
  milestone2subject <- data.frame(mid = l_su$mid, sid = l_su$id, subject = l_su$name)

  m2r <- lapply(seq_along(recs), function(i) {
    r <- recs[[i]]$references
    if (!length(r)) return(NULL)
    key   <- vapply(r, function(x) if (is.list(x)) .chr(x$key) else .chr(x), character(1))
    extra <- vapply(r, function(x) if (is.list(x)) .chr(x$extra) else NA_character_, character(1))
    j <- match(key, rkey)
    if (anyNA(j)) problems <<- c(problems, paste0(slug[i], ": unknown reference ", shQuote(key[is.na(j)])))
    data.frame(mid = mid[i], rid = rid[j], extra = extra)[!is.na(j), , drop = FALSE]
  })
  milestone2reference <- do.call(rbind, m2r)

  med <- lapply(seq_along(recs), function(i) {
    md <- recs[[i]]$media
    if (!length(md)) return(NULL)
    do.call(rbind, lapply(md, function(x) {
      url <- if (!is.null(x$file)) paste0(.media_prefix, x$file) else .chr(x$url)
      data.frame(type = .chr(x$type), url = url, title = .chr(x$title),
                 caption = .chr(x$caption), source = .chr(x$source), mid = mid[i])
    }))
  })
  mediaitem <- do.call(rbind, med)
  # `type` is as entered; `type2` is "image" for any image URL (cf. data-raw/read_media.R)
  mediaitem$type2 <- ifelse(grepl("gif|GIF|png|jpg|JPG|jpeg", mediaitem$url), "image", "link")
  mediaitem <- cbind(miid = as.numeric(seq_len(nrow(mediaitem))), mediaitem)

  # --- contributors: credit for nominations and edits (not in the package datasets) ---
  ctb <- lapply(seq_along(recs), function(i) {
    cc <- recs[[i]]$contributors
    if (!length(cc)) return(NULL)
    do.call(rbind, lapply(cc, function(x) {
      if (!is.list(x)) x <- list(name = x)
      if (is.na(.chr(x$name)))
        problems <<- c(problems, paste0(slug[i], ": a contributor without a `name`"))
      data.frame(mid = mid[i], slug = slug[i], name = .chr(x$name),
                 affiliation = .chr(x$affiliation), github = .chr(x$github),
                 role = .chr(x$role), nomination = .chr(recs[[i]]$nomination))
    }))
  })
  contributor <- do.call(rbind, ctb)
  if (is.null(contributor))
    contributor <- data.frame(mid = numeric(0), slug = character(0), name = character(0),
                              affiliation = character(0), github = character(0),
                              role = character(0), nomination = character(0))

  if (length(problems))
    stop(length(problems), " problem(s) in ", dir, ":\n  ", paste(problems, collapse = "\n  "),
         call. = FALSE)

  ord <- function(x, id) { x <- x[order(x[[id]]), , drop = FALSE]; rownames(x) <- NULL; x }
  # link tables and media: by mid, keeping the order given within each milestone
  bymid <- function(x) { x <- x[order(x$mid, seq_len(nrow(x))), , drop = FALSE]; rownames(x) <- NULL; x }
  mediaitem <- bymid(mediaitem)
  mediaitem$miid <- as.numeric(seq_len(nrow(mediaitem)))
  list(milestone = ord(milestone, "mid"), author = ord(author, "aid"),
       reference = ord(reference, "rid"), mediaitem = mediaitem,
       keyword = ord(keyword, "kid"), aspect = ord(aspect, "asid"), subject = ord(subject, "sid"),
       milestone2author = bymid(milestone2author), milestone2keyword = bymid(milestone2keyword),
       milestone2reference = bymid(milestone2reference), milestone2aspect = bymid(milestone2aspect),
       milestone2subject = bymid(milestone2subject), contributor = bymid(contributor))
}

# TODO: read additions/edits from a tagged-text file (statquotes style, `ms:` blocks),
#   e.g. read_milestones_txt(file), returning the same records that the YAML files hold, so
#   new items can be typed quickly and then merged into the YAML folder. Sketch of the format
#   and a prototype parser: datavis.ca-download/milestones-text-format/ (txt/, read-milestones.R).


## ---- internal helpers ----------------------------------------------------------------

.media_prefix <- "http://datavis.ca/milestones/uploads/images/"

.ms_data <- function(name) {
  env <- new.env()
  utils::data(list = name, package = "milestoneR", envir = env)
  as.data.frame(env[[name]])
}

# "Family, Given", or just "Family" (organizations)
.author_name <- function(family, given)
  ifelse(is.na(given) | !nzchar(trimws(given)), family, paste0(family, ", ", given))

# normalize text: CRLF -> LF, drop trailing white space; empty -> NA
.clean_txt <- function(x) {
  if (!is.character(x)) return(x)
  x <- sub("\\s+$", "", gsub("\r\n?", "\n", x))
  x[!is.na(x) & !nzchar(x)] <- NA_character_
  x
}

# scalar value for YAML, or NULL when missing
.nn <- function(x) {
  if (length(x) == 0 || is.na(x)) return(NULL)
  x <- .clean_txt(x)
  if (is.na(x)) NULL else x
}
.nn_vec <- function(x) if (length(x)) x
# always a YAML sequence, even for one item, so files are consistent to edit
.nn_list <- function(x) if (length(x)) as.list(x)

# written unquoted, as is: ISO dates and lat/long with exactly their stored digits
# (as.character() gives 15 significant digits, so 51.5200231 is not 51.520023100000003)
.verbatim <- function(x) {
  if (length(x) == 0 || is.na(x)) return(NULL)
  structure(as.character(x), class = "verbatim")
}

.compact <- function(x) x[!vapply(x, is.null, logical(1))]

.mdy_to_iso <- function(x) {
  if (is.na(x) || x == "0000-00-00") return(NA_character_)   # MySQL "zero date" = unknown
  d <- as.Date(x, format = "%m/%d/%y")
  if (is.na(d)) stop("Can't read date ", shQuote(x), call. = FALSE)
  as.character(d)
}

.write_yaml <- function(x, file)
  yaml::write_yaml(x, file, fileEncoding = "UTF-8", indent.mapping.sequence = TRUE)

.chr <- function(x) if (is.null(x) || !length(x)) NA_character_ else as.character(x[[1]])
.num <- function(x) if (is.null(x) || !length(x)) NA_real_ else as.numeric(x[[1]])

# give missing ids the next free values
.fill_ids <- function(id) {
  miss <- is.na(id)
  if (any(miss)) id[miss] <- max(c(0, id), na.rm = TRUE) + seq_len(sum(miss))
  id
}
