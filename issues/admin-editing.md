# Editing the milestones: an admin app, and a record view in the package

Design note, 2026-12-20. Part 1, `milestone_record()`, is done (branch `milestone-record`);
the app is not started.

## The problem

The old Milestones website had admin pages (phpMyAdmin and the site's own forms) for
adding and editing milestones, authors, references, keywords and images in the MySQL
database. Those are gone. The data now live in the YAML files in `data-raw/yaml/`, which can
be edited by hand from the templates in `data-raw/templates/`, but that is slow and easy to
get wrong.

## The approach: git is the database

The YAML files in git, on GitHub, already do much of what the old database did, and more:

- **History:** every change, who made it and when (`git log` of a file, or its *History*
  page on GitHub).
- **Review:** a change can come as a pull request, to be approved before it is merged.
- **Access:** who can edit is set by GitHub's collaborator settings.
- **Checking:** `read_milestones_yaml()` stops with a list of problems (an unknown author,
  reference or keyword, a bad date).

So the editing tool needs no database and no logins of its own. It is a friendly form for
reading and writing the YAML files, with the checks built in.

## Part 1: `milestone_record()` in milestoneR

A one-screen view of a milestone's *record*, for an editor, as distinct from
`print_milestone()`, which gives a reader's view (formatted text, references in full).

- [x] `milestone_record(mid)` (or by slug). Read-only, so it belongs in the package.
  Shows:
  - every field with its stored value: slug, id, dates and `date_label`, tag, description,
    location, aspect, subject, status, `added` and `modified`, note;
  - linked items by their keys: authors, reference keys (with `extra`), keywords, and media
    with their file paths, URLs and sources;
  - credit: `contributors` and the `nomination` link;
  - **flags** for problems: no location, no image, an unknown key, a leftover HTML entity
    or LaTeX markup in the text (e.g. Playfair's 1786 reference has a literal
    `\\emph{...}`), a missing `added` date.
- [x] Returns the record as an R object (a list) with a `print()` method that fits one
  console screen. The admin app uses the same object to fill its form, so the package and
  the app agree on what a record contains.
- [x] Works from the package data, and from a YAML folder (`read_milestones_yaml()`), so an
  editor sees the files as they are now.

As built (2026-12-20), some differences from the plan above:

- From a YAML folder it reads only the milestone's own file and the three shared files, not
  the whole folder with `read_milestones_yaml()`. So a broken file elsewhere doesn't stop
  it, and an unknown key in this file is a flag rather than an error. It also flags a file
  whose name doesn't match its slug.
- Flags also cover: no tag or description, a bad date, no `modified` date, a status other
  than `draft` or `published`. It checks the text of the cited references too, which is
  where the LaTeX is: in the package data, the references of 1603Nautonier, 1679Adams,
  1741Sussmilch, 1786Playfair and 1869Minard. Braces alone are not flagged (BibTeX uses
  them to keep capitals).
- Not flagged: an image without a `source`. All 449 images lack one, so the flag would be
  on 227 of the 297 milestones; that is a task of its own (`help-wanted.md`, rights).
- Also flagged (added the same day): a quotation mark without a partner, and a media item of
  type `link` with a `file:` path. `''` counts as a closing quote, so the old database's
  common `"...''` style is not flagged; that is better fixed all at once in `fix-data.R`
  (about 60 milestones: 43 descriptions, 7 notes, 15 media titles, 1 tag).
- On 2026-12-20, 106 milestones had a flag: 70 no image, 29 no location, 6 no `added`
  date, 5 LaTeX in a reference, 2 unbalanced quotes, 4 links with a file path. The quotes,
  LaTeX and links were fixed on 2026-12-21 (`fix-data.R`, section 8; `dev/data-fixes.md`),
  along with the 85 `''` closing quotes; now 101 milestones have a flag, all for missing
  information (no image, location or `added` date).

## Part 2: the admin app

A Shiny app, run on the editor's own computer against their clone of milestoneR.

1. Start it in R, pointing at a local copy of milestoneR.
2. It lists the milestones, with search. Picking one fills a form: tag, dates, description,
   aspect, subject, location, status, authors, references, keywords, media, note, credit.
3. Authors, references and keywords are chosen from the existing entries, with a button to
   add a new one (to `authors.yaml`, `references.yaml`, `vocabulary.yaml`), as the old
   admin pages did with related tables.
4. **Save** writes the milestone's YAML file, sets `modified` to today, and runs
   `read_milestones_yaml()` on the result; it refuses to save if that finds a problem.
5. The editor commits and pushes, or opens a pull request for MF to approve. Later, a
   button in the app could do this.

**Why local, not hosted:** with no server there are no passwords to keep and nothing for an
attacker to reach. Editors need R and a GitHub account, which suits a small team.

**A web version later?** If several editors need to work without R, a git-based content
editor (e.g. Decap CMS, which saves through GitHub logins) could run alongside the new
website. It adds logins and a public editing page, so only if needed.

**Where it lives:** its own repository, e.g. `friendly/milestones-admin`, so that Shiny and
its other packages stay out of milestoneR (and CRAN). It reads and writes a milestoneR
clone through milestoneR's functions. It holds no secrets, so it need not be private.

**Images:** the app can't upload images until there is a decided home for the image files
(see [`milestones-image-db.md`](milestones-image-db.md)). Until then it records a file name
or URL, its title and its source.

## Order

1. [x] `milestone_record()` in milestoneR (2026-12-20).
2. [ ] App, first version: edit existing milestones only.
3. [ ] App: new milestones (from the template), new authors, references and keywords.
4. [ ] App: images, once their home is decided.

The app works on the YAML files directly, so it does not have to wait until `data/` is
rebuilt from them.

## Related

- [`new-milestones-items.md`](new-milestones-items.md): the nomination process; an accepted
  nomination is what an editor turns into a YAML file.
- `data-raw/templates/`: the templates for a new milestone, author and reference.
- [`TASKS.md`](TASKS.md), "New milestones items & images".
