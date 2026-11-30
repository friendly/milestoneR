# Dot plot of milestones over time, classified by subject and by aspect
# Each milestone is a large, jittered, semi-transparent dot, coloured by the level of
# subject (top panel) or aspect (bottom panel). Epoch boundaries are shown as in the
# density plots in vignette("visualizing-milestones").

library(milestoneR)

ms <- milestone()
ep <- define_epochs()

# one row per milestone x subject (or aspect), with its date; items from 1500 on
by_class <- function(link, var, levels) {
  d <- merge(link[, c("mid", var)], ms[, c("mid", "date_from_numeric")], by = "mid")
  d <- subset(d, date_from_numeric >= 1500)
  d[[var]] <- factor(d[[var]], levels = levels)
  d
}

subj <- by_class(milestone2subject(), "subject",
                 c("Physical", "Mathematical", "Human", "Other"))
asp  <- by_class(milestone2aspect(), "aspect",
                 c("Cartography", "Statistics & Graphics", "Technology", "Other"))

dotplot_class <- function(d, var, cols, main, jitter = 0.3, cex = 1.8, seed = 1234) {
  set.seed(seed)
  f <- d[[var]]
  y <- as.integer(f) + runif(nrow(d), -jitter, jitter)
  n <- table(f)
  plot(d$date_from_numeric, y, type = "n", xlim = c(1500, 2010),
       ylim = c(0.5, nlevels(f) + 0.5), yaxt = "n",
       xlab = "Year", ylab = "")
  title(main, line = 3)
  bounds <- epoch_boundaries(ep)
  abline(v = bounds[-c(1, length(bounds))], col = "grey60", lty = 2)
  abline(h = seq_len(nlevels(f) - 1) + 0.5, col = "grey85")
  axis(2, at = seq_len(nlevels(f)), las = 1, cex.axis = 0.85,
       labels = sprintf("%s\n(n = %d)", levels(f), n))
  # epoch labels, centred in each period, just above the top of the plot box
  labels <- vapply(strwrap(ep$label, width = 8, simplify = FALSE),
                   paste, character(1), collapse = "\n")
  text(ep$midpoint, par("usr")[4], labels, pos = 3, offset = 0.25,
       cex = 0.65, xpd = TRUE)
  points(d$date_from_numeric, y, pch = 21, cex = cex,
         bg = adjustcolor(cols[as.integer(f)], alpha.f = 0.6),
         col = adjustcolor(cols[as.integer(f)], alpha.f = 0.9))
}

cols <- palette.colors(9, "Okabe-Ito")[c(6, 7, 4, 9)]   # blue, vermillion, green, grey

op <- par(mfrow = c(2, 1), mar = c(4, 10, 4.5, 1))
dotplot_class(subj, "subject", cols, "Milestones by subject")
dotplot_class(asp,  "aspect",  cols, "Milestones by aspect")
par(op)
