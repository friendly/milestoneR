# milestone-themes.xlsx (with MF's corrections) -> themes.csv, one row per milestone:
# mid, slug, theme, theme2, region, and whether each was changed or proposed.
# The rules are applied here again rather than trusting the workbook's cached formulas.
# Run from the package root, with the workbook closed.
library(openxlsx)
dir <- "dev/categories-themes"
d <- read.xlsx(file.path(dir, "milestone-themes.xlsx"), sheet = "Codes", na.strings = "")
p <- read.csv(file.path(dir, "themes-proposed.csv"), encoding = "UTF-8", na.strings = "")
themes <- c("Forms", "Content", "Technology", "Theory", "Standards", "Dissemination")
d <- d[match(p$mid, d$mid), ]
stopifnot(!anyNA(d$mid), nrow(d) == 297)

theme <- ifelse(is.na(d$your_theme), p$theme_proposed, d$your_theme)
theme2 <- ifelse(is.na(d$your_second), p$second_proposed, d$your_second)
theme2[theme2 %in% "(none)"] <- NA
# A corrected main theme may now be the same as the proposed second one: then drop the second
theme2[theme2 %in% themes & theme2 == theme] <- NA
base <- ifelse(is.na(p$region), p$region_proposed, p$region)
region <- ifelse(is.na(d$your_region), base, d$your_region)
stopifnot(theme %in% themes, theme2 %in% c(themes, NA),
          region %in% c("Europe", "N. America", "Other", NA))

out <- data.frame(mid = p$mid, slug = p$slug, theme, theme2, region,
  theme_source = ifelse(is.na(d$your_theme), "proposed", "MF"),
  region_source = ifelse(!is.na(d$your_region), "MF",
                  ifelse(!is.na(p$region), "location", ifelse(is.na(region), NA, "author"))),
  comment = d$your_comment)
write.csv(out, file.path(dir, "themes.csv"), row.names = FALSE, na = "", fileEncoding = "UTF-8")
cat(sum(out$theme_source == "MF"), "main themes corrected;",
    sum(!is.na(d$your_second)), "second;", sum(!is.na(d$your_region)), "regions\n")
print(addmargins(table(out$theme)))
