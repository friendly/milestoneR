# Image review: tracking

Progress, decisions and open questions for the image tasks in
[`help-wanted.md`](help-wanted.md), starting with task 1, better images for the
milestones. Suggestions for organizing the work differently are welcome: add them under
"Open questions", or open an [issue](https://github.com/friendly/milestoneR/issues).

## Task 1: better images

**Material:** the "task 1 kit", shared by Dropbox link (see
[`where-things-are.md`](where-things-are.md)). It holds `task1-candidates.csv` (414
candidate images from the IMatch collection for 152 milestones) and a folder per
milestone with its current and candidate images. It is built by
[`dev/make-image-review-kit.R`](../dev/make-image-review-kit.R), which can be rerun with a
different layout, columns or subset. Version of 2026-12-09.

**Recording decisions:** in `task1-candidates.csv`, columns `decision` (`replace`, `add`,
`keep`, `wrong`, `unsure`) and `note`. Images whose source or terms of reuse are unclear stay
in the collection, flagged "needs rights before further use" (task 3).

### Progress

| Date | Who | Milestones done | Notes |
|---|---|---|---|
| 2026-12-09 | MF | 0 of 152 | kit made and shared |
| 2026-12-14 | GB | 129 of 152 (304 of 414 candidates) | first batch returned: 190 keep, 54 wrong, 27 replace, 18 add, 15 unsure; 7 milestones partly done, 16 not started |
| 2026-12-20 | GB | 152 of 152 (414 of 414 candidates) | second batch, the remaining 23 milestones; no first-batch decisions changed. Totals: 230 keep, 68 wrong, 43 add, 31 replace, 42 unsure. The unsure ones need MF: better versions on Wikipedia (links in the notes), possible additions to confirm, all 11 for 1872Schwabe (source not verified), 5 for 1983Tufte, 4 for 1989Mihalisin (paper not found) |
| 2026-12-21 | MF | 10 of 42 unsure decided | 1983Tufte (5): all wrong, not Tufte's own graphics. Better versions from Wikimedia Commons for 1786Playfair (add), 1878Marey, 1637Fermat, 1350Oresme and 1857Nightingale (replace). Recorded in `MF-decisions.csv`, next to the returned files. **Paused**: see Decisions |

### Decisions

Decisions about how the review is done (not about single images), as they are made.

- (2026-12-21) **Images shown should be relevant to the particular milestone**: the graphic
  itself, or its author, not related work. (E.g. the candidates for 1983Tufte were other
  people's graphics from Tufte's later books; two of 1857Nightingale's current images are
  William Farr's diagrams, not Nightingale's.)
- (2026-12-21) **Paused** until a trial version of the new Milestones website is up, so that
  the images can be judged as they appear on each milestone's page. Then: the remaining 32
  "unsure" images, and how to show related images such as Farr's.

### Open questions

- Is one row per candidate the right layout, or would one row per milestone be easier?
- What size is "too large" for an image in the collection, and should large candidates be
  kept at full size elsewhere and resized for the website?

## Later tasks

Task 2 (images for milestones that have none) and task 3 (sources and rights) can be
tracked here in the same way when they start.

See also: [`milestones-image-db.md`](milestones-image-db.md) for the overall plan for the
image collection.
