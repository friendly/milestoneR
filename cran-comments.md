## Resubmission

This is a resubmission of milestoneR (0.4.2, submitted 2026-12-01), now version 0.5.1.
Version 0.5.0, sent on 2026-12-29, did not go through; this version replaces it.
In response to the review (Leonie Gamer):

* `\dontrun{}` is removed from all examples. They all run, each in well under 5 seconds.
  The one example that read a folder not in the installed package now first writes that
  folder to `tempdir()`.

* The vignette "Visualizing Milestones" now resets `par()` after changing it
  (`op <- par(...)` ... `par(op)`). No other example, vignette or function changes
  `par()`, `options()` or the working directory.

The version also has new functions developed since the first submission (plots of
milestones over time and of authors' lives) and corrections to the data, some of them since 0.5.0; see NEWS.md.

## Test environments

* local Windows 11 x64, R 4.6.2 (2026-10-29 ucrt)
* win-builder (R-devel, 2026-12-27 r91164 ucrt)

## R CMD check results

0 errors | 0 warnings | 1 NOTE (win-builder only; local check: 0 notes)

* This is a new submission.

* Possibly misspelled words in DESCRIPTION: 'Sigal', 'Harnanansingh'. These are the names
  of the co-authors of the cited paper (Friendly, Sigal and Harnanansingh, 2015), and are
  spelled correctly.


## Reverse dependencies

None (new package).

## Comments

milestoneR provides the database of the Milestones Project, a collection of nearly 300
events in the history of thematic cartography, statistical graphics and data
visualization, with functions to search, print and classify them.

The project's website, <https://www.datavis.ca/milestones/>, was down for a time after a
server move. It is back online, and its URLs in the package pass the URL check (also with
R's curl using OpenSSL).
