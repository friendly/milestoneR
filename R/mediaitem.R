#' Retrieve the `mediaitem` table from the milestones database
#'
#' The `mediaitem` table gives each link or image used in displaying the milestones items
#'
#' @return Returns a tibble of the `mediaitem` table
#' @details
#'
#'  The fields in the `mediaitem` table are:
#' \describe{
#'    \item{`miid`}{mediaitem id, a numeric vector}
#'    \item{`type`}{type, a character vector, with values `link`, `image`}
#'    \item{`url`}{URL to reference this item in the milestones application}
#'    \item{`title`}{a character vector}
#'    \item{`caption`}{a character vector}
#'    \item{`source`}{a character vector}
#'    \item{`mid`}{milestones id to which this is attached, a numeric vector}
#' }
#'
#' For `type=="link"`, these give a standard HTML reference in the `url` field.
#' For `type=="image"`, the `url` field references the image in the milestones website.
#'
#' @importFrom utils data
#' @export
#'
mediaitem <- function() {
  .mediaitem.env <- new.env()
  data(mediaitem, package = 'milestoneR', envir = .mediaitem.env)
  .mediaitem.env$mediaitem
}

#' Media item data from the Milestones Project
#'
#' A dataset containing links and images used in displaying milestone items.
#'
#' @format A data frame with 600 rows and 8 variables:
#' \describe{
#'   \item{miid}{mediaitem id, a numeric vector}
#'   \item{type}{type (link or image), a character vector}
#'   \item{url}{URL to the media item, a character vector}
#'   \item{title}{title or caption, a character vector}
#'   \item{caption}{caption text, a character vector}
#'   \item{source}{source of the media, a character vector}
#'   \item{mid}{milestone id to which this is attached, a numeric vector}
#'   \item{type2}{secondary type classification, a character vector}
#' }
#' @source The database of the Milestones Project (website:
#'   `https://www.datavis.ca/milestones/`). See Friendly, Sigal & Harnanansingh (2015),
#'   <https://friendly.github.io/papers/MilestonesProject.pdf>.
"mediaitem"

