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
request) has images linked to 168 of the milestones, often at higher resolution.

**Task:** for each of those milestones, compare the current image(s) with the candidates from
the old collection and judge whether a candidate is a real improvement: higher resolution,
a better scan, the whole graphic rather than a detail. A script will produce the starting
table (milestone, current images, candidates, pixel sizes); the work is judging the images
by eye and adding a decision and a short note.

## 2. Find images for milestones that have none

81 milestones have no image, and the old collection covers only 9 of them.

**Task:** for the other 72, look for a good image of the original graphic, in digital
library collections (e.g. David Rumsey Map Collection, Gallica, Library of Congress,
Internet Archive, Wellcome Collection) or in the project's own folders of scans. Record
where each image comes from. Some milestones are ideas or methods rather than a single
graphic; note those, rather than force an image.

## 3. Sources and rights for the images

Before images are published in a new home (a GitHub repository, and an archived copy on
Zenodo), each needs a known source and permission to republish. Images from public
collections are usually fine with credit; scans from modern books may not be.

**Task:** for each image chosen in tasks 1 and 2, record the source (collection, item URL or
call number, or book and page) and the terms of reuse (public domain, a licence, or
"needs permission").

## 4. A country for each milestone

Milestones have a free-text `location` (e.g. "Paris", "London, England"); 29 have none.
`vignette("visualizing-milestones")` derives a country from it ad hoc.

**Task:** assign a country (as of the milestone's date, or the modern one; to be decided
first) to every milestone, including the 29, from the description and references.

## 5. Data checks

Small problems found so far, a list to work through and to add to:

- References that don't belong to their milestone. Abbott's *Flatland* (1884), wrongly
  listed for Halley's 1701 contour map and two others, has been fixed; there may be more
  like it.
- Dates that look wrong, e.g. Ptolemy's latitude/longitude milestone (`90Ptolemy`) is dated
  90; his *Geography* is usually dated about AD 150.

(Fixed in December 2026: leftover HTML codes in the text, author birth and death dates, and
the old image-collection keys `150Ptolemy` and `1989Wills`, which are the milestones now
keyed `90Ptolemy` and `1989Craig`.)

**Task:** report each problem with the milestone key and the proposed fix, rather than editing
the data files directly.

## How to record results

One CSV file per task (in a spreadsheet is fine), with one row per milestone or image and
the milestone key as the first column. For tasks 1–3, for example:

| key | current_image | candidate | width | height | source | rights | decision | note |
|---|---|---|---|---|---|---|---|---|
| 1836Angeville | ... | ... | 2400 | 1800 | Gallica, ark:/... | public domain | replace | sharper, full map |

Contributors who do a substantial part of this work will be credited in the package.
