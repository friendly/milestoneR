# Framing the site: an R companion to the Milestones Project

Recorded 2026-12-19, from an idea of MF's. The README opening was
rewritten this way on 2026-12-20; the rest has not changed yet.

## The idea

Call the milestoneR site

> **An R Companion to Milestones in the History of Data Visualization and Thematic Cartography**


The original Milestones website should be back up eventually. The milestoneR site is then its
companion, not a replacement for it.

The framing has two uses:

1. **Promote the site** in its own right.
2. **Call for wider participation** in the project.

**Goal:** make the Milestones Project *come alive, live on and grow*.

## What's there now

| Where | Present wording |
|---|---|
| `DESCRIPTION` Title | "Access the Database of the Milestones Project" |
| `README.Rmd` (the site's home page) | "The main goal of the `milestoneR` package is to provide R access to the database tables used in the Milestones Project" |
| `_pkgdown.yml` | no `home:` title or description, and no link to the nomination form |

These describe access to a database. The new framing is about the project and its future, and
participation is already possible: the nomination form and contributor guide
([`new-milestones-items.md`](new-milestones-items.md)) and the tasks in
[`help-wanted.md`](help-wanted.md).

## Suggestions (not decided)

The three parts of the goal could organize the home page and any announcement:

- **Come alive:** explore the history in R: search, plots, the interactive article, and
  perhaps the timeline (`dev/interactive-timeline.md`).
- **Live on:** the data are in open, editable YAML files under a CC BY 4.0 license, not tied to
  one server or application.
- **Grow:** nominate a milestone, find or improve images, check the data. This fits the
  theme "Writing the Modern History of Data Visualization".

Places to change:

- [x] (2026-12-20) `README.Rmd`: new heading and opening paragraphs.
- [ ] `README.Rmd`: a "Take part" section near the top. Not yet: MF isn't ready to announce it.
- [ ] `_pkgdown.yml`: `home:` title and description; a navbar or sidebar link to the
  contributor guide and nomination form.
- [ ] `.github/CONTRIBUTING.md`: open with the same framing.
- [ ] An announcement or blog post, once the pieces are in place.

## To decide

- [x] The full title: settled 2026-12-20, as above.
- [ ] Does the title apply to the site only, or to the package `Title` too? 0.4.2 is waiting at
  CRAN, so a change to `DESCRIPTION` would go in a later version.
- [ ] What the companion site does, and what is left to the original site when it is back.
- [ ] When to promote it: for example after CRAN acceptance, or when the original site is back.
