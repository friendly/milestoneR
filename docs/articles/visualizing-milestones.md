# Visualizing Milestones

## Introduction

Once the Milestones Project is cast as a database, its history becomes
*data*, and the history of data visualization can itself be studied with
the tools of data visualization. Friendly (2005) called this
**statistical historiography**, and gave two simple examples: the
distribution of milestone items over time (Fig. 5 of that paper), and
the same distribution compared between Europe and North America (Fig.
6).

Those figures were drawn in SAS in 2004 from an earlier, smaller version
of the database. This vignette reproduces them in R from the data in
`milestoneR`. That also tests the package: are the dates, locations and
epochs available in a form that makes this easy, and do we see the same
features in the larger, current database?

``` r

library(milestoneR)
ms <- milestone()
ep <- define_epochs()
ep
#> Milestone Epochs
#> Number of epochs: 8
#> Time range: 1500 to 2000
#> 
#>  1 1500-1600: Early maps & diagrams
#>  2 1600-1700: Measurement & theory
#>  3 1700-1800: New graphic forms
#>  4 1800-1850: Modern age
#>  5 1850-1900: Golden Age
#>  6 1900-1950: Dark age
#>  7 1950-1975: Re-birth
#>  8 1975-2000: Hi-Dim Vis
```

The default epochs from
[`define_epochs()`](https://friendly.github.io/milestoneR/reference/epochs.md)
are the periods used in the paper, with boundaries at 1600, 1700, 1800,
1850, 1900, 1950 and 1975.

A small helper draws the epoch boundaries and labels on a plot. Labels
are placed at alternating heights so that those for the short recent
epochs don’t overlap.

``` r

add_epochs <- function(epochs, ytop, col = "red", cex = 0.7) {
  bounds <- epoch_boundaries(epochs)
  abline(v = bounds[-c(1, length(bounds))], col = col, lty = 2)
  y <- ytop * rep(c(0.93, 0.81), length.out = nrow(epochs))
  labels <- vapply(strwrap(epochs$label, width = 12, simplify = FALSE),
                   paste, character(1), collapse = "\n")
  text(epochs$midpoint, y, labels, cex = cex)
}
```

## The time course of developments

Here we use `date_from_numeric`, the start date of each milestone, and
keep the items from 1500 on, as in the paper. (The earliest items, back
to 11710 BC, would stretch the scale and say little about trends.)

``` r

yr <- ms$date_from_numeric
yr <- yr[yr >= 1500]
length(yr)
#> [1] 279
summary(yr)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max. 
#>    1500    1797    1874    1852    1938    2009
```

A kernel density estimate shows the distribution of these dates, and a
rug plot the individual items. The choice of bandwidth matters: R’s
default, [`bw.nrd0()`](https://rdrr.io/r/stats/bandwidth.html), is
designed for roughly normal data and oversmooths this strongly
multimodal distribution. The Sheather–Jones bandwidth (`bw = "SJ"`)
chosen from the data comes much closer to the paper’s figure.

``` r

c(nrd0 = bw.nrd0(yr), SJ = bw.SJ(yr))
#>     nrd0       SJ 
#> 30.70690 15.29145
```

``` r

d_sj   <- density(yr, bw = "SJ",   from = 1500, to = max(yr))
d_nrd0 <- density(yr, bw = "nrd0", from = 1500, to = max(yr))
ytop <- 1.3 * max(d_sj$y)

plot(d_sj, lwd = 2, ylim = c(0, ytop), xlab = "Year",
     main = "Milestones: Time course of developments")
lines(d_nrd0, col = "grey50", lty = 3, lwd = 2)
rug(yr)
add_epochs(ep, ytop)
legend("left", lwd = 2, lty = c(1, 3), col = c("black", "grey50"), bty = "n",
       legend = sprintf("bw = %s (%.0f yrs)", c("SJ", "nrd0"), c(d_sj$bw, d_nrd0$bw)))
```

![The distribution of milestone items over time, shown by a rug plot and
density estimates (cf. Friendly, 2005, Fig.
5).](visualizing-milestones_files/figure-html/fig5-1.png)

The distribution of milestone items over time, shown by a rug plot and
density estimates (cf. Friendly, 2005, Fig. 5).

With the SJ bandwidth, the features described in the paper are all
there:

- a slow growth through the 1600s and 1700s,
- a steep rise from about 1800 to a peak around 1880, in the “Golden
  Age” of statistical graphics (Friendly, 2008),
- a decline through the “modern dark ages” to a trough around 1945, and
- then a steep rise to the present.

The default bandwidth all but erases the dip in the dark ages, the main
feature this plot was meant to show.

The drop at the right edge is partly an artifact: there are few items
after 2000, and a kernel density estimate is biased downward near the
end of the data.

### Counts by epoch

The same trend can be shown as counts of milestones in each epoch.
Because the epochs differ in length, the rate (milestones per decade) is
the fairer comparison.

``` r

ms$epoch <- factor(get_epoch(ms$date_from_numeric, ep), levels = ep$label)
counts <- table(ms$epoch)
per_decade <- counts / ((ep$end - ep$start) / 10)
data.frame(n = as.vector(counts), per_decade = round(as.vector(per_decade), 1),
           row.names = names(counts))
#>                        n per_decade
#> Early maps & diagrams 11        1.1
#> Measurement & theory  27        2.7
#> New graphic forms     34        3.4
#> Modern age            38        7.6
#> Golden Age            59       11.8
#> Dark age              43        8.6
#> Re-birth              22        8.8
#> Hi-Dim Vis            40       16.0
```

The default epochs end in 2000, so the 5 milestones after that are not
counted here. Use `define_epochs(extend = "after")` to add a “Digital
Age” epoch.

``` r

op <- par(mar = c(4, 10, 1, 1))
barplot(rev(per_decade), horiz = TRUE, las = 1, cex.names = 0.8,
        xlab = "Milestones per decade", col = "lightblue")
```

![Milestones per decade in each
epoch.](visualizing-milestones_files/figure-html/epoch-barplot-1.png)

Milestones per decade in each epoch.

``` r

par(op)
```

## Places of development

The paper’s second figure compared the trends in Europe and North
America. The `milestone` table has no country or region field, but its
`location` field usually ends with a country, such as `"Paris, France"`
or `"Bell Labs, USA"`. We take the last comma-separated part as the
country and classify it by region.

``` r

country <- trimws(sub(".*,", "", gsub("[()]", "", ms$location)))
europe <- c("UK", "England", "Scotland", "Ireland", "London", "France", "Germany",
            "Italy", "Netherlands", "Belgium", "Austria", "Switzerland", "Spain",
            "Russia", "Denmark", "Sweden", "Hungary", "Greece", "Rhone Valley", "Europe")
n_america <- c("USA", "Canada", "Iowa", "American Statistical Association",
               "North America")
ms$region <- ifelse(country %in% europe, "Europe",
                    ifelse(country %in% n_america, "N. America", NA))
table(ms$region, useNA = "ifany")
#> 
#>     Europe N. America       <NA> 
#>        196         91          9
```

The few remaining items are from elsewhere (China, Egypt, Israel, Libya,
Turkey), and one has no location:

``` r

table(country[is.na(ms$region)], useNA = "ifany")
#> 
#>  China  Egypt Israel  Libya Turkey   <NA> 
#>      1      1      1      1      4      1
```

We estimate a density for each region separately, again with the SJ
bandwidth, for the items from 1500 on.

``` r

m <- subset(ms, date_from_numeric >= 1500 & !is.na(region))
by_region <- split(m$date_from_numeric, m$region)
lengths(by_region)
#>     Europe N. America 
#>        186         91
dens <- lapply(by_region, density, bw = "SJ", from = 1500, to = max(m$date_from_numeric))
sapply(dens, `[[`, "bw")
#>     Europe N. America 
#>  21.519636   6.756061
```

``` r

cols <- c("Europe" = "blue", "N. America" = "red")
ytop <- 1.3 * max(sapply(dens, function(d) max(d$y)))

plot(NULL, xlim = range(m$date_from_numeric), ylim = c(0, ytop),
     xlab = "Year", ylab = "Density", main = "Milestones: Places of development")
add_epochs(ep, ytop, col = "darkgreen")
for (r in names(dens)) {
  lines(dens[[r]], col = cols[r], lwd = 2)
  rug(by_region[[r]], col = cols[r], line = if (r == "Europe") 0 else -0.6)
}
legend("left", lwd = 2, col = cols, bty = "n",
       legend = sprintf("%s (n = %d)", names(by_region), lengths(by_region)))
```

![The distribution of milestone items over time, comparing Europe and
North America (cf. Friendly, 2005, Fig.
6).](visualizing-milestones_files/figure-html/fig6-1.png)

The distribution of milestone items over time, comparing Europe and
North America (cf. Friendly, 2005, Fig. 6).

This reproduces the paper’s figure closely, including its main point:

- Developments in Europe rise steadily to a peak in the Golden Age, then
  decline.
- North America has almost nothing before 1850, apart from two items:
  Jean Talon’s census of New France in 1666, and Valentine Seaman’s maps
  of yellow fever in New York in 1798, the small bumps in the red curve.
- That rise in North America comes in three waves: around 1870, around
  1920, when graphical methods were popularized in textbooks and applied
  widely, and a large peak after 1950.

The paper had $`n = 131`$ items for Europe and $`n = 76`$ for North
America. The current database has more for both, but the shapes of the
curves are essentially unchanged.

Each curve here is a density, with area 1, so it shows *when* each
region’s milestones occurred, not how many there were. To compare
numbers, scale each density by its $`n`$, to give the expected number of
milestones per year:

``` r

ytop <- 1.3 * max(mapply(function(d, n) max(d$y) * n, dens, lengths(by_region)))
plot(NULL, xlim = range(m$date_from_numeric), ylim = c(0, ytop),
     xlab = "Year", ylab = "Milestones per year", main = "Milestones: Places of development")
add_epochs(ep, ytop, col = "darkgreen")
for (r in names(dens)) {
  lines(dens[[r]]$x, dens[[r]]$y * length(by_region[[r]]), col = cols[r], lwd = 2)
}
legend("left", lwd = 2, col = cols, bty = "n", legend = names(by_region))
```

![Densities scaled by sample size: expected milestones per year in each
region.](visualizing-milestones_files/figure-html/fig6-counts-1.png)

Densities scaled by sample size: expected milestones per year in each
region.

On this scale, Europe produced far more milestones than North America up
to about 1900. North America overtook it in the first decade of the 20th
century and has led since.

## Subjects and aspects over time

Each milestone is also classified by its **subject** (Physical,
Mathematical, Human or Other) and by its **aspect** (Cartography,
Statistics & Graphics, Technology or Other), in the tables
[`milestone2subject()`](https://friendly.github.io/milestoneR/reference/milestone2subject.md)
and
[`milestone2aspect()`](https://friendly.github.io/milestoneR/reference/milestone2aspect.md).
A dot plot shows how these change over time. Each milestone is a dot,
colored by its subject or aspect and jittered vertically within its row
so that items close in time can be seen.

(The code for this plot is also in the file
`vignettes/R/subject-aspect-dotplot.R` in the package sources.)

``` r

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

dotplot_class <- function(d, var, cols, main, jitter = 0.3, cex = 1.7, seed = 1234) {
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
         bg = adjustcolor(cols[as.integer(f)], alpha.f = 0.4),
         col = adjustcolor(cols[as.integer(f)], alpha.f = 0.9))
}

cols <- palette.colors(9, "Okabe-Ito")[c(6, 7, 4, 9)]   # blue, vermillion, green, grey

op <- par(mfrow = c(2, 1), mar = c(4, 10, 4.5, 1))
dotplot_class(subj, "subject", cols, "Milestones by subject")
dotplot_class(asp,  "aspect",  cols, "Milestones by aspect")
```

![Milestones from 1500 on, by subject (top) and aspect (bottom). Dashed
lines mark the
epochs.](visualizing-milestones_files/figure-html/subject-aspect-1.png)

Milestones from 1500 on, by subject (top) and aspect (bottom). Dashed
lines mark the epochs.

``` r

par(op)
```

Some trends stand out that the overall density hides:

- **Physical** milestones (e.g. in astronomy, geology, meteorology)
  almost disappear after about 1900, while **Mathematical** ones
  dominate the modern period, especially after 1960.
- **Human** milestones, about population, health, crime and the like,
  begin in the mid-1700s and are densest from about 1820 to 1930, the
  era of moral and social statistics.
- **Cartography** is concentrated from 1750 to 1900, the period of
  thematic mapping.
- **Statistics & Graphics** accounts for most milestones and follows the
  overall trend.

## Notes

- The region classification above is ad hoc. A cleaned `country` field
  (or region) in the milestone data would make this sort of analysis
  easier, and could be added to the YAML source files (see
  [`export_milestones_yaml()`](https://friendly.github.io/milestoneR/reference/export_milestones_yaml.md)).
- Dates are only the start dates, `date_from_numeric`. Some milestones
  span a range of years (`date_to_numeric`), and some early dates are
  approximate.

## References

Friendly, M. (2005). Milestones in the history of data visualization: A
case study in statistical historiography. In C. Weihs & W. Gaul (Eds.),
*Classification: The Ubiquitous Challenge* (pp. 34–52). Springer.
[doi:10.1007/3-540-28084-7_4](https://doi.org/10.1007/3-540-28084-7_4).
[PDF](https://friendly.github.io/papers/gfkl.pdf)

Friendly, M. (2008). The Golden Age of statistical graphics.
*Statistical Science*, 23(4), 502–535.
[doi:10.1214/08-STS268](https://doi.org/10.1214/08-STS268).
[PDF](https://friendly.github.io/papers/golden-STS268.pdf)

Friendly, M. (2017). Visions of the past, present and future of data
visualization: Graphical successes from the Golden Age. Talk, Rostock
Retreat, June 2017.
[Slides](https://friendly.github.io/papers/Rostock-2x2.pdf)

Friendly, M. & Wainer, H. (2021). *A History of Data Visualization and
Graphic Communication*. Harvard University Press.
[doi:10.4159/9780674259034](https://doi.org/10.4159/9780674259034)
