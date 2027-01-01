# Themes in the History of Data Visualization

## Introduction

This article is another short study in methods to **curate, tabulate and
visualize** the history of data visualization and thematic cartography
using the data recorded for the *Milestones Project* as a concrete test
case.

It is also another example of *statistical historiography* (Friendly,
2005), here relating to questions of how **events in this history should
be coded**. The purpose is to allow scholarly analysis to:

- capture **trends**: usually over time, but potentially also over space
  (location) and circumstance (here: theme);
- identify **anomalies**: some events that stand out as highly unusual
  in some way in relation to their context;
- suggest new methods of historiography based on this framework, a form
  of learning methods by example;
- provide some novel graphic displays for historical analysis. And
  hopefully:
- lead to new insights about how, when and where this field led to, or
  informed, the graphical practice of today.

### Current Milestones database

Aside from the usual, necessary descriptors of a milestone’s
development, each item in the Milestones database is classified by two
content features:

- `subject` (Physical, Mathematical, Human, Other) and
- `aspect` (Cartography, Statistics & Graphics, Technology, Other).

[`vignette("visualizing-milestones")`](https://friendly.github.io/milestoneR/articles/visualizing-milestones.md)
and [Visualizing History: Details
Matter](https://friendly.github.io/milestoneR/articles/details-matter.md)
show how these changed over time, treating time as **continuous**.

Here we do two things differently to extend the scope of this type of
analysis:

- we add a third classification, by the broader *theme* of a milestone
  event, and
- we *treat time as a category too*, using the epochs of
  [`define_epochs()`](https://friendly.github.io/milestoneR/reference/epochs.md),
  in order, as an ordered factor.

Some part of this history then becomes a set of **frequency tables**.
The wide range of methods for categorical data then apply: mosaic
displays, correspondence analysis and loglinear models.

This closes a circle, because the Milestones Project itself began with a
question about the history of mosaic displays (Friendly, 2002).

### Why another classification?

The code below loads the packages used in this article: `milestoneR` for
the data, `vcd` for mosaic displays, `ca` for correspondence analysis
and `vcdExtra` for tests and loglinear models.

The milestones and their aspects are in two tables,
[`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md)
and
[`milestone2aspect()`](https://friendly.github.io/milestoneR/reference/milestone2aspect.md).
Both have the milestone’s id, `mid`, so
[`merge()`](https://rdrr.io/r/base/merge.html) can put them together, to
give one row for each milestone, with its aspect. We then count how many
there are of each aspect.

``` r

library(milestoneR)
library(vcd)
library(ca)
library(vcdExtra)

ms <- merge(as.data.frame(milestone()), milestone2aspect(), by = "mid")

table(ms$aspect) |>
  sort(decreasing = TRUE)
#> 
#> Statistics & Graphics            Technology           Cartography 
#>                   193                    49                    43 
#>                 Other 
#>                    11
```

One aspect, **Statistics & Graphics**, has 65% of the milestones. It
puts the invention of the bar chart, the theory of probability, the
first modern census and a college course on graphs in the same class.
That finding could be an argument for splitting this category into its
separate labels, but that would affect the entire database and all the
work that already uses it.

### Defining themes

Friendly (2005), in “What counts as a milestone?”, described six
**themes** (or criteria) that guided which items were included. But
these **theme categories** were never recorded in the database.

| Theme | What it covers |
|:---|:---|
| Content | Data collection and recording: measurement, census, vital and social statistics |
| Theory | Probability, errors, estimation, modelling, exploratory data analysis |
| Technology | Printing, imaging, computing, display |
| Forms | New or extended graphic forms: charts, diagrams, thematic maps |
| Dissemination | Software, textbooks, courses, albums, exhibitions, wide use |
| Standards | Perception of graphs, graphical standards, theories of graphs |

To record them, I reviewed the Milestones items with this in mind and
enlisted Claude to do an initial classification, based on all the data
available. I then reviewed all 296 of them, case by case, and changed
the main theme of 12.

Consequently, each milestone was given one main theme, and some a second
one when it was arguable that another one applied. Only the main theme
is used here, so that each milestone is counted once.

### Adding theme and region variables

The next step adds the theme and region of each milestone. They come
from `codes`, a working table that is not yet part of the package, which
is merged in the same way. The themes are put in the order of the table
above, instead of alphabetical order.

``` r

ms <- merge(ms, codes[, c("mid", "theme", "region")], by = "mid")

ms$theme <- factor(ms$theme,
  levels = c("Content", "Theory", "Technology", "Forms", "Dissemination", "Standards"))
```

Then we find the epoch of each milestone.
[`define_epochs()`](https://friendly.github.io/milestoneR/reference/epochs.md)
gives the epochs, from 1500 to 2000, and
[`get_epoch()`](https://friendly.github.io/milestoneR/reference/get_epoch.md)
finds the one that a year belongs to. Milestones before 1500 are counted
in the first epoch, and those from 2000 on in the last, by treating them
as if they were from 1500 and 1999.

``` r

epochs <- define_epochs()

year <- ms$date_from_numeric
year[year < 1500] <- 1500
year[year >= 2000] <- 1999

ms$epoch <- factor(get_epoch(year, epochs), levels = epochs$label, ordered = TRUE)
levels(ms$epoch)
#> [1] "Early maps & diagrams" "Measurement & theory"  "New graphic forms"    
#> [4] "Modern age"            "Golden Age"            "Dark age"             
#> [7] "Re-birth"              "Hi-Dim Vis"
```

The epochs are an *ordered* factor, because they follow each other in
time. This keeps them in order in the tables and plots. But most of the
methods used here don’t make use of the order: they would give the same
results if the epochs were shuffled. That makes it more telling when
time shows up in the results, as it does below. The exception is a test
of whether the themes differ in their average epoch.

## Themes by epoch

We start with the frequency table of epoch by theme.
[`xtabs()`](https://rdrr.io/r/stats/xtabs.html) counts the milestones in
each combination, and
[`addmargins()`](https://rdrr.io/r/stats/addmargins.html) adds the row
and column totals.

``` r

tab <- xtabs(~ epoch + theme, data = ms)
addmargins(tab)
#>                        theme
#> epoch                   Content Theory Technology Forms Dissemination Standards
#>   Early maps & diagrams       7      3          5    13             0         0
#>   Measurement & theory        9      6          4     8             0         0
#>   New graphic forms           2      9          4    18             0         1
#>   Modern age                  3      6          5    19             5         0
#>   Golden Age                  5      3          6    30            10         5
#>   Dark age                    1      4          6    13            13         6
#>   Re-birth                    0      2          2    12             3         3
#>   Hi-Dim Vis                  0      1          0    31             9         4
#>   Sum                        27     34         32   144            40        19
#>                        theme
#> epoch                   Sum
#>   Early maps & diagrams  28
#>   Measurement & theory   27
#>   New graphic forms      34
#>   Modern age             38
#>   Golden Age             59
#>   Dark age               43
#>   Re-birth               22
#>   Hi-Dim Vis             45
#>   Sum                   296
```

In the mosaic display (Figure [1](#fig:mosaic)), the height of each row
shows the number of milestones in that epoch, and the widths show how
they divide among the themes. Shading shows the residuals from
independence: blue for more milestones than expected if the mix of
themes had never changed, and red for fewer.

First, a copy of the table with shorter labels, to fit the plot:

``` r

short <- tab
dimnames(short) <- list(
  epoch = c("-1599", "1600-99", "1700-99", "1800-49", "1850-99", "1900-49", "1950-74", "1975-"),
  theme = c("Content", "Theory", "Techn.", "Forms", "Dissem.", "Stand."))
```

[`mosaic()`](https://rdrr.io/pkg/vcd/man/mosaic.html) draws the plot,
and `shade = TRUE` with `gp = shading_Friendly` gives the shading. All
the rest is only for looks: it turns the labels at the top and makes
room for them.

``` r

label_style <- list(
  rot_labels      = c(top = 35, left = 0),
  just_labels     = c(top = "left", left = "right"),
  offset_labels   = c(top = 0.3, left = 0.8),
  offset_varnames = c(top = 3, left = 3.5))

# Spaces before the last label keep it from overlapping the one before
to_plot <- short
colnames(to_plot)[6] <- paste0(strrep(" ", 16), "Stand.")

mosaic(to_plot, shade = TRUE, gp = shading_Friendly,
       labeling_args = label_style,
       margins = c(top = 6, right = 1, bottom = 1, left = 7))
```

![Mosaic display of epoch by theme, shaded by residuals from
independence. Content stands out before 1700, theory in the 1700s and
dissemination in 1900-1949.](themes_files/figure-html/mosaic-1.png)

Figure 1: Themes of the milestones in each epoch. The height of a row
shows the number of milestones, and the widths of its tiles the share of
each theme. Blue: more milestones than expected if the mix of themes had
never changed; red: fewer.

The mix of themes did change over epochs (chi-squared = 102, simulated
*p* \< 0.001):

- **Collecting data** comes first. Measuring the earth and the heavens,
  and then counting people, stand out up to 1700.
- **Theory** stands out in the 1700s: probability, errors of
  measurement, estimation.
- **Dissemination** begins only after 1800, and stands out in 1900–1949.
- **Graphic forms** are the largest theme in nearly every epoch, and are
  31 of the 45 milestones from 1975 on.

The last point depends on **how software is coded** in this rubric.
Interactive systems that gave a new way to see data, such as PRIM-9 and
linked graphics, are counted here as **forms**, and general tools, such
as S and ggplot2, as **dissemination**.

If the interactive systems were counted as dissemination too, that theme
would stand out from 1975 on. Looking at \#dataviz \#history through
this lens also suggests another label for this time period: “Age of
Statistical Computing & Graphics”.

The first half of the 20th century has been called the “modern dark
ages” of data visualization (Friendly & Denis, 2000). The themes qualify
that name. The epoch has fewer new forms than expected, but more work
that spread the use of graphs (textbooks, courses, exhibitions) than any
before it. In this view it was a time when graphs were taught and put to
use, more than invented.

With 48 cells for 296 milestones, 67% of the expected frequencies are
below 5, so single cells should not be taken too seriously.

### Using the order of the epochs

The chi-squared test asks only whether the mix of themes changed in
*any* way. Since the epochs are ordered, we can ask a more specific
question: did some themes come earlier, on average, than others? Number
the epochs from 1 to 8, and find the average for each theme:

``` r

tapply(as.numeric(ms$epoch), ms$theme, mean) |>
  sort() |>
  round(1)
#>       Content        Theory    Technology         Forms Dissemination 
#>           2.7           3.7           3.9           5.0           6.0 
#>     Standards 
#>           6.2
```

The themes follow each other much as in the bullet points above, from
collecting data to dissemination and standards. A
Cochran-Mantel-Haenszel test compares these averages. The themes are the
columns of the table, so this is the test for column means, `"cmeans"`:

``` r

cmh <- CMHtest(tab, types = c("cmeans", "general"))
cmh
#> Cochran-Mantel-Haenszel Statistics for epoch by theme 
#> 
#>                  AltHypothesis   Chisq Df       Prob
#> cmeans  Col mean scores differ  59.376  5 1.6356e-11
#> general    General association 101.542 35 2.1161e-08
```

The averages clearly differ. The second line is the test for any kind of
association, as in the chi-squared test. The differences between the
averages account for 58% of that association, with only 5 of its 35
degrees of freedom. So more than half of the change in themes was from
earlier to later themes, in one direction.

## The path of history: correspondence analysis

Correspondence analysis places the epochs and themes in the same plot
(Figure [2](#fig:ca)), so that epochs with a similar mix of themes are
close together. The analysis doesn’t know the order of the epochs; the
line joining them in order is added afterwards.

[`ca()`](https://rdrr.io/pkg/ca/man/ca.html) analyzes the table of epoch
by theme. In the call to
[`plot()`](https://rdrr.io/r/graphics/plot.default.html),
`lines = c(TRUE, FALSE)` joins the points for the rows (epochs) but not
those for the columns (themes), and `labels = c(0, 0)` leaves out the
labels. [`text()`](https://rdrr.io/r/graphics/text.html) then adds our
own, with the name and the years of each epoch. The numbers for `pos`
say on which side of its point each label goes: 1 = below, 2 = left, 3 =
above, 4 = right.

``` r

fit <- ca(unclass(tab))

years <- c("to 1599", "1600s", "1700s", "1800-49", "1850-99", "1900-49", "1950-74", "from 1975")
epoch_labels <- paste0(rownames(tab), "\n(", years, ")")

points <- plot(fit, lines = c(TRUE, FALSE), labels = c(0, 0), xlim = c(-1.5, 1.2))
text(points$rows, epoch_labels, col = "blue", cex = 0.8, pos = c(2, 2, 3, 1, 1, 1, 3, 4))
text(points$cols, colnames(tab), col = "red", font = 2, pos = c(1, 2, 1, 3, 4, 3))
```

![Correspondence analysis plot. From left to right along the first
dimension, the epochs run from Measurement & theory (1600s) and Early
maps & diagrams (to 1599) to Hi-Dim Vis (from 1975), and the themes from
Content to Dissemination and
Standards.](themes_files/figure-html/ca-1.png)

Figure 2: Correspondence analysis of themes (red) by epoch (blue). The
line joins the epochs in order of time. Dimension 1 is close to time,
but the first two epochs are in the wrong order.

The first dimension has 66% of the association, and it is close to time
itself (rank correlation of the epochs’ positions with their order:
0.95). It runs from collecting data and theory to dissemination and
standards. Forms are near the center, because they were invented in all
epochs.

### An anomaly: the earliest milestones

If the first dimension were simply time, the earliest epoch would be at
the far left. But *Early maps & diagrams* is to the right of
*Measurement & theory*, as if it came later. To see why, we divide this
epoch at 1500:

``` r

early <- subset(ms, date_from_numeric < 1600)
early$period <- ifelse(early$date_from_numeric < 1500, "before 1500", "1500s")
early$period <- factor(early$period, levels = c("before 1500", "1500s"))

tab_early <- xtabs(~ period + theme, data = early)
tab_early
#>              theme
#> period        Content Theory Technology Forms Dissemination Standards
#>   before 1500       2      0          4    11             0         0
#>   1500s             5      3          1     2             0         0
```

The epoch joins two quite different periods. Of the 17 milestones before
1500, 11 are graphic forms: the first maps, and the first diagrams. They
span more than 13,000 years, and are what survived and was thought worth
recording. The 11 from the 1500s are mostly about measuring the earth
and the heavens, or theory, as in the next century.

If the two periods are analyzed as separate epochs, the 1500s move to
the far left, before the 1600s, where they belong in time. The
milestones before 1500 move the other way, to between the 1700s and the
early 1800s. So the first dimension isn’t time as such, but the change
from collecting data to spreading the use of graphs, which began in the
1500s. The earliest milestones came before that story.

There is a smaller reversal later: *Re-birth* is slightly to the left of
the *Dark age*, which had more dissemination and standards. Both
reversals rest on few milestones, so they are hints for a closer look,
not firm findings.

## Europe and North America

Where milestones took place changed even more than what they were about,
as shown in another mosaic plot (Figure [3](#fig:region)).

To show this, we select the milestones from 1800 on that took place in
Europe or North America, since there are few elsewhere.
[`droplevels()`](https://rdrr.io/r/base/droplevels.html) removes the
epochs before 1800, which are now empty, and the others get shorter
labels.

``` r

late <- subset(ms, date_from_numeric >= 1800 & region %in% c("Europe", "N. America"))
late$epoch <- droplevels(late$epoch)
levels(late$epoch) <- c("1800-49", "1850-99", "1900-49", "1950-74", "1975-")

tab_region <- xtabs(~ epoch + region, data = late)
tab_region
#>          region
#> epoch     Europe N. America
#>   1800-49     38          0
#>   1850-99     52          7
#>   1900-49     15         27
#>   1950-74      3         18
#>   1975-        8         37
```

The mosaic display of this table is drawn as before:

``` r

mosaic(tab_region, shade = TRUE, gp = shading_Friendly, legend = FALSE,
       labeling_args = list(rot_labels      = c(top = 0, left = 0),
                            just_labels     = c(left = "right"),
                            offset_labels   = c(left = 0.6),
                            offset_varnames = c(left = 3)),
       margins = c(top = 3, right = 1, bottom = 1, left = 6))
```

![Mosaic display of epoch by region. Nearly all milestones before 1900
are from Europe, and most since then from North
America.](themes_files/figure-html/region-1.png)

Figure 3: Milestones in Europe and North America in each epoch from 1800
on. The shading has the same meaning as in Figure [1](#fig:mosaic).

### Understanding several factors together: loglinear models

Did the two regions also contribute different *kinds* of milestones?
Taken together over the years since 1800, there is only a hint of it.
But an American milestone is also likely to be a later one (Figure
[3](#fig:region)). Loglinear models separate the two. All of these allow
the share of milestones from each region to change over time, and differ
in what they let theme depend on:

- `nothing`: the mix of themes is always the same;
- `region`: it differs between the regions, but doesn’t change over
  time;
- `epoch`: it changes over time, in the same way in both regions;
- `both`: it depends on both.

[`MASS::loglm()`](https://rdrr.io/pkg/MASS/man/loglm.html) fits each
model to the three-way table of theme, region and epoch. In the
formulas, `*` means that two variables are associated.
[`LRstats()`](https://friendly.github.io/vcdExtra/reference/LRstats.html)
then compares the models: `LR Chisq` is the likelihood ratio statistic,
G², and a small one, for its degrees of freedom, means that the model
fits well.

``` r

tab3 <- xtabs(~ theme + region + epoch, data = late)

nothing <- MASS::loglm(~ theme + region * epoch,                                  data = tab3)
region  <- MASS::loglm(~ theme * region + region * epoch,                         data = tab3)
epoch   <- MASS::loglm(~ theme * epoch + region * epoch,                          data = tab3)
both    <- MASS::loglm(~ theme * epoch + theme * region + region * epoch,         data = tab3)

LRstats(nothing, region, epoch, both)
#> Likelihood summary table:
#>            AIC    BIC LR Chisq Df Pr(>Chisq)  
#> nothing 214.73 246.14   60.101 45    0.06544 .
#> region  215.82 257.71   51.196 40    0.11048  
#> epoch   212.82 286.12   18.198 25    0.83389  
#> both    213.97 297.74    9.340 20    0.97863  
#> ---
#> Signif. codes:  0 '***' 0.001 '**' 0.01 '*' 0.05 '.' 0.1 ' ' 1
```

Letting theme depend on the epoch improves the fit by G² = 41.9 on 20
df. Adding region after that improves it by only 8.9 on 5 df. As far as
these data can show, the regions differ in their themes mainly because
their milestones belong to different periods.

But the evidence that the themes changed since 1800 is modest. AIC is
lowest for the model `epoch`, while BIC, which has a larger penalty for
each parameter, is lowest for `nothing`. Much of the change came before
1800, which these models leave out. The tables are also sparse, so this
is a description more than a test.

## Conclusion: What the picture depends on

The overarching idea here is that what we can study, analyze and
visualize about a history—of data visualization here—depends on the
details of how the events in this history are coded:

- **The codes.** A theme, as I defined them here, is an expert judgment.
  Coding them turned up a need to provide a secondary theme, in cases
  where another one arguably applied.
- **The epochs.** Their boundaries were chosen by people who knew this
  history, and other boundaries would give other tables. See [Details
  Matter](https://friendly.github.io/milestoneR/articles/details-matter.md).
- **The collection.** The milestones are not a random sample of history,
  but most importantly, they are incomplete. They are what one project,
  conceived around 2000, thought worth recording, from a Euro-centric
  view of well-known instances, and coverage is thin after about 1990.
- **Regions.** These come from the location of each milestone: where the
  work was most likely done, rather than where it was published. Some of
  the older entries in the data give where the author was born instead,
  and one milestone has no place.

## References

Friendly, M. (2002). A brief history of the mosaic display. *Journal of
Computational and Graphical Statistics*, 11(1), 89–107.
[doi:10.1198/106186002317375631](https://doi.org/10.1198/106186002317375631)

Friendly, M. (2005). Milestones in the history of data visualization: A
case study in statistical historiography. In C. Weihs & W. Gaul (Eds.),
*Classification: The Ubiquitous Challenge* (pp. 34–52). Springer.
[doi:10.1007/3-540-28084-7_4](https://doi.org/10.1007/3-540-28084-7_4)

Friendly, M. & Denis, D. (2000). The roots and branches of statistical
graphics. *Journal de la Société Française de Statistique*, 141(4),
51–60.
