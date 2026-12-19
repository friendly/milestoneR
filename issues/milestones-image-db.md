# Milestones image database: plan

Status: **planning only** (draft 2026-11-30). No package changes until 0.4.2 is on CRAN.
Tracked in `issues/TASKS.md` under "New ideas → Milestones image database".

## Goal

Bring the images and their descriptions from the old IMatch 3.6 database into a form that
milestoneR (and whatever replaces the datavis.ca web app) can use:

1. More and better images for the milestones: images for milestones that have none, and
   higher-resolution versions of the images already in `mediaitem`.
2. Image metadata (caption, who, when, where, keywords, reference) kept with the images in an
   open format, instead of in IMatch, which current versions can no longer read.
3. A home for the image files that doesn't depend on the datavis.ca server.

## What has been done (January 2026)

The IMatch 3.6 database has already been extracted to
`C:\Dropbox\Documents\milestones\iMatch-export\`. The process is in
`imatch-db-conversion.md`, and an analysis of the database files is in `imatch-contents.md`.

| Step | Script | Output |
|---|---|---|
| Categories from the UTF-16 `.imcs` export | `extract_categories.R` | `imatch-categories.csv` (74 categories), `imatch-category-images.csv` (1,163 assignments) |
| Metadata from the SQLite `mstonecombined2.imd4` | `extract_metadata.R` | `imatch-decoded-metadata.csv` (1,250 records) |
| Match records to image files | `match_metadata_extended.R` | `imatch-matched-extended.csv` (1,250 records, with `matched_path`, `match_method`) |
| Deduplicate, `images/` folder only | `deduplicate_metadata.R` | `imatch-images-metadata-unique.csv` (390 records) |

Metadata fields: `Title`, `Caption`, `Keywords`, `Who`, `When`, `Where`, `Reference`,
`BibtexKey`, `Target`, `Webref`. Category tree: Cartography (364 images), Statistical Graphs
(506), Diagrams (104), Portraits (125), Statistical Tables (24), Statistical Albums (8),
Other (30).

Image files: `C:\Dropbox\Documents\milestones\images\` (about 2,560 files in subfolders), plus
the older `IMatch Databases v3.6\` folders (`Milestones Offline`, `Milestones Web`,
`Combined Old`).

The 2026-01 work ended with suggestions for moving the metadata into a DAM program (Tropy,
digiKam, Omeka, Piwigo) via ExifTool/XMP. Nothing was imported.

## Survey: how the IMatch records link to milestoneR (2026-11-30)

There are two ways to link an IMatch record to a milestone:

- **`Webref` anchors.** 272 records have a `Webref` like
  `/SCS/Gallery/milestone/sec5.html#1836Angeville`. The anchor is the milestone's key, the
  same as the file names in `data-raw/yaml/milestones/` (e.g. `1836Angeville.yaml`). Of the
  141 distinct anchors, 139 match a YAML file; the two that don't are `150Ptolemy` and
  `1989Wills`. Both are renamed milestones (checked 2026-12-09): `150Ptolemy` is
  `90Ptolemy` (mid 8; same caption, same `ptolemy-map.jpg`; the old static gallery dated it
  150, the database deliberately as the range 90-150), and `1989Wills` is
  `1989Craig` (mid 262, "Interactive maps"; same caption, same `Regard2.jpg`). Map them
  when matching.
- **`BibtexKey`.** 1,142 records have one; of 237 distinct keys, 109 are in
  `reference()$bibtexkey`, which leads to milestones through `milestone2reference()`. Some
  keys are placeholders (`nobibitem`, `Brahe:1602 nobibitem`).

Results:

- 580 of the 1,250 IMatch records link to a milestone by one route or the other; 520 of
  these have a matched image file.
- These reach **168 of the 297 milestones** (139 through anchors, 112 through BibTeX keys).
- milestoneR has 394 image `mediaitem`s for 216 milestones; **81 milestones have no image**.
  Only **9** of those 81 are reached by an IMatch record, so IMatch mostly adds alternatives
  for milestones that already have images, not images for the ones without.
- Matching `mediaitem` file names (`.../uploads/images/<file>`) to IMatch file names finds
  only 66 of 394; the web images were renamed or resized, so names alone won't do.
- The other ~670 IMatch records are not milestones: other `Webref`s point to the old SCS
  *Gallery of Data Visualization* pages (`bright-ideas.html`, `lie-factor.html`,
  `historical.html`, ...), and many have no `Webref` at all (portraits, tables, extra views).

The survey scripts are throwaway; redo them as `dev/image-db/survey.R` when this starts.

## Decisions to make

1. **Scope.** Only images that belong to milestones, or the whole IMatch collection
   (including the Gallery of Data Visualization and portraits)? The package should hold only
   the first; the whole collection could be a separate data set or repo.
2. **Where the image files live.** Candidates:
   - A GitHub repo (e.g. `friendly/milestones-images`), served by GitHub Pages or raw URLs.
     Free and versioned, but repos should stay under ~1 GB, and large TIFFs don't belong
     there.
   - Zenodo, for an archived, citable copy (DOI) of the full-resolution set.
   - Keep `datavis.ca/milestones/uploads/images/` as is, for now.

   Probably: web-size images (e.g. ≤ 1600 px) in a GitHub repo, full resolution on Zenodo.
   Not in the R package: CRAN's size limit is 5 MB.
3. **Metadata format.** Options: one row per image in a CSV; one YAML file per image; or
   images listed in each milestone's YAML file under `media:` (as now), with extra fields.
   Since the YAML milestone files are meant to become the source of the data (see
   `issues/TASKS.md`, Data), extending `media:` with the IMatch fields (caption, who, when,
   where, credit/source, resolution) keeps one source of truth.
4. **Rights.** For each image: the source (library, archive, book scan) and whether it can be
   republished. `Reference` covers part of this for 277 of the 390 unique records. Images
   from David Rumsey, Gallica, the Library of Congress and other public collections are
   usually fine with credit; scans from modern books may not be. Images with unclear status
   stay in the collection, flagged "needs rights before further use".

## Plan (phases)

1. **Survey (no package changes).**
   - [ ] Script `dev/image-db/survey.R`: the linkage numbers above, plus image sizes
     (pixel dimensions, file size) for the matched files and for the current
     `mediaitem` images on datavis.ca.
   - [ ] Table of candidate upgrades: for each milestone, its current web image(s) and the
     IMatch images linked to it, with resolutions. Look at a sample by eye to judge how
     many are real upgrades.
   - [ ] List the 72 milestones with no image that IMatch doesn't cover either; check
     `C:\Dropbox\Documents\milestones\` subfolders (e.g. `DuBois`, `Guerry`, `Langren-KBR`,
     `Mendeleev`) for images by hand.
   - [ ] Resolve `150Ptolemy`, `1989Wills`, and the `nobibitem` keys.
2. **Decide** the four questions above; write the decisions here.
3. **Build the image set** (after 0.4.2 is on CRAN).
   - [ ] Choose one image per (milestone, view); export at web size; name files by
     milestone key, e.g. `1836Angeville-1.jpg`.
   - [ ] Write the metadata into the milestone YAML files (`media:`), with the new URLs.
   - [ ] Publish the images (repo / Zenodo).
4. **Package changes** (a later release).
   - [ ] `mediaitem` gains the new fields; `print_milestone()` shows caption and credit.
   - [ ] `vignette("finding-graphs")`: images from the new home, not datavis.ca.
   - [ ] Possibly `milestone_images(mid)` to list (or download) the images for a milestone.

## Related

- `issues/TASKS.md`: Data (rebuild `data/` from YAML), "New milestones items & images".
- `R/milestones-yaml.R`: image URLs under `http://datavis.ca/milestones/uploads/images/` are
  written as a `file:` field in the YAML export.
- `dev/future-enhancements.md` §8: `fetch_media()` (download/cache images, handle broken
  links).
