#' Keyword data from the Milestones Project
#'
#' Retrieve the `keyword` table containing keywords or terms attached to
#' milestone items as a free-form classification.
#'
#' @return A data frame with 335 rows and 2 variables:
#' \describe{
#'   \item{kid}{keyword id, a numeric vector}
#'   \item{name}{keyword name, a character vector}
#' }
#'
#' @details
#'  This is a free-form classification listing keywords or terms attached to
#'  milestone items. Use [milestone2keyword()] to link milestones
#'  to their keywords.
#'
#' @source The database of the Milestones Project (website:
#'   <https://www.datavis.ca/milestones/>). See Friendly, Sigal & Harnanansingh (2015),
#'   <https://friendly.github.io/papers/MilestonesProject.pdf>.
#' @seealso [milestone2keyword()]
#' @importFrom utils data
#' @export
#'
#' @examples
#' # Get all keywords
#' kw <- keyword()
#'
#' # Find keywords containing "chart"
#' subset(kw, grepl("chart", name, ignore.case = TRUE))
#'
keyword <- function() {
  .keyword.env <- new.env()
  data(keyword, package = 'milestoneR', envir = .keyword.env)
  .keyword.env$keyword
}

#' @name keyword-data
#' @rdname keyword
#' @format A data frame. See [keyword()] for details.
NULL
