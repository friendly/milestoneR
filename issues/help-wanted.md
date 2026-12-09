# milestoneR: help wanted

Tasks that someone could take on alone, without deep knowledge of the package. Most need
some familiarity with the history of data visualization, care with sources, and a
spreadsheet; a few need some R. Ask before starting one, so that two people don't do the
same work.

Background: the package holds 297 milestones in the history of data visualization, from
the old Milestones Project database (<https://www.datavis.ca/milestones/>). Each milestone
has a YAML file in `data-raw/yaml/milestones/`, named by its key (e.g. `1836Angeville.yaml`),
which is the easiest place to read one. In R, `print_milestone(mid)` shows one milestone in full.

## 1. Better images for the milestones

216 milestones have images (`mediaitem()`), many of them small web versions. An older image
collection (an IMatch database, now exported to CSV with the image files; access on
request) has candidate images for 152 of the milestones, often at higher resolution.

**Task:** for each of those milestones, compare the current image(s) with the candidates from
the old collection and judge whether a candidate is a real improvement: higher resolution,
a better scan, the whole graphic rather than a detail. The work is judging the images by eye
and adding a decision and a short note.

**Ready (2026-12-09):** a "task 1 kit", shared by Dropbox link (ask Michael): the starting
table `task1-candidates.csv` (414 candidate images for 152 milestones, with the current
images and pixel sizes), and a folder per milestone with its current and candidate images
side by side; its `README.md` explains the columns and suggests values for `decision`.
Made by `dev/make-image-review-kit.R`.

This is a big job, and can be done in stages. Some way of keeping track of what has been done,
what's unnecessary or a new image would be too large, ... should be created in `issues/` for tracking this work:
now [`image-review.md`](image-review.md). See: How to record results (below)

## 2. Find images for milestones that have none

81 milestones have no image, and the old collection covers only 9 of them.

**Task:** for the other 72, look for a good image of the original graphic, in digital
library collections (e.g. David Rumsey Map Collection, Gallica, Library of Congress,
Internet Archive, Wellcome Collection) or in the project's own folders of scans. Record
where each image comes from. Some milestones are ideas or methods rather than a single
graphic; note those, rather than force an image.

## 3. Sources and rights for the images

Each image should have a known source and terms of reuse. Images from public collections
are usually fine with credit; scans from modern books may not be. An image whose status is
unclear stays in the Milestones collection, flagged "needs rights before further use"
(e.g. before it is republished elsewhere or in print).

**Task:** for each image chosen in tasks 1 and 2, record the source (collection, item URL or
call number, or book and page) and the terms of reuse (public domain, a licence), or flag
it "needs rights before further use".

## 4. A country for each milestone

Milestones have a free-text `location` (e.g. "Paris", "London, England"); 29 have none.
`vignette("visualizing-milestones")` derives a country from it ad hoc.

**Task:** assign a country (as of the milestone's date, or the modern one; to be decided
first) to every milestone, including the 29, from the description and references.

## 5. Data checks

Small problems found so far, a list to work through and to add to:

- References that don't belong to their milestone. Abbott's *Flatland* (1884) was wrongly
  listed for Halley's 1701 contour map and two others, through a bug in the old admin pages;
  all its cases are fixed, and the lost references restored (see `dev/data-fixes.md`).
  Other wrong references, from other causes, may remain.

(Fixed in December 2026: leftover HTML codes in the text, author birth and death dates, and
the old image-collection keys `150Ptolemy` and `1989Wills`, which are the milestones now
keyed `90Ptolemy` and `1989Craig`.)

**Task:** report each problem with the milestone key and the proposed fix, rather than editing
the data files directly.

**Status**: These have largely been resolved (2026-12-09, merged into `master` in commit
3cdc099; details in `dev/data-fixes.md`), except for the 37 references that no milestone
cites. Some may be lost links, others were probably kept for a reason; they are left for
now (a planned `uncited-refs` branch).

## How to record results

One CSV file per task (in a spreadsheet is fine), with one row per milestone or image and
the milestone key as the first column. For tasks 1–3, for example:

| key | current_image | candidate | width | height | source | rights | decision | note |
|---|---|---|---|---|---|---|---|---|
| 1836Angeville | ... | ... | 2400 | 1800 | Gallica, ark:/... | public domain | replace | sharper, full map |

Contributors who do a substantial part of this work will be credited in the package.
