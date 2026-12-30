# Proposed themes (and regions, where missing) for the 297 milestones -> themes-proposed.csv
# Run from the package root. Coded by Claude from the tag lines and descriptions, 2026-12-30;
# MF's corrections are made in milestone-themes.xlsx, not here. See README.md.
devtools::load_all(quiet = TRUE)

# Main theme. Everything not listed here is "Forms".
main <- list(
  Content = c(4, 6, 17, 18, 21, 25, 26, 27, 30, 32, 41, 43, 44, 45, 50, 51, 61, 84, 88, 107,
              112, 152, 160, 205, 284),
  Theory = c(16, 20, 22, 31, 36, 37, 40, 42, 47, 55, 59, 60, 62, 63, 64, 68, 70, 72, 73, 91, 98,
             106, 115, 122, 149, 167, 185, 190, 202, 217, 219, 268, 272, 282, 287, 291),
  Technology = c(5, 7, 15, 19, 29, 33, 34, 39, 54, 58, 82, 85, 97, 100, 110, 116, 131, 141, 159,
                 161, 164, 173, 175, 183, 197, 207, 212, 213, 214, 216, 221, 283, 290, 295),
  Dissemination = c(87, 95, 104, 111, 114, 124, 125, 128, 133, 138, 139, 156, 157, 172, 179, 180,
                    181, 184, 186, 191, 193, 194, 196, 210, 211, 226, 228, 232, 233, 236, 237,
                    243, 245, 247, 254, 259, 260, 261, 262, 264, 271, 274, 279, 285, 299, 301),
  Standards = c(67, 127, 140, 153, 154, 166, 168, 176, 187, 189, 200, 201, 208, 222, 223, 235,
                240, 241, 256, 275))

# Optional second theme
second <- list(
  Forms = c(43, 60, 73, 87, 106, 107, 112, 114, 122, 149, 152, 157, 167, 175, 183, 161, 207, 217,
            219, 233, 236, 240, 254, 259, 260, 261, 262, 268, 272, 279, 282, 284, 285, 287),
  Content = c(28, 35, 38, 47, 53, 81, 126, 130, 141, 159, 171, 177, 301, 164),
  Theory = c(8, 11, 12, 17, 44, 46, 48, 52, 69, 83, 121, 136, 158, 160, 162, 165, 178, 182, 195,
             199, 214, 229, 257, 258, 265, 269, 290, 293),
  Technology = c(25, 26, 30, 31, 84, 88, 156, 205, 225, 226, 247, 264, 271),
  Dissemination = c(24, 27, 72, 82, 123, 129, 144, 153, 189, 208, 221, 275, 303),
  Standards = c(125, 198, 209, 238, 244, 245, 299))

# Doubtful ones, with the reason
unsure <- list(
  "Early map or atlas: a new form, or a record of geography (Content)?" = c(1, 2, 3, 13, 24, 77, 90, 296),
  "Graph paper: Technology, Forms (a new scale) or Dissemination?" = c(82, 87, 156, 161, 175, 183, 207),
  "Atlas or album: Dissemination, or Forms for what is in it?" = c(114, 144, 157),
  "Software or interactive system: Dissemination, Forms or Technology?" = c(221, 226, 236, 247, 259, 260, 261, 262, 264, 271, 274, 299),
  "Exhibition, congress or report: Dissemination or Standards?" = c(125, 128, 245),
  "Not a contribution as such" = c(210),
  "Mostly about data, or about how they were shown?" = c(107, 112, 152, 160, 284, 301, 303),
  "Theory, or the graph that showed it?" = c(46, 48, 149, 167, 185, 217, 219, 272, 282, 287),
  "Mathematics or tables, not directly graphical" = c(20, 31, 62, 64, 73),
  "Doesn't fit any theme well" = c(67, 81, 136, 154, 166, 212),
  "A display that depends on a technology" = c(225, 285),
  "First wide use, rather than something new" = c(95, 104, 111, 124))

# Regions for milestones without a location, from where their authors lived
region_new <- list(
  Europe = c(3, 16, 23, 24, 25, 26, 29, 33, 34, 36, 39, 41, 43, 53, 54, 59, 61, 77, 78, 80, 81,
             83, 84, 87, 95),
  "N. America" = c(86, 288), Other = 8)
region_unsure <- c("3" = "Roman; no author given", "8" = "Ptolemy, Alexandria",
                   "210" = "No author or place: not proposed",
                   "288" = "Flanagan: nothing in the database, a guess")

m <- as.data.frame(milestone())
flat <- function(x) setNames(rep(names(x), lengths(x)), unlist(x))
key <- as.character(m$mid)
for (x in list(main, second, unsure, region_new))
  stopifnot(!anyDuplicated(unlist(x)), all(unlist(x) %in% m$mid))

theme <- unname(flat(main)[key]); theme[is.na(theme)] <- "Forms"
sec <- unname(flat(second)[key])
stopifnot(!any(sec == theme, na.rm = TRUE))

# Epochs of the package; before 1500 goes in the first, 2000 on in the last
ep <- define_epochs()$start[-1]
lab <- define_epochs()$label
stopifnot(length(lab) == length(ep) + 1)
region <- as.character(milestone_region(m))
stopifnot(all(is.na(region[m$mid %in% unlist(region_new)])))

s <- milestone2subject(); a <- milestone2aspect()
out <- data.frame(
  mid = m$mid, slug = m$slug, year = m$date_from_numeric,
  epoch = lab[findInterval(m$date_from_numeric, ep) + 1],
  tag = trimws(m$tag), description = trimws(gsub("\\s+", " ", m$description)),
  subject = s$subject[match(m$mid, s$mid)], aspect = a$aspect[match(m$mid, a$mid)],
  region = region, region_proposed = unname(flat(region_new)[key]),
  region_note = unname(region_unsure[key]),
  theme_proposed = theme, second_proposed = sec, unsure = unname(flat(unsure)[key]))
out <- out[order(out$year, out$mid), ]
write.csv(out, "dev/categories-themes/themes-proposed.csv", row.names = FALSE, na = "",
          fileEncoding = "UTF-8")
print(table(out$theme_proposed)); print(table(out$second_proposed, useNA = "ifany"))
cat(sum(!is.na(out$unsure)), "unsure;", sum(is.na(out$region) & is.na(out$region_proposed)), "without region\n")
print(table(factor(out$epoch, unique(out$epoch))))
