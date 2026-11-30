# Exploring Interactivity

## The Milestones website

For many years the main way to explore the Milestones Project was its
website, <https://www.datavis.ca/milestones/>. It was a PHP application
on top of the MySQL database whose tables are in this package. Its home
page was an interactive **timeline**, built with the SIMILE Timeline
widget developed at MIT:

- The timeline had two bands that moved together. You dragged them
  sideways to scroll through time, from 6200 BC to the present. The
  upper band showed the milestones in detail, each with a short label;
  the lower band was an overview, with the part shown in the upper band
  highlighted.
- Each milestone appeared as a small icon, coloured by its **aspect**:
  red for Cartography, blue for Statistics & Graphics, green for
  Technology, grey for Other.
- Clicking a milestone opened a “bubble” with its aspect, date,
  location, author(s) and description, and a link to a page with the
  full entry: images, references and keywords.
- Links beside the timeline (“Pre-1600”, …, “1700s”, …, “1850+”, …)
  jumped to a period.

The site also had a page for each period, listing its milestones in
full, a keyword index, a list of references and related resources, and a
search. The README lists some of these pages.

Since the server was restored in November 2026, the application no
longer runs (see [issue
\#1](https://github.com/friendly/milestoneR/issues/1)), and rebuilding
it is a large job. This vignette takes a first look at a different, much
simpler route: what can be done with interactive graphics from R, using
the data in `milestoneR`?

## Interactive graphics from R

R packages such as [ggiraph](https://davidgohel.github.io/ggiraph/) and
[plotly](https://plotly.com/r/) produce *htmlwidgets*: graphs drawn in a
web page, with JavaScript that responds to the mouse. They work in the
RStudio viewer, in an HTML document like this one, and on a `pkgdown`
site, with no server behind them.

ggiraph works with ggplot2. Each `geom_*_interactive()` layer accepts
three extra aesthetics:

- `tooltip`: text or HTML shown when the mouse is over a point,
- `data_id`: an identifier; hovering over one element highlights every
  element with the same id, and
- `onclick`: JavaScript to run when the element is clicked.

Here we use these to make an interactive version of the dot plot of
milestones by subject and aspect from
[`vignette("visualizing-milestones")`](https://friendly.github.io/milestoneR/articles/visualizing-milestones.md).
This is a first attempt to explore what can be done in R to make the
milestoneR package more useful in research and writing about the history
of data visualization.

## The interactive dot plot

### Data

As in the static plot, we use the milestones from 1500 on. Each
milestone appears once in each panel, so the data has one row per
milestone and panel.

``` r
library(milestoneR)
library(ggplot2)
library(ggiraph)
library(htmltools)

ms <- milestone()
ms <- subset(ms, date_from_numeric >= 1500)
ep <- define_epochs()

subj_levels <- c("Physical", "Mathematical", "Human", "Other")
asp_levels  <- c("Cartography", "Statistics & Graphics", "Technology", "Other")

# one row per milestone and panel
s <- merge(ms, milestone2subject()[, c("mid", "subject")], by = "mid")
a <- merge(ms, milestone2aspect()[, c("mid", "aspect")], by = "mid")
s$panel <- "Subject"; s$level <- s$subject; s$idx <- match(s$subject, subj_levels)
a$panel <- "Aspect";  a$level <- a$aspect;  a$idx <- match(a$aspect, asp_levels)
keep <- c("mid", "date_from_numeric", "date_from", "tag", "location", "panel", "level", "idx")
d <- rbind(s[, keep], a[, keep])
d$panel <- factor(d$panel, levels = c("Subject", "Aspect"))

# Both panels have an "Other" level, so prefix each level with its panel to keep them
# distinct; the prefix is removed from the axis labels.
d$level <- factor(paste0(d$panel, ":", d$level),
                  levels = c(paste0("Subject:", subj_levels), paste0("Aspect:", asp_levels)))
table(d$panel)
#> 
#> Subject  Aspect 
#>     280     281
```

### Tooltips and clicks

The tooltip for each point shows the date, the short description
(`tag`), the author(s) and the location. Clicking a point calls a small
JavaScript function, `showMilestone()`, with the milestone’s id.

``` r
# authors, one string per milestone
au <- get_milestone_authors(unique(d$mid))
au$name <- trimws(paste(ifelse(is.na(au$givennames), "", au$givennames), au$lname))
au_str <- tapply(au$name, au$mid, paste, collapse = ", ")
d$authors <- unname(au_str[as.character(d$mid)])

esc <- function(x) htmlEscape(ifelse(is.na(x), "", x))
d$tooltip <- sprintf(
  "<b>%s</b> &nbsp; %s<br/>%s%s",
  esc(d$date_from), esc(d$tag),
  ifelse(is.na(d$authors), "", paste0("<i>", esc(d$authors), "</i><br/>")),
  ifelse(is.na(d$location), "", esc(d$location))
)
# clicking a point calls a JavaScript function, defined with the page below
d$onclick <- sprintf("showMilestone(%d)", as.integer(d$mid))
```

The full entry for each milestone comes from
`print_milestone(result = "html")`, the same function that prints
milestones in the console. These are collected here, and included in the
page as a JavaScript object, so that `showMilestone()` can display them.

``` r
# the full entry for each milestone, as HTML, keyed by mid
mids <- sort(unique(d$mid))
details <- lapply(mids, function(m) {
  html <- NULL
  invisible(capture.output(html <- print_milestone(m, result = "html")))
  paste(html, collapse = "\n")
})
names(details) <- mids
```

### The plot

The plot is an ordinary ggplot, with
[`geom_point_interactive()`](https://davidgohel.github.io/ggiraph/reference/geom_point_interactive.html)
in place of
[`geom_point()`](https://ggplot2.tidyverse.org/reference/geom_point.html).

``` r
ep$tooltip <- sprintf("<b>%s</b> (%d&ndash;%d)<br/>%s",
                      ep$label, ep$start, ep$end, ep$description)
ep_labels <- vapply(strwrap(ep$label, width = 10, simplify = FALSE),
                    paste, character(1), collapse = "\n")
shaded <- rep(c(TRUE, FALSE), length.out = nrow(ep))
epoch_layer <- function(rows, fill) {
  geom_rect_interactive(
    data = ep[rows, ], inherit.aes = FALSE,
    aes(xmin = start, xmax = end, ymin = -Inf, ymax = Inf, tooltip = tooltip,
        data_id = paste0("epoch-", epoch_id)),
    fill = fill, colour = NA
  )
}

cols <- unname(palette.colors(9, "Okabe-Ito")[c(6, 7, 4, 9)])   # blue, vermillion, green, grey

p <- ggplot(d, aes(x = date_from_numeric, y = level)) +
  epoch_layer(shaded, "grey92") +
  epoch_layer(!shaded, "white") +
  geom_vline(xintercept = ep$start[-1], colour = "grey60", linetype = "dashed",
             linewidth = 0.3) +
  geom_point_interactive(
    aes(fill = factor(idx), tooltip = tooltip, data_id = mid, onclick = onclick),
    shape = 21, size = 3.2, alpha = 0.55, colour = "grey30", stroke = 0.3,
    position = position_jitter(width = 0, height = 0.3, seed = 1234)
  ) +
  scale_fill_manual(values = cols, guide = "none") +
  scale_x_continuous(
    limits = c(1500, 2010), breaks = seq(1500, 2000, 50), expand = c(0.01, 0),
    sec.axis = dup_axis(breaks = ep$midpoint, labels = ep_labels, name = NULL)
  ) +
  scale_y_discrete(drop = TRUE, labels = function(x) sub("^[^:]*:", "", x)) +
  facet_grid(panel ~ ., scales = "free_y", space = "free_y", switch = "y") +
  labs(x = "Year", y = NULL) +
  theme_minimal(base_size = 11) +
  theme(
    panel.grid.major.y = element_line(colour = "grey85"),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    strip.placement = "outside",
    strip.text.y.left = element_text(angle = 90, face = "bold", size = 11),
    axis.text.x.top = element_text(size = 7, lineheight = 0.9),
    panel.spacing = unit(1, "lines")
  )
```

[`girafe()`](https://davidgohel.github.io/ggiraph/reference/girafe.html)
turns it into a widget. The options set the hover effects: the point
under the mouse is outlined, and all other points fade. They also turn
on zooming.

``` r
w <- girafe(
  ggobj = p, width_svg = 10, height_svg = 6,
  options = list(
    opts_hover(css = "stroke:black;stroke-width:1.5px;fill-opacity:1;"),
    opts_hover_inv(css = "opacity:0.25;"),
    opts_tooltip(css = paste("background:white;color:black;padding:6px 8px;",
                             "border:1px solid #999;border-radius:4px;",
                             "font-family:sans-serif;font-size:12px;max-width:320px;"),
                 opacity = 0.95, use_fill = FALSE),
    opts_zoom(min = 1, max = 6),
    opts_selection(type = "none"),
    opts_sizing(rescale = TRUE)
  )
)
```

Finally, the widget is put on the page together with a box for the
details of a clicked milestone, and the JavaScript that fills it.

``` r
# The widget, a box for the details of a clicked milestone, and the JavaScript that fills it
tagList(
  tags$style(HTML("
    #ms-details { border: 1px solid #ccc; border-radius: 6px; padding: 10px 14px;
                  margin-top: 8px; background: #fafafa; font-size: 0.95em; }
    #ms-details .milestone-header .date { font-weight: bold; margin-right: .5em; }
    #ms-details .milestone-header .tag  { display: block; font-size: 1.15em;
                  font-weight: bold; margin-top: .3em; }
    #ms-details h3 { font-size: 1em; margin: .6em 0 .2em 0; }
  ")),
  w,
  div(id = "ms-details",
      tags$p(tags$em("Click a point in the plot to see the full milestone entry here."))),
  tags$script(HTML(paste0(
    "var MILESTONES = ", jsonlite::toJSON(details, auto_unbox = TRUE), ";\n",
    "function showMilestone(mid) {\n",
    "  var el = document.getElementById('ms-details');\n",
    "  el.innerHTML = MILESTONES[mid] || '<p>No details for milestone ' + mid + '</p>';\n",
    "  el.scrollIntoView({behavior: 'smooth', block: 'nearest'});\n",
    "}\n"
  )))
)
```

*Click a point in the plot to see the full milestone entry here.*

## Using the plot

- **Hover** over a point to see a summary of the milestone. The same
  milestone is highlighted in both panels, and all others fade, so you
  can see how it is classified by subject *and* by aspect.
- **Click** a point to show its full entry in the box below the plot:
  the description, keywords, subjects, aspects, links to images and
  other media, and references.
- **Zoom** with the toolbar at the top right of the plot, to spread out
  a crowded period such as the Golden Age, or the years after 1975.

### The Subject panel

The **subject** of a milestone is the field its data came from:
**Physical** (e.g. astronomy, geology, meteorology), **Mathematical**,
**Human** (population, health, crime and other social data), or
**Other**.

- The **Human** row is densest from about 1820 to 1880, the period of
  “moral statistics” and the first thematic maps of social data. Hover
  along that stretch: Dupin’s choropleth map (1826), Quetelet’s
  mortality curves (1828), Guerry’s moral statistics of France (1833),
  Snow’s dot map of cholera (1855) and Nightingale’s coxcombs (1857) are
  all there.
- The **Physical** row runs steadily from the 1500s to about 1900, then
  almost stops: only six milestones after 1900, among them the
  Hertzsprung-Russell diagram (1911) and Shewhart’s control chart
  (1925).
- The **Mathematical** row grows through the 19th century and dominates
  after about 1960, with the rise of statistical computing and
  high-dimensional graphics.

### The Aspect panel

The **aspect** of a milestone is its role in the history of data
visualization: **Cartography**, **Statistics & Graphics**,
**Technology**, or **Other**. This was the classification used to colour
the items in the old timeline.

- **Statistics & Graphics** is by far the largest group, and follows the
  overall trend shown in
  [`vignette("visualizing-milestones")`](https://friendly.github.io/milestoneR/articles/visualizing-milestones.md).
- **Cartography** is concentrated from about 1800 to 1860: William
  Smith’s geological map (1801), Dupin’s choropleth maps (1819, 1826),
  Harness’s flow maps (1837), Berghaus’s physical atlas (1838) and
  Snow’s cholera map (1855).
- **Technology** spreads across the whole period: from the camera
  obscura (1545), the pantograph (1603) and lithography (1798), through
  Hollerith’s punched cards (1884) and the first digital computers
  (1944), to the S language (1978) and interactive systems such as XGobi
  (1991).
- **Other** is a small group of milestones that fit none of these,
  e.g. de Moivre’s normal distribution (1733) and Mendeleev’s periodic
  table (1869).

Hovering links the two panels. For example, Guerry’s *Moral Statistics*
(1833) is in the Human row of the Subject panel and the Cartography row
of the Aspect panel; Nightingale’s coxcombs (1857) are Human and
Statistics & Graphics.

## What next?

This is only a first look. Some ways to take it further:

- A true scrolling **timeline**, closer to the old website, with the
  [timevis](https://daattali.com/shiny/timevis-demo/) package: it can be
  dragged and zoomed through time, with one lane for each aspect or
  subject.
- Images in the details. The image files are still served from
  datavis.ca (only the PHP application is down), so thumbnails could be
  shown now; they will need a new home if the site moves.
- A package function, so that the plot can be made with one call,
  e.g. for a selection of milestones from
  [`search_milestones()`](https://friendly.github.io/milestoneR/reference/search_milestones.md).
