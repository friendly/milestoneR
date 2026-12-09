# make-image-review-kit.R -- build the "task 1 kit" for issues/help-wanted.md, task 1
# (better images for the milestones): for each milestone that has candidate images in the
# old IMatch collection, a folder with its current website image(s) and the candidates,
# and a table to record decisions in.
#
# Run from the package root:
#   Rscript dev/make-image-review-kit.R <site-images> <out>
# <site-images>  folder holding the website's uploads/images/ files (from the
#                friendly/milestones repository, or a backup of the site)
# <out>          folder to write the kit into (default:
#                C:/Dropbox/Documents/milestones/image-review-task1)
#
# Needs: the IMatch export and image folders in C:/Dropbox/Documents/milestones/
# (see issues/where-things-are.md), and the magick package for image sizes.
#
# Milestones are linked to IMatch records as in issues/milestones-image-db.md: by the
# record's Webref anchor (the milestone key), else by its BibTeX key through the
# milestone's references. Two old anchors are mapped: 150Ptolemy -> 90Ptolemy,
# 1989Wills -> 1989Craig.

args <- commandArgs(TRUE)
site_images <- if (length(args) >= 1) args[1] else stop("give the folder of website images")
out <- if (length(args) >= 2) args[2] else "C:/Dropbox/Documents/milestones/image-review-task1"
base <- "C:/Dropbox/Documents/milestones"

pkgload::load_all(".", quiet = TRUE)
stopifnot(dir.exists(site_images), dir.exists(base))

m <- milestone(); r <- reference(); m2r <- milestone2reference(); med <- mediaitem()

# IMatch records linked to milestones ---------------------------------------------------
x <- read.csv(file.path(base, "iMatch-export", "imatch-matched-extended.csv"),
              stringsAsFactors = FALSE, encoding = "UTF-8")
alias <- c("150Ptolemy" = "90Ptolemy", "1989Wills" = "1989Craig")
anchor <- ifelse(grepl("#", x$Webref), sub(".*#", "", x$Webref), NA)
anchor <- ifelse(anchor %in% names(alias), alias[anchor], anchor)
mid_web <- m$mid[match(anchor, m$slug)]
bib <- trimws(sub(" .*", "", x$BibtexKey))
mid_bib <- m2r$mid[match(r$rid[match(bib, r$bibtexkey)], m2r$rid)]
x$mid <- ifelse(!is.na(mid_web), mid_web, mid_bib)
x$linked_by <- ifelse(!is.na(mid_web), "webref", ifelse(!is.na(mid_bib), "bibtexkey", NA))
cand <- x[!is.na(x$mid) & !is.na(x$matched_path) & nzchar(x$matched_path), ]
cand <- cand[!duplicated(cand[, c("mid", "matched_path")]), ]
cand$src <- file.path(base, cand$matched_path)
cand <- cand[file.exists(cand$src), ]
cand$key <- m$slug[match(cand$mid, m$mid)]

# Current website images of those milestones ------------------------------------------
prefix <- "^https?://(www\\.)?datavis\\.ca/milestones/uploads/images/"
cur <- med[med$type == "image" & med$mid %in% cand$mid & grepl(prefix, med$url), ]
cur$file <- sub(prefix, "", cur$url)
cur$src <- file.path(site_images, cur$file)
cur$found <- file.exists(cur$src)
cur$key <- m$slug[match(cur$mid, m$mid)]

# Image sizes --------------------------------------------------------------------------
img_size <- function(f) {
  t(vapply(f, function(p) {
    i <- tryCatch(magick::image_info(magick::image_read(p))[1, ], error = function(e) NULL)
    if (is.null(i)) c(NA_real_, NA_real_) else c(i$width, i$height)
  }, numeric(2)))
}

# Write the kit ------------------------------------------------------------------------
dir.create(out, recursive = TRUE, showWarnings = FALSE)
safe <- function(s) gsub("[^A-Za-z0-9_.-]", "_", s)

copy_into <- function(src, dir) {
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  dest <- file.path(dir, basename(src))
  # different files with the same name: number them
  dup <- duplicated(tolower(dest)) | duplicated(tolower(dest), fromLast = TRUE)
  dest[dup] <- file.path(dir, paste0(ave(seq_along(src), dest, FUN = seq_along)[dup], "-",
                                     basename(src)[dup]))
  file.copy(src, dest, overwrite = TRUE)
  dest
}

cand$kit_file <- NA_character_
cur$kit_file <- NA_character_
for (k in unique(cand$key)) {
  d <- file.path(out, "images", safe(k))
  i <- which(cand$key == k)
  cand$kit_file[i] <- copy_into(cand$src[i], file.path(d, "candidates"))
  j <- which(cur$key == k & cur$found)
  if (length(j)) cur$kit_file[j] <- copy_into(cur$src[j], file.path(d, "current"))
}
rel <- function(p) ifelse(is.na(p), NA, sub(paste0("^", out, "/"), "", p))

message("reading image sizes ...")
cs <- img_size(cand$kit_file)
us <- img_size(cur$kit_file[!is.na(cur$kit_file)])
cur$width <- cur$height <- NA_real_
cur$width[!is.na(cur$kit_file)] <- us[, 1]
cur$height[!is.na(cur$kit_file)] <- us[, 2]

# current images of each milestone, as "file (w x h)"
cur_txt <- tapply(seq_len(nrow(cur)), cur$key, function(i)
  paste(sprintf("%s (%s)", cur$file[i],
                ifelse(is.na(cur$width[i]), "not found",
                       paste0(cur$width[i], "x", cur$height[i]))), collapse = "; "))
cur_max <- tapply(cur$width * cur$height, cur$key, function(a) suppressWarnings(max(a, na.rm = TRUE)))

tab <- data.frame(
  key = cand$key,
  tag = m$tag[match(cand$mid, m$mid)],
  current_images = unname(cur_txt[cand$key]),
  candidate = rel(cand$kit_file),
  cand_width = cs[, 1], cand_height = cs[, 2],
  larger_than_current = ifelse(is.na(cur_max[cand$key]) | !is.finite(cur_max[cand$key]), NA,
                               cs[, 1] * cs[, 2] > cur_max[cand$key]),
  imatch_title = cand$Title, imatch_caption = cand$Caption, imatch_who = cand$Who,
  imatch_when = cand$When, imatch_bibtexkey = cand$BibtexKey, linked_by = cand$linked_by,
  original_path = cand$matched_path,
  decision = "", note = "",
  stringsAsFactors = FALSE)
tab <- tab[order(m$date_from_numeric[match(tab$key, m$slug)], tab$key, tab$candidate), ]
write.csv(tab, file.path(out, "task1-candidates.csv"), row.names = FALSE, na = "",
          fileEncoding = "UTF-8")

# the IMatch catalogue, for reference
file.copy(file.path(base, "iMatch-export", "imatch-matched-extended.csv"),
          file.path(out, "imatch-catalogue.csv"), overwrite = TRUE)

message(sprintf("kit in %s: %d milestones, %d candidates, %d current images (%d not found)",
                out, length(unique(tab$key)), nrow(tab), sum(!is.na(cur$kit_file)),
                sum(!cur$found)))
if (any(!cur$found)) message("current images not found: ",
                             paste(cur$file[!cur$found], collapse = ", "))
