# fix-data.R -- corrections to the package data (data/*.RData), applied after the tables
# are built from the database .csv files by the read_*.R scripts in this folder.
#
# Each fix is a numbered section: what was wrong, how it was found (most by the tests in
# tests/testthat/test-data.R; see dev/data-fixes.md), and the change. The script is idempotent:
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

# Milestones removed by a later section: when the script is run again, earlier fixes to their
# text are skipped
removed_mid <- 94   # section 15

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


# 4. Author birth and death dates ---------------------------------------------------
# 24 authors had a birthdate or deathdate whose year disagreed with `lived` (found by
# tests/testthat/test-data.R).
#
# 4a. 20 of them are dates from 2002-2012 whose parts were scrambled when stored: the
#     stored day is the real two-digit year, the stored year (last two digits) the real
#     month, and the stored month the real day. E.g. Mendeleev died 1907-02-02, stored as
#     2002-02-07; Bertin died 2010-05-03, stored as 2005-03-10. Unscrambling, with the
#     century from `lived`, gives the year in `lived` in all 20 cases. The day is not
#     always recovered: for Kruskal and Cheysson the sources give a different day (below).
#     Checked against sources (Wikipedia, MacTutor, Encyclopedia of Mathematics, NDB,
#     obituaries) for Kruskal, Cheysson, Mayr, Biderman and Harman; the others agree with
#     well-known dates.
# 4b. 4 have a wrong digit or a wrong `lived`.
#
# Each row changes `field` of author `aid` from `old` to `new`, and only if it still
# has the old value.

author_fixes <- read.csv(text = "
aid,field,old,new,note
19,birthdate,2012-03-24,1924-12-03,Backus: 4a
25,birthdate,2006-04-02,1902-06-04,Beck: 4a
35,birthdate,2007-10-23,1923-07-10,Biderman: 4a
53,birthdate,2007-01-23,1923-07-01,Chernoff: 4a
77,birthdate,2005-01-26,1926-05-01,Ehrenberg: 4a
131,birthdate,2006-05-13,1913-06-05,Harman (spelled Harmon in the data): 4a
145,birthdate,2012-09-06,1906-12-09,Hopper: 4a
286,birthdate,2007-01-03,1903-07-01,U.S. Bureau of the Census (moved to the Dept of Commerce and Labor 1903-07-01): 4a
2,deathdate,2010-12-26,1926-10-12,Abbott: 4a
32,deathdate,2007-07-22,1922-07-07,Bertillon: 4a
34,deathdate,2005-03-10,2010-05-03,Bertin: 4a
55,deathdate,2002-10-10,1910-02-07,Cheysson: 4a gives 1910-02-10; Wikipedia 7 Feb (a 1912 obituary in the Swiss statistical journal says 17 Feb)
165,deathdate,2009-09-10,2010-09-19,Kruskal: 4a gives 2010-09-09; died 19 Sep 2010 (MacTutor; Princeton memorial)
179,deathdate,2007-10-11,1911-07-10,Levasseur: 4a
197,deathdate,2009-06-25,1925-09-06,Mayr: 4a
202,deathdate,2002-02-07,1907-02-02,Mendeleev: 4a
214,deathdate,2008-10-15,1915-08-10,Moseley: 4a
216,deathdate,2005-08-04,1904-05-08,Muybridge: 4a
292,deathdate,2004-04-23,1923-04-04,Venn: 4a
294,deathdate,2010-02-02,2002-10-02,Von Foerster: 4a
30,deathdate,1715-08-16,1705-08-16,Jacob Bernoulli: 4b; died 1705
169,deathdate,1839-02-01,1938-02-01,Lallemand: 4b; died 1938
215,birthdate,1829-09-29,1836-09-29,Mulhall: 4b; born 1836
41,lived,1700-1733,1700-1773,Buache: 4b; died 1773 (deathdate 1773-01-27 is right)
165,lived,1929-2010,1928-2010,Kruskal: 4b; born 1928-01-29 (MacTutor)
", stringsAsFactors = FALSE, strip.white = TRUE)

n_changed <- 0
for (i in seq_len(nrow(author_fixes))) {
  f <- author_fixes[i, ]
  row <- which(d$author$aid == f$aid)
  stopifnot(length(row) == 1)
  cur <- as.character(d$author[[f$field]][row])
  if (identical(cur, f$new)) next                       # already fixed
  if (!identical(cur, f$old))
    stop("author ", f$aid, " ", f$field, ": expected ", f$old, ", found ", cur)
  d$author[[f$field]][row] <- if (inherits(d$author[[f$field]], "Date")) as.Date(f$new) else f$new
  n_changed <- n_changed + 1
}
if (n_changed) log_fix("4. author dates", "author", n_changed)


# 5. Single-cell corrections in any table ---------------------------------------------
# Each row sets `field` of the row of `table` whose first column (the id) is `id`, from
# `old` to `new` (`NA` for a missing value), and only if it still has the old value.

cell_fixes <- read.csv(text = "
table,id,field,old,new,note
author,165,birthdate,NA,1928-01-29,Kruskal: born 29 Jan 1928 (MacTutor)
author,131,lname,Harmon,Harman,Harry H. Harman (Wikipedia; Psychometrika obituary 1977)
author,131,lnames,Harmon,Harman,(same)
author,131,deathdate,NA,1976-06-08,Harman: died 8 Jun 1976 in Princeton (Wikipedia; Psychometrika obituary 1977)
mediaitem,341,title,Harry Harmon portrait,Harry Harman portrait,(same)
milestone,214,slug,1944Harmon,1944Harman,(same); the key of the milestone and of its YAML file
mediaitem,728,url,http://datavis.ca/milestones/uploads/images/uploads/files/levasseur/Levasseur-StatistiqueGraphique.pdf,http://datavis.ca/milestones/uploads/files/levasseur/Levasseur-StatistiqueGraphique.pdf,1885Levasseur: the images folder was put in front of the address (2026-12-21; the file is in the site backup and the Wayback Machine)
mediaitem,729,url,http://datavis.ca/milestones/uploads/images/uploads/files/minard/biography.pdf,http://datavis.ca/milestones/uploads/files/minard/biography.pdf,1844Minard: (same)
mediaitem,730,url,http://datavis.ca/milestones/uploads/images/uploads/files/re-minard.html,http://datavis.ca/gallery/re-minard.php,1869Minard: (same); there is no re-minard.html: the page is gallery/re-minard.php (site backup; Wayback Machine 2010-2011)
mediaitem,1904,url,http://datavis.ca/milestones/uploads/images/datavis.ca/gallery/guerry/ordonnateur.pdf,http://datavis.ca/papers/ordonnateur/ordonnateur.pdf,1854Guerry: (same); the paper is in papers/ordonnateur/ (site backup)
", stringsAsFactors = FALSE, strip.white = TRUE, na.strings = "NA",
   colClasses = "character")

for (i in seq_len(nrow(cell_fixes))) {
  f <- cell_fixes[i, ]
  tab <- f$table
  row <- which(d[[tab]][[1]] == as.numeric(f$id))
  stopifnot(length(row) == 1, f$field %in% names(d[[tab]]))
  x <- d[[tab]][[f$field]]
  cur <- as.character(x[row])
  if (identical(cur, f$new)) next                       # already fixed
  if (!identical(cur, f$old))
    stop(tab, " ", f$id, " ", f$field, ": expected ", f$old, ", found ", cur)
  x[row] <- if (inherits(x, "Date")) as.Date(f$new)
            else if (is.numeric(x)) as.numeric(f$new)
            else f$new
  d[[tab]][[f$field]] <- x
  log_fix("5. cell corrections", paste0(tab, "$", f$field), 1)
}


# 6. Links between milestones and authors / aspects ---------------------------------
# milestone2author had 16 links to authors that don't exist: aid 1 (15 milestones; in
# the database's admin pages this was "Unknown") and aid 45 (mid 237). A milestone with
# no author links has unknown author(s), as in the YAML files.
#   - truly unknown: drop the link (10 milestones, plus 335BCPeutinger, whose author is
#     unknown; the slug names the map's later owner)
#   - author is in the table: relink (1933Neurath -> Neurath 218; 1798Senefelder ->
#     Senefelder 263, who had no milestone)
#   - 1975Census: aid 45 was presumably the Census Bureau, now aid 286
#   - still to decide: 1857ISI, 1857aISI (International Statistical Congress, 1857; the
#     Institute, aid 155, dates from 1885); left linked to aid 1 for now
# milestone2aspect: mid 202 (1927Thurstone) had no aspect; Statistics & Graphics.
# milestone2subject: three U.S. government chartbooks and atlases of social and economic
# data had subject Mathematical; Human, as for 1976USCensus (2026-12-18): 1973USBudget
# (social indicators), 1974USCensus (Urban Atlas, bivariate maps of census data),
# 1975Census (economic and social briefings).
#
# Each row: in `table`, for milestone `mid`, change the link to `old` into `new`; old NA
# adds a link, new NA drops it. Applied only if the old link (or, to add, no such link)
# is there.

link_fixes <- read.csv(text = "
table,mid,old,new,note
milestone2author,1,1,NA,6200BCUnknown
milestone2author,5,1,NA,170BCparchment
milestone2author,283,1,NA,100 BCUnknown
milestone2author,9,1,NA,950Unknown
milestone2author,27,1,NA,1600sUnknown
milestone2author,124,1,NA,1852Unknown
milestone2author,161,1,NA,1883Unknown
milestone2author,179,1,NA,1910Unknown
milestone2author,210,1,NA,1935Unknown
milestone2author,138,1,NA,1872USCongress
milestone2author,3,1,NA,335BCPeutinger: author unknown
milestone2author,208,1,218,1933Neurath -> Otto Neurath
milestone2author,85,1,263,1798Senefelder -> Aloys Senefelder
milestone2author,237,45,286,1975Census -> U.S. Bureau of the Census
milestone2aspect,202,NA,2,1927Thurstone: Statistics & Graphics
milestone2author,127,1,354,1857ISI -> International Statistical Congress (new author 354)
milestone2author,128,1,354,1857aISI -> International Statistical Congress (new author 354)
milestone2reference,53,365,NA,1701Halley: Flatland (1884) is not a reference for it
milestone2reference,85,365,NA,1798Senefelder: (same)
milestone2reference,221,365,NA,1960sFisher: (same)
milestone2reference,53,NA,458,1701Halley: restore Thrower:1981 (The Three Voyages of Edmond Halley)
milestone2reference,221,NA,478,1960sFisher: restore Tomlinson:1988 (Reflections on a Revolution ... 1958-1988)
milestone2reference,85,NA,320,1798Senefelder: add Senefelder:1819 (A Complete Course of Lithography)
milestone2subject,232,2,4,1973USBudget: Mathematical -> Human
milestone2subject,234,2,4,1974USCensus: Mathematical -> Human
milestone2subject,237,2,4,1975Census: Mathematical -> Human
", stringsAsFactors = FALSE, strip.white = TRUE, na.strings = "NA")

# Flatland (rid 365), Abbott's 1884 novel, was linked to 4 milestones; only 1884Abbott is
# right. The cause is a bug in the database's admin pages (admin/includes/milestones.php):
# on the edit page each existing reference is a drop-down list of the references of its
# type, sorted by author, that omits references with an empty author and has no blank
# entry. A reference with no author (6 books, all edited volumes) is therefore not in its
# own list, the browser shows the first entry (for books, Abbott's Flatland), and saving
# the page (db_milestone_edit.php deletes and re-inserts all references) replaces it.
# The lost references are the no-author books that no milestone cites: Thrower:1981 for
# 1701Halley and Tomlinson:1988 for 1960sFisher (each an unmistakable match). For
# 1798Senefelder the third, Pearson:1978, doesn't fit; Senefelder:1819, also cited by no
# milestone and mentioned in its description, is added instead.

# New author for 1857ISI and 1857aISI: the International Statistical Congress, which met
# from 1853 (Brussels) to 1876 (Budapest); already the author of their reference. (The
# International Statistical Institute, aid 155, was founded in 1885.)
if (!any(d$author$aid == 354)) {
  stopifnot(!any(d$author$lname %in% "International Statistical Congress"))
  new_author <- d$author[1, ]
  new_author[] <- NA
  new_author$aid <- 354
  new_author$lname <- new_author$lnames <- "International Statistical Congress"
  new_author$lived <- "1853-1876"
  new_author$note <- "Met 1853-1876; not the International Statistical Institute (1885)"
  d$author <- rbind(d$author, new_author)
  log_fix("6. new author", "author", 1)
}

link_names <- list(milestone2aspect = list(id = "asid", name = "aspect", table = "aspect"),
                   milestone2subject = list(id = "sid", name = "subject", table = "subject"))
for (i in seq_len(nrow(link_fixes))) {
  f <- link_fixes[i, ]
  tab <- f$table
  lt <- d[[tab]]
  id <- names(lt)[2]                                    # aid, asid, ...
  has <- function(x) any(lt$mid == f$mid & lt[[id]] == x)
  if (is.na(f$old)) {                                   # add
    if (has(f$new)) next
    new_row <- lt[1, ]
    new_row[] <- NA
    new_row$mid <- f$mid
    new_row[[id]] <- f$new
    if (tab %in% names(link_names)) {                   # also the name column
      ln <- link_names[[tab]]
      new_row[[ln$name]] <- d[[ln$table]]$name[d[[ln$table]][[ln$id]] == f$new]
    }
    lt <- rbind(lt, new_row)
    lt <- lt[order(lt$mid), ]                           # stable: keeps order within mid
  } else {
    row <- which(lt$mid == f$mid & lt[[id]] == f$old)
    if (length(row) == 0) {
      if (is.na(f$new) || has(f$new)) next              # already done
      stop(tab, " mid ", f$mid, ": no link to ", f$old)
    }
    if (is.na(f$new)) {
      lt <- lt[-row, ]
    } else {
      lt[[id]][row] <- f$new
      if (tab %in% names(link_names)) {                 # also the name column
        ln <- link_names[[tab]]
        lt[[ln$name]][row] <- d[[ln$table]]$name[d[[ln$table]][[ln$id]] == f$new]
      }
    }
  }
  d[[tab]] <- lt
  log_fix("6. links", tab, 1)
}


# 7. Duplicate references ------------------------------------------------------------
# rid 579 repeats rid 577 (d'Ocagne 1885, Coordonnées parallèles et axiales), without
# the address, and with the same BibTeX key, Ocagne:1885. No milestone cites 579, so it
# is dropped.

dup_refs <- c(579)
stopifnot(!any(d$milestone2reference$rid %in% dup_refs))
drop <- d$reference$rid %in% dup_refs
if (any(drop)) {
  d$reference <- d$reference[!drop, ]
  log_fix("7. duplicate references", "reference", sum(drop))
}


# 8. Quotation marks, and LaTeX left in references -------------------------------------
# Found by milestoneR::milestone_record() (2026-12-20), which flags unbalanced quotes and
# LaTeX markup.
#
# 8a. The database often closes a quotation with two single quotes, TeX style:
#     "Histories''. 85 of them, in milestone tags, descriptions and notes and media titles
#     (no other text has any). Each becomes a double quote. Every one of them closes a
#     quotation, except in 1939Bush ("hyperlink'' and the ''World Wide Web''), where the
#     change also gives the right result, and 1637Fermat (8b).

quote_fields <- list(milestone = c("tag", "description", "note"),
                     mediaitem = c("title", "caption"))
for (tab in names(quote_fields)) {
  for (v in quote_fields[[tab]]) {
    x <- d[[tab]][[v]]
    hit <- !is.na(x) & grepl("''", x, fixed = TRUE)
    if (any(hit)) {
      d[[tab]][[v]][hit] <- gsub("''", '"', x[hit], fixed = TRUE)
      log_fix("8a. '' -> \"", paste0(tab, "$", v), sum(hit))
    }
  }
}

# 8b. Single text corrections, within a cell: in `field` of the row of `table` whose first
#     column is `id`, replace `old` by `new` (fixed strings, after 8a). Applied only if
#     `old` is there; if not, `new` must be (already fixed). Raw strings, r"[...]", so
#     backslashes are as stored.

text_fixes <- list(
  # milestones: quotes (8a has already changed '' to ")
  list("milestone", 135, "description", r"[ever produced)]", r"[ever produced")]",
       "1869Minard: the quote was never closed"),
  list("milestone", 134, "description", r"["Zeuner diagram)"]", r"["Zeuner diagram")]",
       "1869Zeuner: closing quote outside the parenthesis"),
  list("milestone", 37, "note", r"[calculus"" "(Boyer]", r"[calculus" (Boyer]",
       "1637Fermat: was calculus''\" ''(Boyer"),
  # references: LaTeX
  list("reference", 539, "title", r"[l\'histoire]", r"[l'histoire]",
       "MandeaMayaud:2004: LaTeX-escaped apostrophe"),
  list("reference", 570, "title", r"[fran{\\c{]",
       r"[française dans la campagne de {R}ussie 1812-1813]",
       "Minard:1869a: the second title was cut off at a LaTeX cedilla; completed from the map"),
  list("reference", 570, "note", r"[Loc{ENPC: Fol 10975, 10974/C612}]",
       r"[Location: ENPC: Fol 10975, 10974/C612]",
       "Minard:1869a: \\Loc{} (location of a copy) without its backslash"),
  list("reference", 598, "note", r"[\Loc{RGS: S0012110}]", r"[Location: RGS: S0012110]",
       "Adams:1679: \\Loc{}"),
  list("reference", 544, "note", r"[\\emph{L'ordre divin.]", r"[L'ordre divin.]",
       "Sussmilch:1741: \\emph{}"),
  list("reference", 544, "note", r"[celle-ci}, trans]", r"[celle-ci, trans]",
       "Sussmilch:1741: (end of \\emph{})"),
  list("reference", 544, "note", r"[l'esp\\`ece]", r"[l'espèce]",
       "Sussmilch:1741: LaTeX grave accent"),
  list("reference", 552, "note", r"[\\emph{The Commercial and Political Atlas and Statistical Breviary}]",
       r"[The Commercial and Political Atlas and Statistical Breviary]",
       "Playfair:1786: \\emph{}"),
  list("reference", 585, "title", r"[{Graphic-2}",]", r"[{Graphic-2}]",
       "Fowlkes:1969: stray quote and comma at the end of the title")
)

apply_text_fixes <- function(d, fixes, label) {
  for (f in fixes) {
    names(f) <- c("table", "id", "field", "old", "new", "note")
    row <- which(d[[f$table]][[1]] == f$id)
    if (length(row) == 0 && f$table == "milestone" && f$id %in% removed_mid) next
    stopifnot(length(row) == 1, f$field %in% names(d[[f$table]]))
    x <- d[[f$table]][[f$field]][row]
    if (grepl(f$old, x, fixed = TRUE)) {
      d[[f$table]][[f$field]][row] <- sub(f$old, f$new, x, fixed = TRUE)
      log_fix(label, paste0(f$table, "$", f$field), 1)
    } else if (!grepl(f$new, x, fixed = TRUE)) {
      stop(f$table, " ", f$id, " ", f$field, ": neither the old nor the new text is there (",
           f$note, ")")
    }
  }
  d
}
d <- apply_text_fixes(d, text_fixes, "8b. text corrections")


# 9. cite{} left from LaTeX, and words run together ----------------------------------
# Found 2026-12-21, after section 8: when the text was taken from LaTeX, \cite lost its
# backslash; and in some notes the space between two words was lost (in places where a
# citation or link was cut out). The citations become author-year, from the reference
# with that key: (Author, Year) in running text, [Author, Year] inside parentheses, and
# just the year or page where the text already names the author. The run-together words
# were found by spell-checking the text (hunspell) for words that split into two.
# Applied with apply_text_fixes() (section 8b); raw strings r"-[...]-", as some texts hold ]".

text_fixes9 <- list(
  # cite{}
  list("milestone", 62, "description",
       r"-[see cite{John:1883}.)]-",
       r"-[see John, 1883.)]-",
       "1748Achenwall"),
  list("milestone", 70, "description",
       r"-[than a table."cite[p. 204]{Tilling:1975}]-",
       r"-[than a table." [Tilling, 1975, p. 204])]-",
       "1765Lambert; also closes the parenthesis, which was never closed"),
  list("milestone", 83, "description",
       r"-[by Lalanne cite{Lalanne:1846})]-",
       r"-[by Lalanne [1846])]-",
       "1795Pouchet"),
  list("milestone", 85, "description",
       r"-[machine]" cite[p. 57]{Robinson:1982})]-",
       r"-[machine]" [Robinson, 1982, p. 57])]-",
       "1798Senefelder"),
  list("milestone", 90, "description",
       r"-[the world" cite{Winchester:2001}.]-",
       r"-[the world" (Winchester, 2001).]-",
       "1801Smith"),
  list("milestone", 94, "description",
       r"-[from 1826 cite[Plate 1, vol. 2]{Dupin:1827} according to Robinson cite[p. 232]{Robinson:1982}, rather than 1819 according to Funkhouser cite{Funkhouser:1937})]-",
       r"-[from 1826 [Dupin, 1827, vol. 2, Plate 1] according to Robinson [1982, p. 232], rather than 1819 according to Funkhouser [1937])]-",
       "1819Dupin"),
  list("milestone", 102, "description",
       r"-[Florence Nightingale cite{Nightingale:1857})]-",
       r"-[Florence Nightingale [1857])]-",
       "1829Guerry"),
  list("milestone", 148, "description",
       r"-[in dispute cite{Vandeschrick:2001})]-",
       r"-[in dispute [Vandeschrick, 2001])]-",
       "1875Lexis"),
  list("milestone", 165, "description",
       r"-[single line cite(Hankins:1999)]]-",
       r"-[single line (Hankins, 1999)]]-",
       "1884Ocagne: cite(), with parentheses"),
  list("milestone", 181, "description",
       r"-[displays cite{Roesle:1913}.]]-",
       r"-[displays (Roesle, 1913).]]-",
       "1911Roesle"),
  list("milestone", 210, "description",
       r"-[graphics)cite{FriendlyDenis:2001:valois}.]-",
       r"-[graphics) (Friendly & Denis, 2000).]-",
       "1935Unknown; the reference's year is 2000, though its key says 2001"),
  list("milestone", 214, "description",
       r"-[Classification Test) cite{Tucker:2002}]]-",
       r"-[Classification Test) (Tucker, 2002)]]-",
       "1944Harman"),
  list("milestone", 227, "description",
       r"-[von Mayr in 1877 cite[S. 78]{vonMayr:1877} for]-",
       r"-[von Mayr in 1877 (p. 78) for]-",
       "1971Siegel; S. = Seite, page"),
  list("milestone", 234, "description",
       r"-[von Mayr in 1874 cite[Fig. XIX]{vonMayr:1874} for]-",
       r"-[von Mayr in 1874 (Fig. XIX) for]-",
       "1974USCensus"),
  # words run together
  list("milestone", 45, "note",
       r"-[American", seeThe returns]-",
       r"-[American". The returns]-",
       "1666Talon: 'see' pointed to a citation that was cut out"),
  list("milestone", 116, "note",
       r"-[in 1845 seeand subsequent]-",
       r"-[in 1845, and subsequent]-",
       "1839Daguerre: (same)"),
  list("milestone", 184, "note",
       r"-[According to Brintonthe graph]-",
       r"-[According to Brinton, the graph]-",
       "1913City"),
  list("milestone", 44, "note",
       r"-[authorship questionhas]-",
       r"-[authorship question has]-",
       "1662Graunt"),
  list("milestone", 44, "note",
       r"-[by Wilcoxwho concludes]-",
       r"-[by Wilcox, who concludes]-",
       "1662Graunt"),
  list("milestone", 44, "note",
       r"-[a portion ofthe work]-",
       r"-[a portion of the work]-",
       "1662Graunt"),
  list("milestone", 213, "note",
       r"-[relay-basedHarvard]-",
       r"-[relay-based Harvard]-",
       "1944Aiken"),
  list("milestone", 213, "note",
       r"-[a mothflew into]-",
       r"-[a moth flew into]-",
       "1944Aiken"),
  list("milestone", 213, "note",
       r"-[report, whichstated:]-",
       r"-[report, which stated:]-",
       "1944Aiken"),
  list("milestone", 90, "note",
       r"-[is impressivefor its size]-",
       r"-[is impressive for its size]-",
       "1801Smith"),
  list("milestone", 102, "note",
       r"-[by hour of theday]-",
       r"-[by hour of the day]-",
       "1829Guerry"),
  list("milestone", 290, "description",
       r"-[relationship betweensocial and]-",
       r"-[relationship between social and]-",
       "1854Guerry"),
  list("mediaitem", 311, "title",
       r"-[Zworykin,portrait]-",
       r"-[Zworykin portrait]-",
       "1929Zworykin"),
  list("mediaitem", 1661, "title",
       r"-[AlInselberg portrait]-",
       r"-[Al Inselberg portrait]-",
       "Inselberg")
)
d <- apply_text_fixes(d, text_fixes9, "9. cite{}, run-together")


# 10. Accents that lost their LaTeX backslash ------------------------------------------
# \'e written as 'e when the backslash was lost: L'eon (Léon) Lalanne, the author of
# Lalanne:1845 and Lalanne:1846 (author table: Léon Lalanne, 1811-1892); R'epartition,
# o'u, G'eographie, De'couverte. Found 2026-12-21 by searching all text for a letter,
# an apostrophe and a lowercase letter that is not a French elision (l', d', qu', ...)
# or an English contraction. Also one word run together (d'Ocagne'sbook).

text_fixes10 <- list(
  list("reference", 564, "author", r"-[Lalanne, L'eon]-", r"-[Lalanne, Léon]-",
       "Lalanne:1845"),
  list("reference", 567, "author", r"-[Lalanne, L'eon]-", r"-[Lalanne, Léon]-",
       "Lalanne:1846"),
  list("reference", 596, "title", r"-[R'epartition]-", r"-[Répartition]-",
       "Martonne:1919:map"),
  list("reference", 596, "title", r"-[Pays o'u dominant]-", r"-[Pays où dominant]-",
       "Martonne:1919:map"),
  list("reference", 594, "journal", r"-[Annales de G'eographie]-", r"-[Annales de Géographie]-",
       "Martonne:1920"),
  list("mediaitem", 478, "title", r"-[De'couverte d'un]-", r"-[Découverte d'un]-",
       "1752Euler (media)"),
  list("mediaitem", 1983, "title", r"-[d'Ocagne'sbook]-", r"-[d'Ocagne's book]-",
       "1884Ocagne: run together")
)
d <- apply_text_fixes(d, text_fixes10, "10. lost accents")


# 11. Author lives: wrong person, wrong dates, deaths not recorded ----------------------
# Found 2026-12-22 while designing plot_author() (lifespans from `lived`, and authors'
# ages at their milestones). Sources in the notes. Same form as section 5: each row sets
# `field` of author `id` from `old` to `new`, only if it still has the old value.
#
# 11a. Richard A. Becker (aid 26), of Bell Labs and the S language (milestones 1978, 1987),
#      had the dates and places of Richard Becker the German physicist (born Hamburg
#      1887-12-03, died Bad Schwalbach 1955). His own dates are not known: cleared.
# 11b. Johann Heinrich Schulze (aid 259): died 1744-10-10, not 1687 (lived "1687-1687").
# 11c. Authors recorded as living who have died; and Frere de Montizon, whose dates
#      the BnF gives as 1790-1859.
# 11d. Found by plot_author(type = "age"): Fourcroy was 16 at his 1782 milestone, as the
#      wrong Fourcroy. And smaller things: an accent; Vienna in Italy.

cell_fixes11 <- read.csv(text = r"-(
table,id,field,old,new,note
author,26,lived,1887-1955,NA,11a: Becker: dates of Richard Becker the physicist
author,26,birthdate,1887-12-03,NA,11a: (same)
author,26,birthplace,"Hamburg, Germany",NA,11a: (same)
author,26,birthlat,53.5510846,NA,11a: (same)
author,26,birthlong,9.9936818,NA,11a: (same)
author,26,deathplace,"Bad Schwalbach, Germany",NA,11a: (same)
author,26,deathlat,50.1416283,NA,11a: (same)
author,26,deathlong,8.0674608,NA,11a: (same)
author,259,lived,1687-1687,1687-1744,11b: Schulze died 10 Oct 1744 in Halle (Wikipedia; Encyclopedia.com)
author,259,deathdate,1687-10-10,1744-10-10,11b: (same)
author,322,lived,1948-,1948-2017,11c: Rosling: born 27 Jul 1948; died 7 Feb 2017 (Gapminder; Karolinska Institutet)
author,322,birthdate,NA,1948-07-27,11c: (same)
author,322,deathdate,NA,2017-02-07,11c: (same)
author,85,lived,1942-,1942-2016,11c: Fienberg: born 27 Nov 1942; died 14 Dec 2016 (Carnegie Mellon obituary)
author,85,birthdate,NA,1942-11-27,11c: (same)
author,85,deathdate,NA,2016-12-14,11c: (same)
author,304,lived,1944-,1944-2021,11c: Wilkinson: died 10 Dec 2021 (FlowingData; ASA Amstat News Feb 2022)
author,304,deathdate,NA,2021-12-10,11c: (same)
author,53,lived,1923-,1923-2026,11c: Chernoff: died 6 Jul 2026 (Harvard and Stanford statistics departments)
author,53,deathdate,NA,2026-07-06,11c: (same)
author,154,lived,1936-,1936-2019,11c: Inselberg: born 22 Oct 1936; died 30 Dec 2019 (Univ. of Illinois Aerospace Engineering tribute; Wikipedia)
author,154,birthdate,NA,1936-10-22,11c: (same)
author,154,deathdate,NA,2019-12-30,11c: (same)
author,160,lived,1944-,1944-2022,11c: Keiding: born 14 May 1944; died 3 Mar 2022 (ISI in memoriam; JRSS A 185:1456)
author,160,birthdate,NA,1944-05-14,11c: (same)
author,160,deathdate,NA,2022-03-03,11c: (same)
author,324,lived,1933-,1933-2024,11c: Spence: died 20 Sep 2024 (Imperial College obituary)
author,324,deathdate,NA,2024-09-20,11c: (same)
author,324,birthplace,"Birthplace Hull, Yorkshire, England","Hull, Yorkshire, England",11c: (same); 'Birthplace' was part of the value
author,21,lived,1934-,1934-2026,11c: Barabba: died 21 Sep 2026 (Legacy.com obituary; Census Bureau director's blog)
author,21,deathdate,NA,2026-09-21,11c: (same)
author,219,lived,1925-,1925-2014,11c: Carol M. Newton: 1925-2014 (UC Academic Senate in memoriam); day not known
author,94,lived,1788-,1790-1859,11c: Frere de Montizon: born Paris 8 Jan 1790; died Paris 28 Feb 1859 (BnF authority record)
author,94,birthdate,NA,1790-01-08,11c: (same)
author,94,deathdate,NA,1859-02-28,11c: (same)
author,94,lname,Frere de Montizon,Frère de Montizon,11d: accent (BnF)
author,94,lnames,Frere de Montizon,Frère de Montizon,11d: (same)
author,91,givennames,Charles de,Charles-René de,11d: Fourcroy: the 1782 table is by Charles-René de Fourcroy (1715-1791) (Dainville 1958; Wikipedia)
author,91,lived,1766-c.1810,1715-1791,11d: (same); 1766 was Charles Louis de Fourcroy
author,91,birthdate,NA,1715-01-19,11d: (same)
author,91,deathdate,NA,1791-01-12,11d: (same)
author,91,birthplace,France,"Paris, France",11d: (same)
author,91,birthlat,46.227638,48.856614,11d: (same)
author,91,birthlong,2.213749,2.3522219,11d: (same)
author,91,note,Death year some time after 1810,NA,11d: (same)
author,294,birthplace,"Vienna, Italy","Vienna, Austria",11d: Von Foerster: born in Vienna (Wikipedia)
author,294,birthlat,43.777227,48.2081743,11d: (same)
author,294,birthlong,7.348692,16.3738189,11d: (same)
)-", stringsAsFactors = FALSE, strip.white = TRUE, na.strings = "NA",
   colClasses = "character")

for (i in seq_len(nrow(cell_fixes11))) {
  f <- cell_fixes11[i, ]
  tab <- f$table
  row <- which(d[[tab]][[1]] == as.numeric(f$id))
  stopifnot(length(row) == 1, f$field %in% names(d[[tab]]))
  x <- d[[tab]][[f$field]]
  cur <- as.character(x[row])
  if (identical(cur, f$new)) next                       # already fixed
  if (!identical(cur, f$old))
    stop(tab, " ", f$id, " ", f$field, ": expected ", f$old, ", found ", cur)
  x[row] <- if (inherits(x, "Date")) as.Date(f$new)
            else if (is.numeric(x)) as.numeric(f$new)
            else f$new
  d[[tab]][[f$field]] <- x
  log_fix("11. author lives", paste0(tab, "$", f$field), 1)
}


# 12. A lost accent, words run together, a note cut off ------------------------------
# Found 2026-12-22 while checking the YAML. The note of 1846Lalanne
# was cut off at a LaTeX accent, "Tourn{\`e}s", like Minard's title in section 8; it cites
# Tournes:2000, a reference of the milestone, whose author is Dominique Tournès (grave
# accent, not acute).

text_fixes12 <- list(
  list("mediaitem", 949, "title", r"-[La M'ethode Graphique]-", r"-[La Méthode Graphique]-",
       "1878Marey (media): lost accent"),
  list("milestone", 121, "note", r"-[Calculatorcombining]-", r"-[Calculator combining]-",
       "1846Lalanne: run together"),
  list("milestone", 121, "note", r"-[(described by Tourn{è]-",
       r"-[(described by Tournès, 2000).]-", "1846Lalanne: cut off at a LaTeX accent"),
  list("reference", 569, "author", r"-[Tournés, D.]-", r"-[Tournès, D.]-",
       "Tournes:2000: Dominique Tournès")
)
d <- apply_text_fixes(d, text_fixes12, "12. accent, run together, cut off")


# 13. Laplace's death date; Kircher misspelled; two references not in the data ---------
# Found 2026-12-26/27 while moving the Milestones site pages and the calendar.
# 13a. Laplace died 5 March 1827 in Paris (MacTutor; Britannica), not 5 February.
# 13b. Athanasius Kircher was spelled "Kirscher": his name, the milestone's text, slug
#      (and YAML file name) and the key of his reference. As for 1944Harman (section 5),
#      the slug changes.
# 13c. Two references cited by the Milestones site pages and the calendar, but not in the
#      data: HoffGeddes:1959 and Mendeleev:1889 (from MF's timeref.bib). No milestone
#      cites them.

cell_fixes13 <- read.csv(text = r"-(
table,id,field,old,new,note
author,330,deathdate,1827-02-05,1827-03-05,13a: Laplace died 5 Mar 1827 (MacTutor; Britannica)
author,162,lname,Kirscher,Kircher,13b: Athanasius Kircher
author,162,lnames,Kirscher,Kircher,13b: (same)
milestone,39,slug,1646Kirscher,1646Kircher,13b: (same); the key of the milestone and of its YAML file
reference,278,author,"Kirscher, Athanasius","Kircher, Athanasius",13b: (same)
reference,278,bibtexkey,Kirscher:1646,Kircher:1646,13b: (same)
)-", stringsAsFactors = FALSE, strip.white = TRUE, na.strings = "NA",
   colClasses = "character")

for (i in seq_len(nrow(cell_fixes13))) {
  f <- cell_fixes13[i, ]
  tab <- f$table
  row <- which(d[[tab]][[1]] == as.numeric(f$id))
  stopifnot(length(row) == 1, f$field %in% names(d[[tab]]))
  x <- d[[tab]][[f$field]]
  cur <- as.character(x[row])
  if (identical(cur, f$new)) next                       # already fixed
  if (!identical(cur, f$old))
    stop(tab, " ", f$id, " ", f$field, ": expected ", f$old, ", found ", cur)
  x[row] <- if (inherits(x, "Date")) as.Date(f$new)
            else if (is.numeric(x)) as.numeric(f$new)
            else f$new
  d[[tab]][[f$field]] <- x
  log_fix("13. Laplace, Kircher", paste0(tab, "$", f$field), 1)
}

text_fixes13 <- list(
  list("milestone", 39, "description", "Kirscher, a Jesuit", "Kircher, a Jesuit",
       "13b: Kircher in the text")
)
d <- apply_text_fixes(d, text_fixes13, "13. Kircher")

new_refs13 <- list(
  list(rid = 627, type = "article", author = "Hoff, Hebbel E. & Geddes, L. A.",
       title = "Graphic Recording Before Carl Ludwig: An Historical Summary",
       journal = "Archives Internationales d'Histoire des Sciences", year = "1959",
       volume = "12", pages = "3-25", bibtexkey = "HoffGeddes:1959"),
  list(rid = 628, type = "article", author = "Mendeleev, Dmitri",
       title = "The Periodic Law of the Chemical Elements",
       journal = "Journal of the Chemical Society", year = "1889", volume = "55",
       pages = "634-656", bibtexkey = "Mendeleev:1889",
       note = paste("Faraday lecture delivered before the Fellows of the Chemical Society,",
                    "Tuesday, June 4th, 1889"))
)
for (r in new_refs13) {
  if (r$bibtexkey %in% d$reference$bibtexkey) next      # already added
  stopifnot(!r$rid %in% d$reference$rid)
  new_ref <- d$reference[1, ]
  new_ref[] <- NA
  for (v in names(r)) new_ref[[v]] <- r[[v]]
  d$reference <- rbind(d$reference, new_ref)
  log_fix("13. new references", "reference", 1)
}


# 14. Text pasted from Word; a garbled place name; the date of the palaeolithic map -----
# Found 2026-12-30 while coding themes for the milestones.
# 14a. The description of the Antikythera mechanism (mid 283) began with settings pasted
#      from Word.
# 14b. Chladni's place of death, Wrocław, was UTF-8 read as Windows-1252.
# 14c. The palaeolithic map of Abauntz (mid 296) was dated 0. Its reference, Utrilla:2009,
#      gives 13,660 calBP, that is, calibrated years before 1950: 13660 - 1950 = 11710 BC.
#      The slug (and YAML file name) has the date in it, so it changes too.

text_fixes14 <- list(
  list("milestone", 283, "description",
       "  Normal 0   false false false        MicrosoftInternetExplorer4       The Antikythera",
       "The Antikythera", "14a: 100BCUnknown: settings pasted from Word"),
  list("milestone", 283, "description", "luni-solar calendar. ", "luni-solar calendar.",
       "14a: (same) space at the end"),
  list("author", 58, "deathplace", "Wroc\u00c5\u201aaw", "Wroc\u0142aw", "14b: Chladni")
)
d <- apply_text_fixes(d, text_fixes14, "14. pasted or garbled text")

cell_fixes14 <- read.csv(text = r"-(
table,id,field,old,new,note
milestone,296,date_from_numeric,0,-11710,14c: 13660 calBP (Utrilla:2009)
milestone,296,date_to_numeric,0,-11710,14c: (same)
milestone,296,date_from,0,11710 BC,14c: (same)
milestone,296,date_to,0,ca. 11710 BC,14c: (same)
milestone,296,slug,0Utrilla,11710BCUtrilla,14c: (same); the key of the milestone and of its YAML file
)-", stringsAsFactors = FALSE, strip.white = TRUE, na.strings = "NA",
   colClasses = "character")

for (i in seq_len(nrow(cell_fixes14))) {
  f <- cell_fixes14[i, ]
  tab <- f$table
  row <- which(d[[tab]][[1]] == as.numeric(f$id))
  stopifnot(length(row) == 1, f$field %in% names(d[[tab]]))
  x <- d[[tab]][[f$field]]
  cur <- as.character(x[row])
  if (identical(cur, f$new)) next                       # already fixed
  if (!identical(cur, f$old))
    stop(tab, " ", f$id, " ", f$field, ": expected ", f$old, ", found ", cur)
  x[row] <- if (is.numeric(x)) as.numeric(f$new) else f$new
  d[[tab]][[f$field]] <- x
  log_fix("14. palaeolithic map", paste0(tab, "$", f$field), 1)
}


# 15. A milestone in the data twice: Dupin's choropleth map ----------------------------
# Found 2026-12-31 while checking the themes of the milestones. 1819Dupin (mid 94) and
# 1826Dupin (mid 99) are the same map. The text of 1819Dupin says that it dates from 1826,
# and its note was "This entry is now deprecated." 1819Dupin is removed (setting its status
# to draft would not do: drafts are left out only when the tables are first built). Its two
# images, and what it said about the date, go to 1826Dupin.

if (94 %in% d$milestone$mid) {
  stopifnot(d$milestone$slug[d$milestone$mid == 94] == "1819Dupin",
            d$milestone$slug[d$milestone$mid == 99] == "1826Dupin",
            is.na(d$milestone$note[d$milestone$mid == 99]))
  d$milestone$note[d$milestone$mid == 99] <- paste(
    "This map dates from 1826 [Dupin, 1827, vol. 2, Plate 1] according to Robinson",
    "[1982, p. 232], rather than 1819 according to Funkhouser [1937].")
  img <- which(d$mediaitem$mid == 94)
  d$mediaitem$mid[img] <- 99
  log_fix("15. Dupin: images moved", "mediaitem", length(img))
  for (tab in c("milestone", grep("^milestone2", tables, value = TRUE))) {
    drop <- d[[tab]]$mid == 94
    d[[tab]] <- d[[tab]][!drop, ]
    log_fix("15. Dupin, 1819 removed", tab, sum(drop))
  }
}


# 16. Milestones without a location; the Phillips curve; Ortelius ---------------------
# Found 2026-12-31 while checking the regions of the milestones for the themes article.
# 16a. 29 milestones had no location. 28 are filled in, with the place where the work was
#      most likely done, which may not be where it was published (rule of MF; see
#      dev/data-fixes.md), and only as exactly as a source was found for it (a city, or else
#      the country). 1935Unknown (mid 210, the lapse of interest) has no place, and stays NA.
# 16b. 1958Phillips had "NZ", where Phillips was born. The work was done at the London School
#      of Economics, and published in its journal, Economica.
# 16c. Ortelius was born and died in Antwerp, which is in Belgium, not France.

cell_fixes16 <- read.csv(text = r"-(
table,id,field,old,new,note
milestone,3,location,NA,Europe,16a: no author; where the lost Roman original was made is not known
milestone,8,location,NA,"Alexandria, Egypt",16a: Ptolemy worked there
milestone,16,location,NA,Italy,16a: Paris Manuscripts; the city is not known
milestone,23,location,NA,"Duisburg, Germany",16a: lived there from 1552
milestone,24,location,NA,"Antwerp, Belgium",16a: lived there; atlas published there
milestone,25,location,NA,Denmark,"16a: Herrevad Abbey (now in Sweden), then Hven"
milestone,26,location,NA,"Pisa, Italy",16a: by tradition (Viviani)
milestone,29,location,NA,"Dillingen, Germany",16a: taught there from 1603 (MacTutor)
milestone,33,location,NA,"London, England, UK",16a: Gresham College (MacTutor)
milestone,34,location,NA,"Tübingen, Germany",16a: built there
milestone,36,location,NA,"Florence, Italy",16a: lived there or near by; Dialogo printed there
milestone,39,location,NA,"Rome, Italy",16a: worked there; Ars Magna Lucis et Umbrae printed there
milestone,41,location,NA,Ireland,16a: the Down Survey
milestone,43,location,NA,"England, UK",16a: in Oxford; read to the Royal Society in London
milestone,53,location,NA,"London, England, UK",16a: from his Atlantic voyages; chart published in London
milestone,54,location,NA,"Amsterdam, Netherlands",16a: first trials there about 1710
milestone,59,location,NA,"England, UK",16a: lived in London; place of printing not confirmed
milestone,61,location,NA,Germany,"16a: army chaplain, then pastor at Etzin; published in Berlin"
milestone,77,location,NA,France,16a: city not known; published in Paris
milestone,78,location,NA,France,16a: military engineer; published in Paris
milestone,80,location,NA,"London, England, UK",16a: Atlas published there; lived in London
milestone,81,location,NA,"Wittenberg, Germany",16a: lectured there 1783-1792; published in Leipzig
milestone,83,location,NA,"Rouen, France",16a: manufacturer there; book published there
milestone,84,location,NA,"England, UK",16a: Boulton & Watt (Science Museum)
milestone,86,location,NA,"New York, USA",16a: maps of New York
milestone,87,location,NA,"England, UK",16a: lived in London; place of publication not confirmed
milestone,95,location,NA,"London, England, UK",16a: Faraday at the Royal Institution
milestone,288,location,NA,"North America",16a: MF: no definite source for where Flanagan lived
milestone,217,location,NZ,"London, England, UK",16b: London School of Economics
author,227,birthplace,"Antwerp, France","Antwerp, Belgium",16c: Ortelius
author,227,deathplace,"Antwerp, France","Antwerp, Belgium",16c: (same)
)-", stringsAsFactors = FALSE, strip.white = TRUE, na.strings = "NA",
   colClasses = "character", encoding = "UTF-8")

for (i in seq_len(nrow(cell_fixes16))) {
  f <- cell_fixes16[i, ]
  tab <- f$table
  row <- which(d[[tab]][[1]] == as.numeric(f$id))
  stopifnot(length(row) == 1, f$field %in% names(d[[tab]]))
  cur <- d[[tab]][[f$field]][row]
  if (identical(cur, f$new)) next                       # already fixed
  if (!identical(cur, f$old))
    stop(tab, " ", f$id, " ", f$field, ": expected ", f$old, ", found ", cur)
  d[[tab]][[f$field]][row] <- f$new
  log_fix("16. places", paste0(tab, "$", f$field), 1)
}


# 17. The Peutinger map is AD, not BC ---------------------------------------------------
# Found 2026-12-31 while looking for its location. 335BCPeutinger was dated 366-335 BC. The
# lost original of the map shows Constantinople (founded AD 328-330); Dilke dated it to
# AD 335-366, the same years. The surviving copy is from about 1200. The slug (and YAML file
# name) changes too.

cell_fixes17 <- read.csv(text = r"-(
table,id,field,old,new,note
milestone,3,date_from_numeric,-366,335,17: AD 335-366 (Dilke)
milestone,3,date_to_numeric,-335,366,17: (same)
milestone,3,date_from,366 BC,335,17: (same)
milestone,3,date_to,335 BC,366,17: (same)
milestone,3,slug,335BCPeutinger,335Peutinger,17: (same); the key of the milestone and of its YAML file
)-", stringsAsFactors = FALSE, strip.white = TRUE, na.strings = "NA",
   colClasses = "character")

for (i in seq_len(nrow(cell_fixes17))) {
  f <- cell_fixes17[i, ]
  row <- which(d$milestone$mid == as.numeric(f$id))
  stopifnot(length(row) == 1, f$field %in% names(d$milestone))
  x <- d$milestone[[f$field]]
  cur <- as.character(x[row])
  if (identical(cur, f$new)) next                       # already fixed
  if (!identical(cur, f$old))
    stop("milestone ", f$id, " ", f$field, ": expected ", f$old, ", found ", cur)
  x[row] <- if (is.numeric(x)) as.numeric(f$new) else f$new
  d$milestone[[f$field]] <- x
  log_fix("17. Peutinger: AD", paste0("milestone$", f$field), 1)
}


# 18. Typos in four descriptions of the 1600s ------------------------------------------
# Found 2027-01-02 while reviewing the 1600s page of the Milestones site.

text_fixes18 <- list(
  c("1610Galilei", "staelites", "satellites"),
  c("1620Gunter",  "trigonomic", "trigonometric"),
  c("1662Graunt",  "65\\%", "65%"),
  c("1669Huygens", "Gaunt's", "Graunt's"))

for (f in text_fixes18) {
  row <- which(d$milestone$slug == f[1])
  stopifnot(length(row) == 1)
  x <- d$milestone$description[row]
  if (grepl(f[2], x, fixed = TRUE)) {
    d$milestone$description[row] <- sub(f[2], f[3], x, fixed = TRUE)
    log_fix("18. typos, 1600s", f[1], 1)
  } else if (!grepl(f[3], x, fixed = TRUE)) {
    stop("milestone ", f[1], ": neither '", f[2], "' nor '", f[3], "' found")
  }
}


# 19. Typos in the 1700s; what du Carla's map was first to do ---------------------------
# Found 2027-01-02 while reviewing the 1700s page of the Milestones site. "First topographical
# map" (1782) was too broad: Cassini's survey of France is earlier. Du Carla's book proposed
# contour lines as a method for showing heights on land. Wording agreed with MF.

text_fixes19 <- list(
  list("milestone", 55, "description", "devine being", "divine being"),
  list("milestone", 63, "description", "emipirical", "empirical"),
  list("milestone", 59, "note", "Laplacelater", "Laplace later"),
  list("milestone", 59, "note", "Probabilities.A", "Probabilities. A"),
  list("milestone", 77, "tag", "First topographical map", "Topographical map with contours"),
  list("milestone", 77, "description", "First topographical map",
       "Perhaps the first topographical map to show relief with contour lines"),
  list("author", 41, "givennames", "Phillippe", "Philippe"),
  list("reference", 546, "author", "Buache, Phillippe", "Buache, Philippe"))

for (f in text_fixes19) {
  tab <- f[[1]]; field <- f[[3]]
  row <- which(d[[tab]][[1]] == f[[2]])
  stopifnot(length(row) == 1, field %in% names(d[[tab]]))
  x <- d[[tab]][[field]][row]
  if (grepl(f[[5]], x, fixed = TRUE)) next              # already fixed
  if (!grepl(f[[4]], x, fixed = TRUE))
    stop(tab, " ", f[[2]], " ", field, ": '", f[[4]], "' not found")
  d[[tab]][[field]][row] <- sub(f[[4]], f[[5]], x, fixed = TRUE)
  log_fix("19. 1700s text", paste0(tab, "$", field), 1)
}


# 20. Prichard misspelled; typos in 1800-1849 --------------------------------------------
# Found 2027-01-02 while reviewing the 1800-1849 page of the Milestones site.
# 20a. James Cowles Prichard was spelled "Pritchard": his name, the milestone's slug (and YAML
#      file name) and the title of a link. His reference, Prichard:1843, was already right.
# 20c. Verhulst's logistic curve had e^{rt}; growth toward the limit k needs e^{-rt}.
# 20d. The note on Herschel had lost its citation: Brock & Price (1980), already among the
#      milestone's references (MF).
# 20b. Typos, and "$sim$" left from LaTeX's \sim (also in 1874Mayr).

text_fixes20 <- list(
  list("author", 242, "lname", "Pritchard", "Prichard", "20a: James Cowles Prichard"),
  list("author", 242, "lnames", "Pritchard", "Prichard", "20a: (same)"),
  list("milestone", 119, "slug", "1843Pritchard", "1843Prichard", "20a: (same)"),
  list("mediaitem", 471, "title", "Pritchard", "Prichard", "20a: (same)"),
  list("milestone", 90, "note", "hand-colored)and", "hand-colored) and", "20b: space"),
  list("milestone", 114, "description", "accompanyments", "accompaniments", "20b: typo"),
  list("milestone", 118, "description", "graph(frequency", "graph (frequency", "20b: space"),
  list("milestone", 120, "description", "height $sim$ amount", "height ∼ amount", "20b: sim"),
  list("milestone", 120, "description", "area $sim$", "area ∼", "20b: sim"),
  list("milestone", 146, "description", "bars $sim$", "bars ∼", "20b: sim"),
  list("milestone", 295, "description", "machanical", "mechanical", "20b: typo"),
  list("milestone", 115, "description", "C e^{rt}", "C e^{-rt}", "20c: sign"),
  list("milestone", 106, "note", "See for some history", "See Brock & Price (1980) for some history",
       "20d: citation")
)
for (f in text_fixes20) {
  row <- which(d[[f[[1]]]][[1]] == f[[2]])
  stopifnot(length(row) == 1)
  x <- d[[f[[1]]]][[f[[3]]]][row]
  if (grepl(f[[5]], x, fixed = TRUE)) next              # already fixed
  if (!grepl(f[[4]], x, fixed = TRUE))
    stop(f[[1]], " ", f[[2]], " ", f[[3]], ": '", f[[4]], "' not found")
  d[[f[[1]]]][[f[[3]]]][row] <- sub(f[[4]], f[[5]], x, fixed = TRUE)
  log_fix("20. Prichard, 1800-49", paste0(f[[1]], "$", f[[3]]), 1)
}


# 21. The 1853 conference was the Congress, not the Institute; typos in 1850-1899 ---------
# Found 2027-01-02 while reviewing the 1850-1899 page of the Milestones site.
# 21a. 1853ISI was credited to the International Statistical Institute (aid 155), founded in
#      1885. It was the first International Statistical Congress (aid 354), as in 1857ISI and
#      1857aISI. The slug is unchanged. 1872Schwabe had the same mix-up in its text.
# 21b. The designer of the Russian train schedule was spelled three ways; now always Serjev (MF).
# 21c. Typos.

row <- which(d$milestone2author$mid == 125 & d$milestone2author$aid == 155)
if (length(row)) {
  d$milestone2author$aid[row] <- 354
  log_fix("21. 1853 Congress", "milestone2author", length(row))
}
stopifnot(any(d$milestone2author$mid == 125 & d$milestone2author$aid == 354))

text_fixes21 <- list(
  list("milestone", 140, "description", "8th ISI meetings",
       "8th International Statistical Congress", "21a: Congress"),
  list("milestone", 292, "description", "Lt. Sergev", "Lt. Serjev", "21b: Serjev"),
  list("milestone", 169, "description", "Lt. Sergeev", "Lt. Serjev", "21b: Serjev"),
  list("milestone", 292, "description", "35 railways stations", "35 railway stations", "21c: typo"),
  list("milestone", 290, "description", "inventedto", "invented to", "21c: space"),
  list("milestone", 152, "description", "regresions", "regressions", "21c: typo"),
  list("milestone", 158, "description", "Liebnitz", "Leibnitz", "21c: typo"),
  list("milestone", 159, "description", "fight of birds", "flight of birds", "21c: typo"),
  list("milestone", 166, "description", "possibile", "possible", "21c: typo"),
  list("milestone", 174, "description", "arrondisements", "arrondissements", "21c: typo"),
  list("milestone", 143, "note", "arrondisement", "arrondissement", "21c: typo"),
  list("keyword", 220, "name", "anonometric", "axonometric", "21c: typo")
)
for (f in text_fixes21) {
  row <- which(d[[f[[1]]]][[1]] == f[[2]])
  stopifnot(length(row) == 1)
  x <- d[[f[[1]]]][[f[[3]]]][row]
  if (grepl(f[[5]], x, fixed = TRUE)) next              # already fixed
  if (!grepl(f[[4]], x, fixed = TRUE))
    stop(f[[1]], " ", f[[2]], " ", f[[3]], ": '", f[[4]], "' not found")
  d[[f[[1]]]][[f[[3]]]][row] <- sub(f[[4]], f[[5]], x, fixed = TRUE)
  log_fix("21. 1850-99 text", paste0(f[[1]], "$", f[[3]]), 1)
}

# milestone2keyword has a copy of the keyword's name
hit <- which(d$milestone2keyword$keyword == "projection!anonometric")
if (length(hit)) {
  d$milestone2keyword$keyword[hit] <- "projection!axonometric"
  log_fix("21. 1850-99 text", "milestone2keyword", length(hit))
}


# 22. Names, a place, and text in 1900-1949 ---------------------------------------------
# Found 2027-01-02 while reviewing the 1900-1949 page of the Milestones site.
# 22a. Ellwood P. Cubberley (Stanford) was spelled "Cubberly", and Mordecai Ezekiel "Ezekial":
#      names, text, and the slugs (and YAML file names).
# 22b. Zworykin filed his 1923 patent while at Westinghouse, Pittsburgh (NAS memoir), not in Russia.
# 22c. The Mark I was not the first digital computer: Zuse's Z3 was running in 1941.
# 22d. A sentence cut off (1911Hertzsprung), and typos.

text_fixes22 <- list(
  list("author", 69, "lname", "Cubberly", "Cubberley", "22a"),
  list("author", 69, "lnames", "Cubberly", "Cubberley", "22a"),
  list("milestone", 193, "slug", "1918Cubberly", "1918Cubberley", "22a"),
  list("author", 339, "lname", "Ezekial", "Ezekiel", "22a"),
  list("author", 339, "lnames", "Ezekial", "Ezekiel", "22a"),
  list("milestone", 293, "slug", "1924Ezekial", "1924Ezekiel", "22a"),
  list("milestone", 293, "description", "Ezekial's", "Ezekiel's", "22a"),
  list("milestone", 197, "location", "Russia", "Pittsburgh, Pennsylvania, USA", "22b"),
  list("milestone", 213, "tag", "1st digital computer", "Harvard Mark I computer", "22c"),
  list("milestone", 213, "description", "the first digital computer,",
       "one of the first digital computers,", "22c"),
  list("milestone", 191, "description", "entended", "extended", "22d"),
  list("milestone", 205, "description", "the the amplitude", "the amplitude", "22d"),
  list("mediaitem", 2173, "title", "the the countries", "the countries", "22d")
)
for (f in text_fixes22) {
  row <- which(d[[f[[1]]]][[1]] == f[[2]])
  stopifnot(length(row) == 1)
  x <- d[[f[[1]]]][[f[[3]]]][row]
  if (grepl(f[[4]], x, fixed = TRUE)) {
    d[[f[[1]]]][[f[[3]]]][row] <- sub(f[[4]], f[[5]], x, fixed = TRUE)
    log_fix("22. 1900-49", paste0(f[[1]], "$", f[[3]]), 1)
  } else if (!grepl(f[[5]], x, fixed = TRUE)) {
    stop(f[[1]], " ", f[[2]], " ", f[[3]], ": '", f[[4]], "' not found")
  }
}

row <- which(d$milestone$mid == 182)
if (grepl("developed independently by\\s*$", d$milestone$description[row])) {
  d$milestone$description[row] <- sub("independently by\\s*$", "independently by Hertzsprung and Russell.",
                                      d$milestone$description[row])
  log_fix("22. 1900-49", "milestone$description", 1)
}


# Save the tables that changed ---------------------------------------------------------

for (tab in tables) {
  if (!identical(d[[tab]], orig[[tab]])) {
    rownames(d[[tab]]) <- NULL
    save_table(d[[tab]], tab)
    message("saved data/", tab, ".RData (", nrow(orig[[tab]]), " -> ", nrow(d[[tab]]), " rows)")
  }
}
