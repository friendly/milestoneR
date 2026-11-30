# Prototype: interactive dot plot of milestones by subject and aspect, with ggiraph
#
# - hover over a dot: tooltip with date, tag, authors, location; the same milestone is
#   highlighted in both panels, the others dimmed
# - click a dot: the full entry (print_milestone(result = "html")) appears in the side panel
# - hover over the shaded background: the epoch and its description
# - zoom with the toolbar (top right of the plot)
#
# Writes a standalone page; set `out` below. See issues/TASKS.md, "Interactivity".

library(milestoneR)
library(ggplot2)
library(ggiraph)
library(htmltools)

out <- if (nzchar(Sys.getenv("OUT"))) Sys.getenv("OUT") else "interactive-dotplot.html"

ms <- milestone()
ms <- subset(ms, date_from_numeric >= 1500)
ep <- define_epochs()

# ---- data: one row per milestone x panel -------------------------------------------------
subj_levels <- c("Physical", "Mathematical", "Human", "Other")
asp_levels  <- c("Cartography", "Statistics & Graphics", "Technology", "Other")

s <- merge(ms, milestone2subject()[, c("mid", "subject")], by = "mid")
a <- merge(ms, milestone2aspect()[, c("mid", "aspect")], by = "mid")
s$panel <- "Subject"; s$level <- s$subject; s$idx <- match(s$subject, subj_levels)
a$panel <- "Aspect";  a$level <- a$aspect;  a$idx <- match(a$aspect, asp_levels)
keep <- c("mid", "date_from_numeric", "date_from", "tag", "location", "panel", "level", "idx")
d <- rbind(s[, keep], a[, keep])
d$panel <- factor(d$panel, levels = c("Subject", "Aspect"))
# y as a factor, so that facet_grid(scales = "free_y") gives each panel its own levels.
# Both panels have an "Other" level, so prefix each level with its panel to keep them
# distinct (the prefix is removed from the axis labels).
d$level <- factor(paste0(d$panel, ":", d$level),
                  levels = c(paste0("Subject:", subj_levels), paste0("Aspect:", asp_levels)))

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
d$onclick <- sprintf("showMilestone(%d)", as.integer(d$mid))

# full entries for the side panel, keyed by mid
details <- lapply(sort(unique(d$mid)), function(m) {
  html <- NULL
  invisible(capture.output(html <- print_milestone(m, result = "html")))
  paste(html, collapse = "\n")
})
names(details) <- sort(unique(d$mid))

# ---- epochs: shaded bands with tooltips, labels on a top axis ------------------------------
ep$fill <- rep(c("grey92", "white"), length.out = nrow(ep))
ep$tooltip <- sprintf("<b>%s</b> (%d&ndash;%d)<br/>%s",
                      ep$label, ep$start, ep$end, ep$description)
ep_labels <- vapply(strwrap(ep$label, width = 10, simplify = FALSE),
                    paste, character(1), collapse = "\n")

cols <- unname(palette.colors(9, "Okabe-Ito")[c(6, 7, 4, 9)])   # blue, vermillion, green, grey

epoch_layer <- function(rows, fill) {
  geom_rect_interactive(
    data = ep[rows, ], inherit.aes = FALSE,
    aes(xmin = start, xmax = end, ymin = -Inf, ymax = Inf, tooltip = tooltip,
        data_id = paste0("epoch-", epoch_id)),
    fill = fill, colour = NA
  )
}
shaded <- ep$fill == "grey92"

p <- ggplot(d, aes(x = date_from_numeric, y = level)) +
  epoch_layer(shaded, "grey92") +
  epoch_layer(!shaded, "white") +
  geom_vline(xintercept = ep$start[-1], colour = "grey60", linetype = "dashed", linewidth = 0.3) +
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
  labs(x = "Year", y = NULL,
       title = "Milestones by subject and aspect",
       subtitle = "Hover over a point for a summary; click it for the full entry") +
  theme_minimal(base_size = 11) +
  theme(
    panel.grid.major.y = element_line(colour = "grey85"),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    strip.placement = "outside",
    strip.text.y.left = element_text(angle = 90, face = "bold", size = 11),
    axis.text.x.top = element_text(size = 7, lineheight = 0.9),
    panel.spacing = unit(1, "lines"),
    plot.title.position = "plot"
  )

w <- girafe(
  ggobj = p, width_svg = 10, height_svg = 6.5,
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

# ---- page: plot on the left, details on the right ------------------------------------------
page <- tagList(
  tags$head(tags$title("Milestones: interactive dot plot")),
  tags$style(HTML("
    body { font-family: sans-serif; margin: 16px; }
    .wrap { display: flex; gap: 16px; align-items: flex-start; }
    .plot { flex: 1 1 65%; min-width: 0; }
    #details { flex: 0 0 32%; position: sticky; top: 16px; max-height: 92vh; overflow-y: auto;
               border: 1px solid #ccc; border-radius: 6px; padding: 10px 14px;
               font-size: 14px; background: #fafafa; }
    #details .milestone-header .date { font-weight: bold; margin-right: .5em; }
    #details .milestone-header .tag { display: block; font-size: 1.15em; font-weight: bold;
               margin-top: .3em; }
    #details h3 { font-size: 1em; margin-bottom: .2em; }
    @media (max-width: 800px) { .wrap { flex-direction: column; } #details { position: static; } }
  ")),
  div(class = "wrap",
      div(class = "plot", w),
      div(id = "details", tags$p(tags$em("Click a point to see the full milestone entry here.")))),
  tags$script(HTML(paste0(
    "var MILESTONES = ", jsonlite::toJSON(details, auto_unbox = TRUE), ";\n",
    "function showMilestone(mid) {\n",
    "  var el = document.getElementById('details');\n",
    "  el.innerHTML = MILESTONES[mid] || '<p>No details for milestone ' + mid + '</p>';\n",
    "  el.scrollTop = 0;\n",
    "}\n"
  )))
)

save_html(page, out, libdir = file.path(dirname(out), "lib"))
message("Wrote ", normalizePath(out))
