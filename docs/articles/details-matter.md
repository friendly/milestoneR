# Visualizing History: Details Matter

## Introduction

The same data, shown in different ways, can tell noticeably different
stories. This is as true of the history of data visualization as of
anything else. Here we take one simple question about the Milestones
data, and look at it with several kinds of display and several choices
of method, to see what each shows, what it hides, and how much the
picture depends on details that are easy to pass over.

This is one concrete example of a more general question of *statistical
historiography*, the use of statistical and graphical methods to study
history itself (Friendly, 2005): **how should a history be visualized?**
The question is an old one.

In *Cartographies of Time*, Rosenberg & Grafton (2010) trace the ways
that Western scholars have drawn historical time, from the parallel
columns of Eusebius’s *Chronicle* in the 4th century, which set the
dates of different kingdoms side by side, through genealogical trees,
“streams of time” and elaborate allegorical charts. One of their main
points is that the timeline we now take for granted, a single line with
time on a uniform scale, is a fairly recent invention, of the mid 18th
century.

Two of the works they describe are themselves milestones: Jacques
Barbeu-Dubourg’s annotated timeline of history (1753), on a scroll 54
feet long, and Joseph Priestley’s *Chart of Biography* (1765), which
showed the lives of some 2000 people as lines on a common scale of years
(see `print_milestone(c(66, 71))`). Rosenberg & Grafton show that each
new form made some patterns of history easy to see and hid others: the
form of the chart shaped the story it told.

The same holds for the statistical displays used here. The “history” is
now the set of milestones itself, and the choices are statistical ones:
whether to show every item or a smooth summary, how much to smooth, how
to scale the curves for groups of different sizes, and what to do at the
ends of the record. None of these is neutral.

The specific question here is: **how did the kinds of milestones change
over time?** Each milestone is classified by its *subject* (Physical,
Mathematical, Human, Other) and by its *aspect* (Cartography, Statistics
& Graphics, Technology, Other).
[`vignette("visualizing-milestones")`](https://friendly.github.io/milestoneR/articles/visualizing-milestones.md)
shows them in a dot plot, and describes some trends: Physical milestones
almost disappear after about 1900, Human ones peak in the 19th century,
and so on. Can we see these trends, and how sure can we be of them?

This vignette also reflects the design of
[`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md),
a function written so that these alternatives are easy to try: changing
`type` shows the same data as dots, binned dots, densities, overlaid
curves, shares or a raincloud, and arguments such as `scale`, `bw` and
`bw_by` change the choices of method. It is built in layers:
[`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md)
gives the data,
[`milestone_density()`](https://friendly.github.io/milestoneR/reference/milestone_density.md)
the densities, and
[`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md)
draws them as a ggplot, which can be changed further with `+`.

Part of that design was how to add the supplementary information that
makes such plots readable, and that is easy to leave out:

- **Epochs.** The periods of the history of data visualization
  ([`define_epochs()`](https://friendly.github.io/milestoneR/reference/epochs.md))
  are marked by dashed lines, with their names along the top. The names
  are wrapped to fit, and the names of the shortest epochs are drawn
  smaller
  ([`geom_epochs()`](https://friendly.github.io/milestoneR/reference/geom_epochs.md),
  which can be added to any ggplot of years).
- **Sizes of groups.** The row labels and legends give the number of
  milestones in each group, e.g. “Physical (n = 69)”, since so much
  depends on it.
- **The data under a summary.** A rug shows the date of each milestone
  under a density or a share plot.
- **The choices made.** When several bandwidths are compared, the legend
  gives each in years (e.g. “SJ, common: 15 years”); a share plot is
  faded where it rests on few milestones, with a caption saying so.
- **Consistent colours.** Each group keeps the same colour in every
  display, with “Other” always in grey.

``` r

library(milestoneR)
library(ggplot2)
library(patchwork)
```

## The data

[`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md)
gives the date of each milestone, with its group, from the `subject` or
`aspect` categories. As in the other vignette, [Visualizing
Milestones](https://friendly.github.io/milestoneR/articles/visualizing-milestones.md),
we use the milestones from 1500 on; before then there are few.

``` r

subj <- milestone_dates(by = "subject")
asp  <- milestone_dates(by = "aspect")
head(subj)
#>   mid year    group
#> 1  18 1533 Physical
#> 2  19 1545 Physical
#> 3  21 1556 Physical
#> 4  24 1570 Physical
#> 5  25 1572 Physical
#> 6  28 1603 Physical
table(subj$group)
#> 
#>     Physical Mathematical        Human        Other 
#>           69          125           59           26
table(asp$group)
#> 
#>           Cartography Statistics & Graphics            Technology 
#>                    37                   186                    45 
#>                 Other 
#>                    11
```

The groups differ a lot in size: there are 186 milestones in Statistics
& Graphics, but only 11 in the aspect Other. This matters for most of
what follows.

## Showing every milestone

The most direct display shows every milestone as a dot, in a row for
each group. Dots at nearly the same date overlap, so they are
*jittered*: moved up or down a little, at random.

``` r

plot_milestone(subj, type = "dots")
```

![](details-matter_files/figure-html/dots-1.png)

Every milestone is there, but judging *where they are dense* from a
cloud of overlapping dots is hard, and the jitter adds a pattern that is
not in the data. Another way is to **stack** the dots in bins of a few
years, as in a histogram:

``` r

plot_milestone(subj, type = "binned") / plot_milestone(asp, type = "binned")
```

![](details-matter_files/figure-html/binned-1.png)

Now the counts can be read directly: there is no jitter and no
smoothing. The clusters stand out: the 1830s and 1870s, the 1910s and
1920s, and the 1970s and 1980s. But the bins are a choice (here 5 years,
`binwidth = 5`), and the stacks in a large group are much taller than in
a small one, so the shape of a small group is hard to see.

## From dots to densities

A *kernel density* is a smoothed histogram: each milestone is replaced
by a small bump, and the bumps are added up.
[`milestone_density()`](https://friendly.github.io/milestoneR/reference/milestone_density.md)
computes these, and
[`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md)
draws them. Two things about a density matter here:

- its **area is 1**, so it shows *when* a group’s milestones happened,
  not *how many* there were, and
- its smoothness depends on the width of the bumps, the **bandwidth**,
  in years.

### Scaling: shape or numbers?

A density can be drawn in three ways (the argument `scale`):

- `"count"`: the density times the number of milestones in the group.
  The curve is then the expected number of milestones per year, so the
  groups can be compared directly.
- `"density"`: the density itself, with area 1. A small group and a
  large one look about the same size.
- `"max"`: each density divided by its own maximum, so each fills its
  row, and only the *shape* can be compared.

``` r

plot_milestone(asp, type = "density", scale = "count",
               title = 'Aspect: scale = "count"') /
  plot_milestone(asp, type = "density", scale = "density",
                 title = 'scale = "density"') /
  plot_milestone(asp, type = "density", scale = "max",
                 title = 'scale = "max"')
```

![](details-matter_files/figure-html/scaling-1.png)

Scaled by count, Statistics & Graphics dominates, and the other aspects
are nearly flat: the plot says, correctly, that most milestones are
about statistics and graphics. Scaled as densities, the picture almost
turns over: the smallest group, Other, with only 11 milestones, now
looks the most prominent, because its few milestones fall in two
periods, and a density of area 1 concentrated in a short time is tall.
Scaled to their maximum, every group fills its row and the shapes come
into view: Cartography rises from about 1750 to a peak around 1835, the
period of thematic mapping, and then declines. Neither plot is wrong;
they answer different questions, and a reader needs to know which one is
being answered.

### Bandwidth: how smooth?

The bandwidth is the most important choice in a density estimate, and
the one most often left at its default. Here are the densities of all
milestones with three bandwidths:

``` r

plot_milestone(bw = c(5, 15, 40))
```

![](details-matter_files/figure-html/bw-all-1.png)

With 5 years the curve follows every cluster of milestones, some of
which are only a few milestones; with 40 years almost everything is
smoothed away, leaving a steady rise to a broad plateau after about
1850. The default, the Sheather–Jones (SJ) bandwidth chosen from the
data, is 15.3 years, close to the middle curve.

**Comparing groups adds a second choice:** one bandwidth for all groups,
or one for each. The SJ bandwidth chosen for each group separately
differs a lot:

``` r

round(attr(milestone_density(subj, bw_by = "group"), "bw"), 1)
#>     Physical Mathematical        Human        Other 
#>         31.8         10.6         26.3         33.8
round(attr(milestone_density(asp, bw_by = "group"), "bw"), 1)
#>           Cartography Statistics & Graphics            Technology 
#>                  28.9                  16.6                  41.9 
#>                 Other 
#>                  24.9
```

So, with its own bandwidth, a group like Technology (42 years) is
smoothed nearly flat, while Mathematical (11 years) looks sharply
peaked, *partly because of the bandwidth*.
[`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md)
uses one common bandwidth by default (`bw_by = "common"`), chosen from
all the milestones together. Here are both, for each aspect:

``` r

plot_milestone(asp, type = "density", scale = "max", bw_by = c("group", "common"))
```

![](details-matter_files/figure-html/bw-compare-1.png)

With the common bandwidth (dashed), Technology is not a smooth rise to a
plateau but a series of bursts, and Cartography and Other have sharper
peaks. Statistics & Graphics hardly changes: its own bandwidth is close
to the common one. The comparison between groups changes too:

``` r

plot_milestone(subj, bw_by = c("group", "common"))
```

![](details-matter_files/figure-html/bw-lines-1.png)

With their own bandwidths, Physical and Human look like two similar,
smooth humps in the 19th century. With the common bandwidth, Human has
two peaks, about 1835 and 1875, the eras of moral statistics and of the
Golden Age of statistical graphics, and passes Physical in between.

The cost of a common bandwidth is noise in the small groups: some of the
wiggles in the aspect Other (11 milestones) rest on one or two
milestones. For comparing groups, the common bandwidth is the fairer
choice, but the small groups should be read with care.

### Boundaries: what happens at the ends?

A kernel density spreads each milestone over a range of years, so near
the ends of the data some of it falls outside, and the density falls
off.
[`milestone_density()`](https://friendly.github.io/milestoneR/reference/milestone_density.md)
corrects for this at the ends of the range of years (here 1500 and
2009), by reflection. Here are both, using
[`milestone_density()`](https://friendly.github.io/milestoneR/reference/milestone_density.md)
directly, with
[`geom_epochs()`](https://friendly.github.io/milestoneR/reference/geom_epochs.md)
to mark the epochs:

``` r

all <- milestone_dates()
corrected <- milestone_density(all)
uncorrected <- milestone_density(all, bounds = NA)
uncorrected <- subset(uncorrected, year >= 1500 & year <= max(all$year))
dens <- rbind(cbind(corrected, boundary = "corrected"),
              cbind(uncorrected, boundary = "not corrected"))

ggplot(dens, aes(year, count, linetype = boundary)) +
  geom_epochs(xlim = range(all$year)) +
  geom_line() +
  geom_rug(data = all, aes(x = year), inherit.aes = FALSE, alpha = 0.5) +
  scale_x_continuous("Year", limits = range(all$year), expand = expansion(0)) +
  labs(y = "Milestones per year", linetype = NULL) +
  theme_minimal() +
  theme(legend.position = "inside", legend.position.inside = c(0.15, 0.8),
        panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        plot.margin = margin(t = 30, r = 10, b = 5, l = 5))
```

![](details-matter_files/figure-html/bounds-1.png)

Without the correction, the density falls by about 40% towards the last
year, which would suggest a sharp decline in milestones at the end. With
it, the decline is smaller. Which is right? Here the data themselves
fall off: there are 12 milestones in the 1990s, but only 5 from 2000 on:
recent work takes time to be recognized as a milestone. So neither curve
is simply right: the correction removes an artefact of the method, but
the decline that remains is partly an artefact of how the data were
collected.

## Composition: what kind of milestones, when?

Another question is the *mix* of groups at each time: the share of each
in the milestones of that period. `type = "share"` stacks the
count-scaled densities to 100%:

``` r

plot_milestone(subj, type = "share") / plot_milestone(asp, type = "share")
```

![](details-matter_files/figure-html/share-1.png)

This shows the shift from Physical to Human to Mathematical milestones
most clearly. But a share plot hides the total: a share of very few
milestones looks as solid as a share of many. Before about 1600 there
are only a handful of milestones, so the shares there swing on one or
two of them. The plot is therefore faded where there are fewer than 5
milestones within one bandwidth (`fade = 5`), and the rug shows where
the milestones are.

## Shape and data together

A *raincloud* plot shows the density (the cloud) above the binned
milestones (the rain), so the smooth shape can be checked against the
data it comes from:

``` r

plot_milestone(subj, type = "raincloud")
```

![](details-matter_files/figure-html/raincloud-1.png)

## What the history shows

With these choices in mind (one bandwidth for all groups, counts for
comparing groups, shapes for small groups), the displays agree on these
trends:

- **Physical** milestones are spread from the 1500s to about 1900, with
  a peak around 1870, and nearly vanish after that. Until about 1820,
  Physical and Mathematical milestones take turns as the most common
  subject.
- **Human** milestones begin in the mid 1700s and have two peaks, about
  1835 and 1875, the era of moral and social statistics and the Golden
  Age; they are the most common subject from about 1820 to about 1890.
- **Mathematical** milestones have bursts around 1915 and, the largest,
  around 1980; from about 1890 on they are the most common subject.
- **Cartography** rises from about 1750 to a peak around 1835, the
  period of thematic mapping.
- **Statistics & Graphics**, most of the milestones, follows the overall
  trend: the Golden Age peak (about 1880), the dip of the “Dark age”
  (about 1945–50), and the rise to a peak around 1980.

## Who made the milestones?

The milestones have authors, and their lives can be shown on the same
axis of time.
[`author_dates()`](https://friendly.github.io/milestoneR/reference/author_dates.md)
gives, for each author, the years of birth and death, the lifespan, and
the dates of the author’s milestones.
[`plot_author()`](https://friendly.github.io/milestoneR/reference/plot_author.md)
draws them, with the same epochs and colours as
[`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md).

``` r

au <- author_dates()
nrow(au)
#> [1] 261
summary(au$lifespan)
#>    Min. 1st Qu.  Median    Mean 3rd Qu.    Max.     NAs 
#>   27.71   63.15   73.98   71.93   82.61  103.01      62
```

Not every author can be shown. Some “authors” are organizations, such as
the American Statistical Association, whose dates are when they were
founded; these are left out. Of the 261 people, 48 have no known year of
birth, and 14 are still living, so they have no lifespan.

### A chart of biography

`type = "lifespans"` follows Joseph Priestley’s *A Chart of Biography*
(1765): a line for each person from birth to death. Here each line also
carries the author’s milestones, as dots, and a line for an author still
living runs to the present and ends in an arrow.

With all 261 authors such a chart needs a page of its own, and the names
become too small to read. Priestley met the same problem (his chart has
about 2,000 names) and solved it by letting lives that don’t overlap
share a row.
[`plot_author()`](https://friendly.github.io/milestoneR/reference/plot_author.md)
does the same (`pack = TRUE`), allowing for the room each name takes.
Even so, a chart of everyone is too much in one figure; it is better to
choose a set of authors with a question in mind. For example, who made
the milestones of the Golden Age, and when did they live?

``` r

golden <- au[!is.na(au$first) & au$first >= 1850 & au$first < 1900, ]
plot_author(golden, from = 1770,
            title = "Authors whose first milestone was in 1850-1899")
#> 1 author not shown (unknown years, or outside 1770-2027).
```

![](details-matter_files/figure-html/golden-1.png)

They were born between about 1810 and 1865, and most made their
milestone in their 30s to 50s; a few, such as Galton, Marey and
Cheysson, made several, over decades. The authors of milestones in
cartography reach much further back, but most of them, too, lived
between about 1780 and 1880, the period of thematic mapping:

``` r

carto <- author_dates(by = "aspect")
carto <- carto[carto$group == "Cartography", ]
plot_author(carto, title = "Authors of milestones in cartography")
#> 10 authors not shown (unknown years, or outside 1500-2027).
```

![](details-matter_files/figure-html/carto-1.png)

### How long did they live, and when did they do it?

`type = "distribution"` shows the authors’ ages at death (those still
living are left out), and `type = "age"` their ages at their milestones,
over time:

``` r

plot_author(by = "subject", type = "distribution")
#> 69 authors not shown (unknown years, still living, or outside 1500-2027).
#> 10 authors with no subject not shown.
```

![](details-matter_files/figure-html/ages-death-1.png)

``` r

plot_author(type = "age")
#> 58 authors not shown (unknown years, or outside 1500-2027).
```

![](details-matter_files/figure-html/ages-milestones-1.png)

The median age at death is about 74 for Physical and Mathematical
authors, and a little less for the others. The median age at a milestone
is about 40, and the smooth curve shows it rising only slowly, to nearly
50 in recent decades. A few milestones are dated after their author’s
death (open circles): Bayes’ essay was published in 1763, two years
after he died, and Lambert’s 1779 book was published after he died in
1777.

### Details in the data

These plots are also checks on the data. Drawn as lines and ages, some
errors became obvious that are hard to see in a table:

- Johann Heinrich Schulze was recorded as dying in 1687, the year he was
  born (he died in 1744).
- Richard A. Becker, of Bell Labs and the S language, had the dates of a
  German physicist of the same name, born in 1887.
- Charles de Fourcroy appeared to make his 1782 table of cities at 16.
  The table is by Charles-René de Fourcroy (1715–1791); the dates were
  those of a younger man of the same name.
- Nine authors recorded as living have died.

These are now corrected. Others remain to be checked: the 1736 milestone
on polar coordinates is credited to Jacob Bernoulli, who died in 1705,
and to Gregorio Fontana, who was born in 1735.

Choosing the authors to show took a few lines of base R each time,
joining authors to their milestones and the milestones to their subjects
or aspects. A simpler way of selecting milestones and authors (by date,
epoch, subject, aspect, place or person) is planned for the package.

## Lessons

- **Show the data.** A plot of every milestone (dots, binned) is the
  check on any smooth summary of them.
- **Scaling answers a question.** Scale by count to compare numbers, by
  area or maximum to compare shapes; say which.
- **Choose the bandwidth deliberately.** Show more than one when it
  matters, and use one bandwidth for all groups when comparing them.
- **Look at the ends.** Boundary corrections remove an artefact of the
  method, but not the artefacts of how the data were collected.
- **Mind small numbers.** Shares and shapes based on a few items can
  look as solid as those based on many.
- **Plots check the data.** Lifespans and ages that can’t be right (a
  death in the year of birth, a milestone at 16) stand out in a plot,
  but not in a table.

## References

Friendly, M. (2005). Milestones in the history of data visualization: A
case study in statistical historiography. In C. Weihs & W. Gaul (Eds.),
*Classification: The Ubiquitous Challenge* (pp. 34–52). Springer.
[doi:10.1007/3-540-28084-7_4](https://doi.org/10.1007/3-540-28084-7_4).
[PDF](https://friendly.github.io/papers/gfkl.pdf)

Priestley, J. (1765). *A Chart of Biography*. London.

Rosenberg, D. & Grafton, A. (2010). *Cartographies of Time: A History of
the Timeline*. Princeton Architectural Press.
