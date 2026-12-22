# Publishing the data to the Milestones website

How corrections and additions in this repository get to the Milestones website on
Cloudflare, which Derek Harnanansingh (Arietis Software) is building ("Plan: datavis.ca
and Milestones on Cloudflare", Dec 10, 2026, Part 2). Written 2026-12-22, with MF's
decisions below; **all of it is open to discussion with Derek**, who knows what suits the
build.

## What the plan says now

* The site is built as static pages from two places: the milestone data in
  `friendly/milestoneR`, `data-raw/yaml/`, and the images in `friendly/milestones`,
  `uploads/`.
* "A merge in either repository rebuilds and publishes the site. ... You edit a YAML file or
  add an image in GitHub, check the preview, and merge."
* Question 2 of the plan, answered in the draft note to Derek: yes, `data-raw/yaml/` is the
  master copy of the data.

## Why that doesn't fit this repository

1. **Work here goes straight to master**, without pull requests: package code, tests,
   pkgdown builds (`docs/`) and data fixes. There is no merge step and no preview, so with
   the plan as written every push that touches `data-raw/yaml/` would publish at once. Since
   Dec 1 that would have been 14 publishes, some of them part-way through a set of
   corrections.
2. **Publishing should be a decision:** "the data are in a good state; update the site now",
   at times MF chooses, not a side effect of package work.
3. **The YAML files are generated, for now.** The corrections are made by
   `data-raw/fix-data.R` in `data/`, and `data-raw/export-yaml.R` writes the YAML from
   `data/`. A YAML file edited by hand in GitHub, as the plan describes, would be overwritten
   by the next export. This changes once `data/` is rebuilt from the YAML (TASKS, "Data");
   until then the YAML must not be edited directly.
4. **Two repositories, one site:** the site's build would fetch data from a second repository
   at build time, so what is live depends on the state of `milestoneR` master at that moment,
   and the site's own repository has no record of which data it shows.

## Proposal: publish by a pull request to the site's repository

The site builds only from its own repository, `friendly/milestones`, which holds a copy of
the data. When MF wants the site updated, a pull request is opened from here that updates
that copy:

```
milestoneR (master)                       friendly/milestones
  fix-data.R -> data/ -> data-raw/yaml/  ──PR──>  data/yaml/   (copy, never edited there)
                                                  uploads/     (images, edited there)
                                                       │
                                          PR: Cloudflare preview build
                                          merge: the live site is rebuilt
```

1. MF runs **"Publish site data"** from here, when he chooses: a GitHub Actions workflow in
   `milestoneR` run by hand (the Actions tab, or `gh workflow run publish-site-data`).
   
2. It **checks the data first** and stops if anything fails: the tests in
   `tests/testthat/test-data.R` and the YAML round trip (`read_milestones_yaml()` gives the
   package tables back), plus checks for what the site needs (every file in `file:` exists in
   `uploads/`, valid UTF-8, no HTML entities).
   
3. It **copies `data-raw/yaml/`** to `data/yaml/` on a new branch of `friendly/milestones`
   (e.g. `data-2026-12-22`), with a small `data/yaml/SOURCE.yml` giving the `milestoneR`
   commit, date and package version the copy came from.
   
4. It **opens a pull request** there. Its description lists what changed: the number of
   milestones, authors and references added, changed and removed, and the new entries under
   "Data fixes" in `NEWS.md` since the last publish.
   
5. **Cloudflare builds a preview** of the pull request, as for any change to the site.

6. MF looks at the diff and the preview, and **merges: the site is updated.** Or closes the
   pull request, and nothing changes.

### Why this way

* **A decision, with a preview.** Nothing is published by package work; MF says when, sees the
  result, then merges, as Derek's plan intends.
* **A readable diff.** The pull request shows only the data that changed, file by file, not
  the package's code or `docs/`.
* **The site's repository is complete.** Its builds don't depend on another repository, it
  records exactly which data went live and when, and going back is reverting a merge.
* **Simpler for Derek.** The build reads `data/yaml/` from its own repository, beside
  `uploads/`; no cross-repository fetch or webhook.

### The rules that go with it

* The data are edited **only in `milestoneR`**. `data/yaml/` in `friendly/milestones` is a copy:
  a note in its README, and a check in the site's build or a CODEOWNERS rule, so that a change
  there that didn't come from a "Publish site data" pull request is caught.
  
* Images are edited **only in `friendly/milestones`**, `uploads/`, by pull request there.
  A milestone that refers to a new image is published after the image is merged (the check
  in step 2 catches a missing file).
  
* The site's build should also validate the data (required fields present, keys unique,
  every link to an author or reference resolves) and fail with a clear message, so a bad
  copy can't go live.

## Decisions

MF's decisions (2026-12-22), open to discussion with Derek:

1. **This model: a pull request to `friendly/milestones`, opened when MF chooses**, not a
   rebuild from `milestoneR` master on every push. (A middle way, a `site-data` branch in
   `milestoneR` that the site builds from, was considered; its pull requests would show every
   code change too.)

2. **A GitHub Action** in `milestoneR`, run by hand: the same every time, and it runs the
   checks in a clean R. It needs a token that can push to `friendly/milestones` and open pull
   requests there (a fine-grained personal access token or a GitHub App, limited to that
   repository), stored as a secret in `milestoneR`. (The other way, a local R script using
   `gh`, needs no token but a clone of `friendly/milestones` on MF's machine.)

3. **Which branch of `friendly/milestones`** the pull requests go to (it has `master`,
   `staging` and `production`): **open, for Derek**, who decides how the branches map to the
   preview and the live site.

4. **Where the period and page text lives: open, for Derek.** The text is not in
   `friendly/milestones` (it has only the page templates, e.g.
   `includes/templates/content/introduction.tpl.htm` with a `{PAGE_CONTENT}` slot) but in two
   tables of the MySQL dump Derek already has (`app_0121-nousers.sql`):
   * `groups`: the 8 periods, each with a heading (e.g. "1850-1899: Golden Age of data
     graphics") and a description;
   * `page`: 5 pages, Timeline (the home page), Introduction, Milestones Project, Varieties
     of Data Visualization, and Related Resources.

   It is HTML, with some double-encoded characters (`Ã¨` for `è`), inline styles on the
   home page, citations as links to `index.php?page=references&cite=...`, and, in Related
   Resources, many outside links that are probably dead by now. Converting it to Markdown in
   files is easy to script. Where the files go (`friendly/milestones`, edited there, or
   `data-raw/yaml/pages/` here, if the package should use them too) is for Derek to suggest.

5. **The first publish.** The site's first build should use a pull request like this one,
   after the clean-ups promised in the note to Derek (paragraphs, citation keys, TeX
   quotes in descriptions), so the site starts from corrected data.

## Later

* When `data/` is rebuilt from the YAML (TASKS, "Data"), the YAML becomes the file to edit,
  by MF or by contributors through pull requests to `milestoneR` (`.github/CONTRIBUTING.md`).
  The publishing step stays the same.
  
* The same pull request could carry the timeline data or other files generated from the
  data, if Derek would rather not generate them in the site's build.
