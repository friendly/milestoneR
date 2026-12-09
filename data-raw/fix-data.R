# fix-data.R -- corrections to the package data (data/*.RData), applied after the tables
# are built from the database .csv files by the read_*.R scripts in this folder.
#
# Each fix is a numbered section: what was wrong, how it was found (most by the tests in
# tests/testthat/test-data.R; see dev/tests.md), and the change. The script is idempotent:
# running it again changes nothing. Only tables that change are saved.
#
# After running it:
#   1. re-export the YAML files: source("data-raw/export-yaml.R")
#   2. update the `known` lists and row counts in tests/testthat/test-data.R
#   3. devtools::test()
#
# Run from the package root.

load_table <- function(name) {
  e <- new.env()
  load(file.path("data", paste0(name, ".RData")), envir = e)
  get(name, envir = e)
}
save_table <- function(x, name) {
  assign(name, x)
  save(list = name, file = file.path("data", paste0(name, ".RData")))
}

tables <- c("milestone", "author", "reference", "mediaitem", "keyword", "subject", "aspect",
            "milestone2author", "milestone2reference", "milestone2keyword",
            "milestone2subject", "milestone2aspect")
d <- setNames(lapply(tables, load_table), tables)
orig <- d

log_fix <- function(fix, table, n) {
  message(sprintf("%-28s %-20s %3d row(s)/cell(s) changed", fix, table, n))
}


# 1. Duplicate rows in the link tables -------------------------------------------------
# The same (mid, id) pair appears twice: milestone2aspect mids 58, 201;
# milestone2reference mids 149 (rid 382), 152 (rid 402); milestone2keyword mids 107, 203,
# 229, 273. Keep the first of each.

for (tab in grep("^milestone2", tables, value = TRUE)) {
  dup <- duplicated(d[[tab]][, 1:2])
  if (any(dup)) {
    d[[tab]] <- d[[tab]][!dup, ]
    log_fix("1. duplicate link rows", tab, sum(dup))
  }
}


# 2. Link rows for a milestone that isn't in the data ----------------------------------
# milestone2subject and milestone2aspect each have a row for mid 297, with sid / asid 0.
# mid 297 is an empty draft in the database (no title; status "draft"), which
# read-mstone.R leaves out, so these rows point nowhere.

for (tab in grep("^milestone2", tables, value = TRUE)) {
  orphan <- !d[[tab]]$mid %in% d$milestone$mid
  if (any(orphan)) {
    d[[tab]] <- d[[tab]][!orphan, ]
    log_fix("2. link rows, no milestone", tab, sum(orphan))
  }
}


# 3. HTML entities left in the text --------------------------------------------------
# 17 cells: author lname (4; e.g. "Lumi&egrave;re"), suffix and note (1 each); mediaitem
# captions (9); milestone note (1); reference pages (1). (author$lnames already has the
# decoded family names.) Only these entities occur, so an explicit table is enough.

entities <- c("&egrave;" = "è", "&eacute;" = "é", "&ocirc;" = "ô",
              "&uuml;" = "ü", "&ndash;" = "–", "&hellip;" = "…",
              "&#039;" = "'", "&quot;" = '"', "&amp;" = "&")
decode_entities <- function(x) {
  for (e in names(entities)) x <- gsub(e, entities[[e]], x, fixed = TRUE)
  x
}

for (tab in c("milestone", "author", "reference", "mediaitem")) {
  for (v in names(d[[tab]])) {
    x <- d[[tab]][[v]]
    if (!is.character(x)) next
    new <- decode_entities(x)
    changed <- !is.na(x) & x != new
    if (any(changed)) {
      d[[tab]][[v]] <- new
      log_fix("3. HTML entities", paste0(tab, "$", v), sum(changed))
    }
  }
}
left <- unlist(lapply(d[c("milestone", "author", "reference", "mediaitem")], function(t)
  unlist(lapply(t, function(x) if (is.character(x)) grep("&[a-zA-Z#0-9]+;", x, value = TRUE)))))
if (length(left)) warning("HTML entities still left: ", paste(unique(left), collapse = " | "))


# Save the tables that changed ---------------------------------------------------------

for (tab in tables) {
  if (!identical(d[[tab]], orig[[tab]])) {
    rownames(d[[tab]]) <- NULL
    save_table(d[[tab]], tab)
    message("saved data/", tab, ".RData (", nrow(orig[[tab]]), " -> ", nrow(d[[tab]]), " rows)")
  }
}
