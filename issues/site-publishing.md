# Publishing the data to the Milestones website

How corrections and additions in this repository get to the Milestones website on
Cloudflare, which Derek Harnanansingh (Arietis Software) is building ("Plan: datavis.ca
and Milestones on Cloudflare", Dec 10, 2026, Part 2). Draft for MF, 2026-12-22; not yet
agreed with Derek.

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
   `milestoneR` run by hand (the Actions tab, or `gh workflow run publish-site-data`), or an
   R script run locally (see the decision below).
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

## Decisions for MF

1. **This model** (a pull request to `friendly/milestones` on demand) or the plan as written
   (the site builds from `milestoneR` master on every push)? A middle way is a `site-data`
   branch in `milestoneR` that the site builds from, updated by a pull request from master;
   but that pull request would show every code change too.
2. **A GitHub Action or a local script?**
   * **Action** (recommended): one button, the same every time, and it runs the checks in a
     clean R. It needs a token that can push to `friendly/milestones` and open pull requests
     there (a fine-grained personal access token or a GitHub App, limited to that
     repository), stored as a secret in `milestoneR`.
   * **Local script** (`data-raw/publish-site-data.R`, using `gh`): no token to manage, but it
     needs a clone of `friendly/milestones` on this machine.
3. **Which branch of `friendly/milestones`** the pull request goes to: it has `master`,
   `staging` and `production`. Derek decides how these map to the preview and the live site.
4. **Where the period and page text lives.** Derek asks for the 8 period introductions and the
   home, introduction, project, varieties and related pages "in your YAML". They are the
   website's text, not package data, so they could live in `friendly/milestones` and be
   edited there (simpler), or in `data-raw/yaml/pages/` here, if the package should use them
   too (e.g. the period introductions in a vignette, or with `define_epochs()`).
5. **The first publish.** The site's first build should use a pull request like this one,
   after the clean-ups promised in the note to Derek (paragraphs, citation keys, TeX
   quotes in descriptions), so the site starts from corrected data.

## To tell Derek

To add to the note in `Derek-notes2.md` (not sent yet), once MF has decided:

> **How data updates reach the site.** I'd rather not have the site rebuild from
> `milestoneR` master: I commit there all the time (package code, docs, partial sets of
> corrections), and the YAML files are generated from the package data for now, so they
> shouldn't be edited directly. Instead, when I want the site updated, I'll open a pull
> request from `milestoneR` to `friendly/milestones` that copies `data-raw/yaml/` into
> `data/yaml/` there, with a file recording which commit it came from. So the site can build
> from its own repository: `data/yaml/` plus `uploads/`. The preview of that pull request is
> where I check the changes, and merging it publishes them. Could your build work that way?
> And which branch should the pull requests go to: `master`, `staging` or `production`?

## Later

* When `data/` is rebuilt from the YAML (TASKS, "Data"), the YAML becomes the file to edit,
  by MF or by contributors through pull requests to `milestoneR` (`.github/CONTRIBUTING.md`).
  The publishing step stays the same.
* The same pull request could carry the timeline data or other files generated from the
  data, if Derek would rather not generate them in the site's build.
