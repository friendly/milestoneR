# check-yaml-roundtrip.R -- export the package data to YAML, read it back, and compare
# every table with the original. Differences should be only the cleaning documented in
# ?export_milestones_yaml (CRLF, trailing white space, de-duplicated link rows, ISO dates,
# cleaned lname, miid renumbering).

pkgload::load_all(".", quiet = TRUE)

dir <- file.path(tempdir(), "milestones-yaml")
unlink(dir, recursive = TRUE)
export_milestones_yaml(dir)
tabs <- read_milestones_yaml(dir)

orig <- function(name) as.data.frame(.ms_data(name))
clean_df <- function(x) { x[] <- lapply(x, .clean_txt); rownames(x) <- NULL; x }

check <- function(name, new, old, ignore = character(0)) {
  new <- clean_df(new[setdiff(names(new), ignore)])
  old <- clean_df(old[setdiff(names(old), ignore)])
  same <- isTRUE(all.equal(new, old, check.attributes = FALSE))
  cat(sprintf("%-20s %5d rows  %s\n", name, nrow(new), if (same) "identical" else "DIFFERENT"))
  if (!same) print(all.equal(new, old, check.attributes = FALSE))
  invisible(same)
}
by <- function(x, ...) { x <- x[do.call(order, list(...)), , drop = FALSE]; rownames(x) <- NULL; x }
dedup <- function(x, cols) x[!duplicated(x[, cols]), , drop = FALSE]

# milestone: dates were m/d/yy, now Date
m <- by(orig("milestone"), orig("milestone")$mid)
m$add_date      <- as.Date(m$add_date, "%m/%d/%y")
m$modified_date <- as.Date(m$modified_date, "%m/%d/%y")
check("milestone", tabs$milestone, m)

# author: lname had HTML entities; lnames is the cleaned version
a <- by(orig("author"), orig("author")$aid)
a$lname <- a$lnames
check("author", tabs$author, a)

r <- by(orig("reference"), orig("reference")$rid)
check("reference", tabs$reference, r)

for (v in c("keyword", "aspect", "subject")) {
  o <- orig(v); check(v, tabs[[v]], by(o, o[[1]]))
}

# link tables: duplicates dropped; within a milestone the original row order is kept
o <- orig("milestone2author")
o <- o[o$aid %in% orig("author")$aid, ]          # links to aid 1 ("Unknown") / 45 dropped
check("milestone2author", tabs$milestone2author, by(dedup(o, c("mid", "aid")), dedup(o, c("mid", "aid"))$mid))
for (v in c("keyword", "reference", "aspect", "subject")) {
  nm <- paste0("milestone2", v)
  o  <- orig(nm); o <- dedup(o, names(o)[1:2])
  o  <- o[o[[2]] %in% orig(v)[[1]], ]             # orphan links (e.g. asid/sid 0) dropped
  # original order within mid: the order in which the exporter saw them
  check(nm, tabs[[nm]], by(o, o$mid, seq_len(nrow(o))))
}

# media: miid is renumbered, so compare in (mid, miid) order without it
o <- orig("mediaitem"); o <- by(o, o$mid, o$miid); o$source <- as.character(o$source)
n <- by(tabs$mediaitem, tabs$mediaitem$mid, tabs$mediaitem$miid)
check("mediaitem", n, o, ignore = "miid")

cat("\nSize of YAML folder:", format(structure(sum(file.size(list.files(dir, recursive = TRUE, full.names = TRUE))), class = "object_size"), units = "KB"), "\n")
