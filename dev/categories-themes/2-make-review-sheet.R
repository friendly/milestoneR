# themes-proposed.csv -> milestone-themes.xlsx, the sheet MF corrects. Run from the package root.
# Stops if the workbook exists, so that corrections are never overwritten.
library(openxlsx)
dir <- "dev/categories-themes"
file <- file.path(dir, "milestone-themes.xlsx")
if (file.exists(file)) stop(file, " exists and may hold corrections: rename or delete it first")
p <- read.csv(file.path(dir, "themes-proposed.csv"), encoding = "UTF-8", na.strings = "")
n <- nrow(p); last <- n + 1
themes <- data.frame(
  Theme = c("Forms", "Content", "Technology", "Theory", "Standards", "Dissemination"),
  `Name in Friendly (2005)` = c("Development and use of graphic forms",
    "Graphic content: data collection and recording", "Technology and enablement",
    "Theory and practice", "Theory and data on perception of visual displays",
    "Implementation and dissemination"),
  `What it covers` = c("New or extended ways to show data: charts, diagrams, thematic maps",
    "Measurement, recording devices, census, vital, social and economic data",
    "Printing, imaging, computing, video display; tools such as graph paper",
    "Probability, errors, estimation, modelling, exploratory data analysis",
    "Perception experiments, graphical standards, classifications and theories of graphs",
    "Software, textbooks, courses, albums, exhibitions, official and wide use"),
  check.names = FALSE)
regions <- c("Europe", "N. America", "Other")
epochs <- unique(p$epoch)

wb <- createWorkbook(); modifyBaseFont(wb, fontSize = 10, fontName = "Arial")
for (s in c("Read me", "Codes", "Tally")) addWorksheet(wb, s, gridLines = s == "Codes")
head <- createStyle(textDecoration = "bold", fgFill = "#1F4E79", fontColour = "#FFFFFF",
                    wrapText = TRUE, valign = "center")
input <- createStyle(fgFill = "#FFF9DB", fontColour = "#0000FF", border = "TopBottomLeftRight",
                     borderColour = "#D9D9D9", valign = "top", wrapText = TRUE)
top <- createStyle(valign = "top", wrapText = TRUE)
bold <- createStyle(textDecoration = "bold"); title <- createStyle(textDecoration = "bold", fontSize = 14)

# --- Codes
d <- with(p, data.frame(mid, year, epoch, tag, description, subject, aspect,
  theme_proposed, second_proposed, unsure,
  your_theme = NA_character_, your_second = NA_character_,
  region = ifelse(is.na(region), region_proposed, region),
  region_note = ifelse(is.na(region),
    paste0("Proposed", ifelse(is.na(region_note), " from the author's life", paste0(": ", region_note))), NA),
  your_region = NA_character_, your_comment = NA_character_))
i <- seq_len(n) + 1
d$final_theme  <- sprintf('IF(K%d="",H%d,K%d)', i, i, i)
d$final_second <- sprintf('IF(L%d="(none)","",IF(L%d<>"",L%d,IF(I%d="","",I%d)))', i, i, i, i, i)
d$final_region <- sprintf('IF(O%d<>"",O%d,IF(M%d="","",M%d))', i, i, i, i)
for (v in c("final_theme", "final_second", "final_region")) class(d[[v]]) <- c(class(d[[v]]), "formula")
writeData(wb, "Codes", d, headerStyle = head, withFilter = TRUE, keepNA = FALSE)
addStyle(wb, "Codes", top, rows = i, cols = 1:19, gridExpand = TRUE)
addStyle(wb, "Codes", input, rows = i, cols = c(11, 12, 15, 16), gridExpand = TRUE)
setColWidths(wb, "Codes", 1:19, c(6, 7, 17, 24, 55, 13, 13, 14, 14, 30, 14, 14, 11, 24, 12, 30, 14, 14, 12))
setRowHeights(wb, "Codes", 1, 30)
# description: at most about 5 lines, so the rows stay readable (the full text is in the cell)
lines <- pmin(5, pmax(ceiling(nchar(d$description) / 58), ceiling(nchar(ifelse(is.na(d$unsure), "", d$unsure)) / 30),
                      ceiling(nchar(d$tag) / 24), 1))
setRowHeights(wb, "Codes", i, 13.5 * lines + 3)
freezePane(wb, "Codes", firstActiveRow = 2, firstActiveCol = 5)
conditionalFormatting(wb, "Codes", cols = 8:10, rows = i, rule = '$J2<>""', style = createStyle(bgFill = "#FCE4D6"))
conditionalFormatting(wb, "Codes", cols = 13:14, rows = i, rule = '$N2<>""', style = createStyle(bgFill = "#FCE4D6"))

# --- Read me (the lists for the drop-downs are here too)
R <- "Read me"
writeData(wb, R, "Themes for the milestones: codes to check", startRow = 1); addStyle(wb, R, title, 1, 1)
txt <- c("Every milestone has a proposed main theme and, for some, a second one. They were coded by Claude from the tag lines and descriptions, and need your judgment.",
  "On the sheet Codes, fill in only the YELLOW columns, and only where you disagree. A blank means you accept the proposal.",
  "your_second: choose (none) to remove a proposed second theme.",
  "Orange cells are the ones I was least sure of; the column 'unsure' says why. Filter on it to do those first.",
  "your_region: only needed where the region is orange (no location in the database, so it is proposed from where the author lived).",
  "The final_ columns and the sheet Tally update themselves. Please don't sort or edit the final_ columns.",
  "Epochs are those of define_epochs(). Milestones before 1500 are counted in the first epoch, and those from 2000 on in the last.")
writeData(wb, R, txt, startRow = 3)
writeData(wb, R, "The six themes", startRow = 12); addStyle(wb, R, bold, 12, 1)
writeData(wb, R, themes, startRow = 13, headerStyle = head)
writeData(wb, R, "Example of a correction (not a real row)", startRow = 22); addStyle(wb, R, bold, 22, 1)
writeData(wb, R, data.frame(tag = "Some milestone", theme_proposed = "Dissemination", second_proposed = "Forms",
  your_theme = "Forms", your_second = "(none)", your_comment = "Why, if it helps"), startRow = 23, headerStyle = head)
addStyle(wb, R, input, 24, 4:6)
writeData(wb, R, "Lists used by the drop-downs", startRow = 27); addStyle(wb, R, bold, 27, 1)
writeData(wb, R, c(themes$Theme, "(none)"), startRow = 28); writeData(wb, R, regions, startRow = 28, startCol = 2)
setColWidths(wb, R, 1:6, c(20, 44, 74, 16, 16, 26))
dataValidation(wb, "Codes", 11, i, "list", value = "'Read me'!$A$28:$A$33")
dataValidation(wb, "Codes", 12, i, "list", value = "'Read me'!$A$28:$A$34")
dataValidation(wb, "Codes", 15, i, "list", value = "'Read me'!$B$28:$B$30")

# --- Tally: counts from the final_ columns
rng <- function(col) sprintf("Codes!$%s$2:$%s$%d", col, col, last)
tally <- function(row, label, items, col, by, bycol) {
  k <- length(by); L <- LETTERS
  writeData(wb, "Tally", label, startRow = row); addStyle(wb, "Tally", bold, row, 1)
  writeData(wb, "Tally", t(c("", by, "Total")), startRow = row + 1, colNames = FALSE)
  addStyle(wb, "Tally", head, row + 1, seq_len(k + 2))
  r <- row + 1 + seq_along(items)
  writeData(wb, "Tally", items, startRow = r[1])
  for (j in seq_len(k)) writeFormula(wb, "Tally", startRow = r[1], startCol = j + 1,
    x = sprintf("COUNTIFS(%s,$A%d,%s,%s$%d)", rng(col), r, rng(bycol), L[j + 1], row + 1))
  writeFormula(wb, "Tally", sprintf("SUM(B%d:%s%d)", r, L[k + 1], r), startRow = r[1], startCol = k + 2)
  e <- max(r) + 1
  writeData(wb, "Tally", "Total", startRow = e)
  for (j in seq_len(k + 1)) writeFormula(wb, "Tally", sprintf("SUM(%s%d:%s%d)", L[j + 1], r[1], L[j + 1], e - 1),
                                         startRow = e, startCol = j + 1)
  addStyle(wb, "Tally", bold, e, seq_len(k + 2), stack = TRUE)
  e
}
writeData(wb, "Tally", "Counts from the final codes", startRow = 1); addStyle(wb, "Tally", title, 1, 1)
writeData(wb, "Tally", c("Main themes you changed", "Second themes you changed", "Regions you changed"), startRow = 3)
writeFormula(wb, "Tally", sprintf("COUNTA(%s)", rng(c("K", "L", "O"))), startRow = 3, startCol = 2)
e <- tally(8, "Main theme by epoch", themes$Theme, "Q", epochs, "C")
e <- tally(e + 3, "Second theme by main theme", themes$Theme, "R", themes$Theme, "Q")
e <- tally(e + 3, "Main theme by region (no region left out)", themes$Theme, "Q", regions, "S")
setColWidths(wb, "Tally", 1:10, c(28, rep(15, 9)))

# printing
pageSetup(wb, "Codes", orientation = "landscape", fitToWidth = TRUE, fitToHeight = FALSE, printTitleRows = 1)
activeSheet(wb) <- "Codes"
saveWorkbook(wb, file)
cat("Wrote", file, "\n")
