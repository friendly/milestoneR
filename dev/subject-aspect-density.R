# subject-aspect-density.R -- alternatives to the dot plot of milestones by subject and
# aspect in vignette("visualizing-milestones") (vignettes/R/subject-aspect-dotplot.R).
#
# The dot plot shows every milestone, but the eye has to judge density from overplotted,
# jittered dots. These versions show the distribution over time more directly:
#
#   1. raincloud  ggdist: a density "cloud" (half-eye) above a dot strip ("rain") for each
#                 class. Cloud heights are scaled by n, so a larger class has a larger cloud.
#   2. dots       ggdist: a binned dotplot (one dot per milestone, stacked), one row per
#                 class. Counts are read directly; no jitter, no smoothing.
#   3. lines      densities scaled by n, overlaid in one panel: expected milestones per year
#                 in each class, as in the "fig6-counts" plot of the vignette. Not trimmed
#                 to each class's dates, so the curves can be compared at every year.
#   4. share      conditional density: the share of each class over time (stacked to 1).
#
# Each figure has two panels, subject (top) and aspect (bottom). Milestones from 1500 on.
# Densities use the SJ bandwidth, as in the vignette, with boundary correction at 1500 and
# 2010 (ggdist::density_bounded()), so they don't fall off at the ends.
#
# Run from the package root. Writes PNGs to dev/subject-aspect-density/.

library(milestoneR)
library(ggplot2)
library(ggdist)
library(patchwork)

out_dir <- file.path("dev", "subject-aspect-density")
dir.create(out_dir, showWarnings = FALSE)

ms <- milestone()
ep <- define_epochs()
bounds <- epoch_boundaries(ep)
xlim <- c(1500, 2010)

# one row per milestone, with its class and date (duplicate link rows dropped)
by_class <- function(link, var, levels) {
  link <- link[!duplicated(link[, c("mid", var)]), c("mid", var)]
  d <- merge(link, ms[, c("mid", "date_from_numeric")], by = "mid")
  d <- subset(d, date_from_numeric >= xlim[1])
  names(d)[names(d) == var] <- "class"
  d$class <- factor(d$class, levels = levels)
  d$year <- d$date_from_numeric
  d
}
subj <- by_class(milestone2subject(), "subject",
                 c("Physical", "Mathematical", "Human", "Other"))
asp  <- by_class(milestone2aspect(), "aspect",
                 c("Cartography", "Statistics & Graphics", "Technology", "Other"))

# colours as in the vignette: Okabe-Ito blue, vermillion, green, grey
cols4 <- unname(palette.colors(9, "Okabe-Ito")[c(6, 7, 4, 9)])

# class labels with n on a second line, e.g. "Physical\n(n = 69)", for the row labels;
# legends use the one-line form (one_line())
with_n <- function(d) {
  n <- table(d$class)
  d$label <- factor(sprintf("%s\n(n = %d)", d$class, n[as.character(d$class)]),
                    levels = sprintf("%s\n(n = %d)", levels(d$class), n))
  d
}
one_line <- function(x) sub("\n", " ", x, fixed = TRUE)
subj <- with_n(subj)
asp  <- with_n(asp)

# Epoch names for the top axis, wrapped by hand so that they fit over their epochs; the
# last two epochs are only 25 years wide
epoch_labels <- c("Early maps\n& diagrams" = "Early maps & diagrams",
                  "Measurement\n& theory"  = "Measurement & theory",
                  "New graphic\nforms"     = "New graphic forms",
                  "Modern\nage"            = "Modern age",
                  "Golden\nAge"            = "Golden Age",
                  "Dark\nage"              = "Dark age",
                  "Re-\nbirth"             = "Re-birth",
                  "Hi-Dim\nVis"            = "Hi-Dim Vis")
epoch_labels <- names(epoch_labels)[match(ep$label, epoch_labels)]
stopifnot(!anyNA(epoch_labels))

# Shared pieces: epoch lines, and epoch names on a secondary (top) axis
epoch_lines <- geom_vline(xintercept = bounds[-c(1, length(bounds))],
                          colour = "grey60", linetype = "dashed", linewidth = 0.3)
x_scale <- scale_x_continuous(
  "Year", limits = xlim, breaks = seq(1500, 2000, by = 50), expand = expansion(0),
  sec.axis = dup_axis(name = NULL, breaks = ep$midpoint,
                      labels = epoch_labels))
base_theme <- theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(),
        panel.grid.major = element_blank(),
        axis.text.x.top = element_text(size = 10.5, lineheight = 0.9, colour = "grey20"),
        axis.text.y = element_text(size = 12, lineheight = 0.95, colour = "grey10"),
        axis.text.x.bottom = element_text(size = 11),
        legend.text = element_text(size = 12),
        plot.title = element_text(face = "bold", size = 15),
        legend.position = "none")

dens <- density_bounded(bandwidth = "SJ", bounds = xlim)
# not trimmed to each class's range of dates, for the plots that compare classes year by year
dens_full <- density_bounded(bandwidth = "SJ", bounds = xlim, trim = FALSE)

save_pair <- function(p1, p2, file, height = 9, title = NULL) {
  p <- p1 / p2
  if (!is.null(title)) p <- p + plot_annotation(title = title)
  ggsave(file.path(out_dir, file), p, width = 10, height = height, dpi = 120, bg = "white")
  message("wrote ", file.path(out_dir, file))
}


# 1. Raincloud -----------------------------------------------------------------------
# thickness = pdf * n, normalized over all classes: cloud area is proportional to n.

raincloud <- function(d, main) {
  ggplot(d, aes(x = year, y = label, fill = class, colour = class)) +
    epoch_lines +
    stat_slab(aes(thickness = after_stat(pdf * n)),
              density = dens, normalize = "all", scale = 0.7,
              alpha = 0.55, colour = NA) +
    stat_dots(side = "bottom", scale = 0.35, binwidth = 3, dotsize = 1.1,
              overflow = "compress", alpha = 0.9) +
    x_scale +
    scale_y_discrete(NULL, limits = rev) +
    scale_fill_manual(values = cols4) +
    scale_colour_manual(values = cols4) +
    labs(title = main) +
    base_theme
}
save_pair(raincloud(subj, "Milestones by subject"),
          raincloud(asp,  "Milestones by aspect"),
          "1-raincloud.png", height = 10)


# 2. Binned dotplot ------------------------------------------------------------------
# one dot per milestone, stacked in 5-year bins

dots <- function(d, main) {
  ggplot(d, aes(x = year, y = label, fill = class, colour = class)) +
    epoch_lines +
    stat_dots(side = "top", binwidth = 5, scale = 0.9, overflow = "compress",
              alpha = 0.8) +
    x_scale +
    scale_y_discrete(NULL, limits = rev) +
    scale_fill_manual(values = cols4) +
    scale_colour_manual(values = cols4) +
    labs(title = main) +
    base_theme
}
save_pair(dots(subj, "Milestones by subject"),
          dots(asp,  "Milestones by aspect"),
          "2-dots.png", height = 10)


# 3. Count-scaled densities, overlaid -------------------------------------------------
# expected milestones per year in each class: density * n, computed with the same
# bounded SJ density

count_density <- function(d) {
  do.call(rbind, lapply(split(d, d$label), function(g) {
    if (nrow(g) < 2) return(NULL)
    k <- dens_full(g$year)
    data.frame(label = g$label[1], class = g$class[1], x = k$x, y = k$y * nrow(g))
  }))
}

lines_plot <- function(d, main) {
  cd <- count_density(d)
  ggplot(cd, aes(x, y, colour = class)) +
    epoch_lines +
    geom_rug(data = d, aes(x = year, y = NULL), sides = "b", alpha = 0.6,
             length = unit(0.02, "npc")) +
    geom_line(linewidth = 1) +
    x_scale +
    scale_y_continuous("Milestones per year", expand = expansion(c(0, 0.05))) +
    scale_colour_manual(NULL, values = cols4, labels = one_line(levels(d$label))) +
    labs(title = main) +
    base_theme +
    theme(panel.grid.major.y = element_line(colour = "grey92"),
          legend.position = "inside", legend.position.inside = c(0.02, 0.98),
          legend.justification = c(0, 1),
          legend.background = element_rect(fill = alpha("white", 0.85), colour = NA))
}
save_pair(lines_plot(subj, "Milestones by subject"),
          lines_plot(asp,  "Milestones by aspect"),
          "3-lines.png", height = 8)


# 4. Share of each class over time ---------------------------------------------------
# count-scaled densities, stacked and divided by their sum at each year

share_plot <- function(d, main) {
  cd <- count_density(d)
  # put all classes on a common grid of years
  grid <- seq(xlim[1], max(d$year), by = 1)
  cd <- do.call(rbind, lapply(split(cd, cd$label), function(g)
    data.frame(label = g$label[1], class = g$class[1], x = grid,
               y = approx(g$x, g$y, grid, rule = 1)$y)))
  cd$y[is.na(cd$y)] <- 0
  cd$share <- cd$y / ave(cd$y, cd$x, FUN = sum)
  cd$label <- factor(cd$label, levels = rev(levels(d$label)))
  ggplot(cd, aes(x, share, fill = class)) +
    geom_area(aes(group = label), position = "stack", alpha = 0.75,
              colour = "white", linewidth = 0.2) +
    epoch_lines +
    geom_rug(data = d, aes(x = year, y = NULL, colour = class), inherit.aes = FALSE,
             sides = "b", alpha = 0.6, length = unit(0.02, "npc")) +
    x_scale +
    scale_y_continuous("Share of milestones", labels = scales::percent,
                       expand = expansion(0)) +
    scale_fill_manual(values = cols4, labels = one_line(levels(d$label)), name = NULL) +
    scale_colour_manual(values = cols4, guide = "none") +
    labs(title = main) +
    base_theme + theme(legend.position = "bottom")
}
save_pair(share_plot(subj, "Milestones by subject"),
          share_plot(asp,  "Milestones by aspect"),
          "4-share.png", height = 8)


# 5. Bandwidth: one per class vs. one common bandwidth --------------------------------
# The SJ bandwidth chosen for each class separately ranges from about 10 to 42 years.
# Here each class's density * n is drawn twice: with its own SJ bandwidth, and with one
# common bandwidth, the SJ bandwidth of all milestones from 1500 on taken together.

bw_common <- bw.SJ(subj$year)
bw_class <- function(d) sapply(split(d$year, d$class), bw.SJ)
message(sprintf("common SJ bandwidth: %.1f years", bw_common))
print(round(bw_class(subj), 1))
print(round(bw_class(asp), 1))

dens_common <- density_bounded(bandwidth = bw_common, bounds = xlim, trim = FALSE)

count_density_bw <- function(d, dens_fun, which) {
  do.call(rbind, lapply(split(d, d$label), function(g) {
    k <- dens_fun(g$year)
    data.frame(label = g$label[1], class = g$class[1], x = k$x, y = k$y * nrow(g),
               bw = which)
  }))
}

# (a) small multiples: one panel per class, both curves, so the effect is read directly
bw_compare <- function(d, main) {
  bws <- bw_class(d)
  cd <- rbind(count_density_bw(d, dens_full, "own SJ bandwidth"),
              count_density_bw(d, dens_common, "common bandwidth"))
  cd$bw <- factor(cd$bw, levels = c("own SJ bandwidth", "common bandwidth"))
  strip <- setNames(sprintf("%s (n = %d): own bw = %.0f yrs", levels(d$class),
                            as.vector(table(d$class)), bws),
                    levels(d$label))
  ggplot(cd, aes(x, y, colour = class, linetype = bw)) +
    epoch_lines +
    geom_rug(data = d, aes(x = year, y = NULL, linetype = NULL), sides = "b",
             alpha = 0.6, length = unit(0.04, "npc")) +
    geom_line(linewidth = 0.9) +
    facet_wrap(~ label, ncol = 1, scales = "free_y",
               labeller = as_labeller(strip)) +
    x_scale +
    scale_y_continuous("Milestones per year", expand = expansion(c(0, 0.08))) +
    scale_colour_manual(values = cols4, guide = "none") +
    scale_linetype_manual(NULL, values = c("solid", "22")) +
    labs(title = main) +
    base_theme +
    theme(legend.position = "top", strip.text = element_text(hjust = 0, size = 12),
          panel.grid.major.y = element_line(colour = "grey92"))
}
p_s <- bw_compare(subj, "By subject")
p_a <- bw_compare(asp,  "By aspect")
ggsave(file.path(out_dir, "5-bandwidth-classes.png"),
       (p_s | p_a) + plot_annotation(
         title = sprintf("Each class's own SJ bandwidth vs. one common bandwidth (%.0f years)",
                         bw_common),
         theme = theme(plot.title = element_text(face = "bold", size = 15))),
       width = 16, height = 10, dpi = 110, bg = "white")
message("wrote ", file.path(out_dir, "5-bandwidth-classes.png"))

# (b) the overlaid lines plot (as figure 3) with the common bandwidth, beside the
# per-class version, to see how the comparison between classes changes
lines_bw <- function(d, dens_fun, main) {
  cd <- count_density_bw(d, dens_fun, "")
  ggplot(cd, aes(x, y, colour = class)) +
    epoch_lines +
    geom_line(linewidth = 1) +
    x_scale +
    scale_y_continuous("Milestones per year", expand = expansion(c(0, 0.05))) +
    scale_colour_manual(NULL, values = cols4, labels = one_line(levels(d$label))) +
    labs(title = main) +
    base_theme +
    theme(panel.grid.major.y = element_line(colour = "grey92"),
          legend.position = "inside", legend.position.inside = c(0.02, 0.98),
          legend.justification = c(0, 1), legend.text = element_text(size = 10),
          legend.background = element_rect(fill = alpha("white", 0.85), colour = NA))
}
common_lab <- sprintf("common bandwidth (%.0f yrs)", bw_common)
ggsave(file.path(out_dir, "6-bandwidth-lines.png"),
       (lines_bw(subj, dens_full,   "Subject: own SJ bandwidth per class") |
        lines_bw(subj, dens_common, paste("Subject:", common_lab))) /
       (lines_bw(asp,  dens_full,   "Aspect: own SJ bandwidth per class") |
        lines_bw(asp,  dens_common, paste("Aspect:", common_lab))) &
         theme(plot.title = element_text(size = 13)),
       width = 16, height = 9, dpi = 110, bg = "white")
message("wrote ", file.path(out_dir, "6-bandwidth-lines.png"))
