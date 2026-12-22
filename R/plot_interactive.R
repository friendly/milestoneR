# Interactive version of plot_milestone(type = "dots"), with ggiraph.
# Each dot has a tooltip (date, tag line, authors, location); clicking it shows the full
# entry, from print_milestone(result = "html"), in a box below the plot.

.interactive_pkgs <- c("ggiraph", "htmltools", "jsonlite")

.check_interactive <- function() {
  missing <- .interactive_pkgs[!vapply(.interactive_pkgs, requireNamespace, logical(1),
                                       quietly = TRUE)]
  if (length(missing))
    stop("`interactive = TRUE` needs the package(s) ",
         paste0("'", missing, "'", collapse = ", "), "; install them first.",
         call. = FALSE)
}

# A counter, for a box id unique within the session (several plots on one page): the box
# of plot k is "ms-details-k". onclick passes k as a number, as ggiraph changes quotes in
# its SVG attributes (' becomes a typographic quote), which would break a string argument.
.ms_state <- new.env(parent = emptyenv())
.ms_state$widgets <- 0L
.next_widget_id <- function() {
  .ms_state$widgets <- .ms_state$widgets + 1L
  .ms_state$widgets
}
.box_id <- function(k) paste0("ms-details-", k)

# tooltip and onclick for each row of d (columns mid, year, group)
.add_interactivity <- function(d, box_id = NULL) {
  ms <- as.data.frame(milestone())
  ms <- ms[match(d$mid, ms$mid), ]
  au <- get_milestone_authors(unique(d$mid))
  au_str <- if (nrow(au)) {
    name <- trimws(paste(ifelse(is.na(au$givennames), "", au$givennames), au$lname))
    tapply(name, au$mid, paste, collapse = ", ")
  } else character(0)
  authors <- unname(au_str[as.character(d$mid)])
  esc <- function(x) htmltools::htmlEscape(ifelse(is.na(x), "", x))
  d$tooltip <- sprintf(
    "<b>%s</b> &nbsp; %s<br/>%s%s",
    esc(ms$date_from), esc(ms$tag),
    ifelse(is.na(authors), "", paste0("<i>", esc(authors), "</i><br/>")),
    esc(ms$location))
  d$onclick <- if (is.null(box_id)) NA_character_ else
    sprintf("showMilestone(%d, %d)", as.integer(d$mid), as.integer(box_id))
  d
}

# the full entries, as HTML, named by mid
.milestone_details <- function(mids) {
  ms <- milestone()
  ms <- ms[match(sort(unique(mids)), ms$mid), ]
  include <- c("authors", "keywords", "subjects", "aspects", "media", "references")
  html <- vapply(seq_len(nrow(ms)), function(i)
    .format_html_milestone(ms[i, ], include, show_images = TRUE), character(1))
  stats::setNames(as.list(html), ms$mid)
}

# turn the ggplot into a girafe widget; with a box for the details, as a browsable tagList
.girafe_milestone <- function(p, d, box_id, n_groups) {
  w <- ggiraph::girafe(
    ggobj = p, width_svg = 10, height_svg = max(3.5, 1.6 + 0.9 * n_groups),
    options = list(
      ggiraph::opts_hover(css = "stroke:black;stroke-width:1.5px;fill-opacity:1;"),
      ggiraph::opts_hover_inv(css = "opacity:0.25;"),
      ggiraph::opts_tooltip(
        css = paste("background:white;color:black;padding:6px 8px;",
                    "border:1px solid #999;border-radius:4px;",
                    "font-family:sans-serif;font-size:12px;max-width:320px;"),
        opacity = 0.95, use_fill = FALSE),
      ggiraph::opts_zoom(min = 1, max = 6),
      ggiraph::opts_selection(type = "none"),
      ggiraph::opts_sizing(rescale = TRUE)))
  if (is.null(box_id)) return(w)

  details <- .milestone_details(d$mid)
  box <- .box_id(box_id)
  css <- gsub("#BOX", paste0("#", box), "
    #BOX { border: 1px solid #ccc; border-radius: 6px; padding: 10px 14px;
           margin-top: 8px; background: #fafafa; font-size: 0.95em; }
    #BOX .milestone-header .date { font-weight: bold; margin-right: .5em; }
    #BOX .milestone-header .tag  { display: block; font-size: 1.15em;
                                   font-weight: bold; margin-top: .3em; }
    #BOX h3 { font-size: 1em; margin: .6em 0 .2em 0; }
    #BOX img { max-width: 100%; height: auto; }", fixed = TRUE)
  js <- paste0(
    "window.MILESTONES = Object.assign(window.MILESTONES || {}, ",
    jsonlite::toJSON(details, auto_unbox = TRUE), ");\n",
    "function showMilestone(mid, k) {\n",
    "  var el = document.getElementById('ms-details-' + k);\n",
    "  el.innerHTML = window.MILESTONES[mid] || '<p>No details for milestone ' + mid + '</p>';\n",
    "  el.scrollIntoView({behavior: 'smooth', block: 'nearest'});\n",
    "}\n")
  htmltools::browsable(htmltools::tagList(
    htmltools::tags$style(htmltools::HTML(css)),
    w,
    htmltools::div(id = box, htmltools::tags$p(htmltools::tags$em(
      "Click a point in the plot to see the full milestone entry here."))),
    htmltools::tags$script(htmltools::HTML(js))
  ))
}
