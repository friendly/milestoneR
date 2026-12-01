## Test environments

* local Windows 11 x64, R 4.6.2 (2026-10-29 ucrt)
* win-builder (R-devel, 2026-11-17 r90926 ucrt)

## R CMD check results

0 errors | 0 warnings | 1 NOTE (win-builder only; local check: 0 notes)

* This is a new submission.

* Possibly misspelled words in DESCRIPTION: 'Sigal', 'Harnanansingh'. These are the names
  of the co-authors of the cited paper (Friendly, Sigal and Harnanansingh, 2015), and are
  spelled correctly.

* Possibly invalid URL: https://www.hup.harvard.edu/books/9780674975231 (Status 202).
  The publisher's site returns 202 to automated requests. This link has been replaced by the
  book's DOI (doi:10.4159/9780674259034).

## Reverse dependencies

None (new package).

## Comments

milestoneR provides the database of the Milestones Project, a collection of nearly 300
events in the history of thematic cartography, statistical graphics and data
visualization, with functions to search, print and classify them.

The project's website, <https://www.datavis.ca/milestones/>, was down for a time after a
server move. It is back online, and its URLs in the package pass the URL check (also with
R's curl using OpenSSL).
