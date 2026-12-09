# Where things are

A guide to the parts of the Milestones Project and where to find them, for people working
on it (December 2026). Some of these are private; ask MF for access.

## The R package: milestoneR

| What | Where | Access |
|---|---|---|
| Source code | <https://github.com/friendly/milestoneR> | public |
| Documentation site | <https://friendly.github.io/milestoneR/> | public |
| Install (development version) | <https://friendly.r-universe.dev/milestoneR> | public |
| CRAN | 0.4.2 submitted 2026-11-30, awaiting review | |

Inside this repository:

| What | Where |
|---|---|
| The data, as R tables | `data/*.RData`; in R, `milestone()`, `authors()`, `reference()`, `mediaitem()`, ... |
| The data, as editable text | `data-raw/yaml/`: one YAML file per milestone (`milestones/<key>.yaml`), plus `authors.yaml`, `references.yaml`, `vocabulary.yaml` |
| The original database tables | `data-raw/*.csv`, exported from the website's MySQL database |
| **Corrections** to the data | `data-raw/fix-data.R`; what was fixed and why: `dev/data-fixes.md` |
| Tasks, and tasks for helpers | `issues/TASKS.md`, `issues/help-wanted.md` |
| Plan for the image collection | `issues/milestones-image-db.md` |

Each milestone has a **key**, e.g. `1786Playfair`: its slug in `milestone()`, the name of its
YAML file, and the anchor the old website used for it.

## The website: www.datavis.ca/milestones

| What | Where | Access |
|---|---|---|
| The live site | <https://www.datavis.ca/milestones/> | offline since 2026-12-02 (taken down for security; see below) |
| Source code (PHP, MySQL) | <https://github.com/friendly/milestones> | MF, Derek |
| Database dump | from Michael | on request |
| New hosting | a Cloudflare project; Derek Harnanansingh is porting the site | MF, Derek |

The site and the R package share the same data. The fixes in `data-raw/fix-data.R` apply
to the website's database too, and are listed one by one in `NEWS.md` under "Data fixes".

**Security.** On 2026-12-02 a web shell was found among the site's uploaded images
(`uploads/images/in.php.jpg`), probably uploaded through the old MoxieManager file manager.
It has been deleted from the `friendly/milestones` repository, but is still in its git
history and in older backups of the site. Don't deploy the old site, or its backups, as
they are.

## Images

There are two collections of images.

**1. The website's images** (the "current" images): the files the website shows, listed in
`mediaitem()` in R (`type == "image"`).

* In `uploads/images/` of the `friendly/milestones` repository: 1,362 files, many of them
  small web versions. (In `mediaitem()`, their URLs start with
  `http://datavis.ca/milestones/uploads/images/`; in the YAML files, they are given as
  `file:` paths relative to that folder.)

**2. The older image collection** (IMatch): images collected before the database existed,
often at higher resolution, catalogued with the program IMatch 3.6 (which current versions
of IMatch can no longer read).

* The image files: about 2,600 files (3.9 GB) in Michael's Dropbox
  (`Documents/milestones/images/`), plus older folders (`IMatch Databases v3.6/`, 3.7 GB).
* The catalogue, exported to CSV: `Documents/milestones/iMatch-export/` (27 MB): 1,250
  records with title, caption, who, when, where, reference, BibTeX key and a link to the
  website page; how it was made is in `imatch-db-conversion.md` there. 520 records, 410
  image files (661 MB), link to 152 milestones.
* Two old keys in that catalogue differ from the package: `150Ptolemy` is `90Ptolemy`, and
  `1989Wills` is `1989Craig`.

**For task 1** in `help-wanted.md` (better images), the images needed are gathered in a
"task 1 kit", **shared by Dropbox link** (ask MF): for each of 152 milestones, a folder with
its current website images and its candidates from the IMatch collection side by side
(694 MB), the starting table `task1-candidates.csv`, the IMatch catalogue, and a `README.md`.
It is made by `dev/make-image-review-kit.R`, and can be rebuilt as the data change.

The source and terms of reuse of many images are not yet recorded (task 3 in
`help-wanted.md`). Images with unclear status stay in the collection, flagged "needs
rights before further use". The plan is a new home for the chosen images (a GitHub
repository, and an archived copy on Zenodo?); see `issues/milestones-image-db.md`.

## Other places

* References: the BibTeX entries for the milestones are in `references.yaml` (and
  `reference()`); Michael's own bibliography files are not part of the project.
* Papers about the project: listed in the README of `milestoneR`, with links.
