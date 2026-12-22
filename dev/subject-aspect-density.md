# Subjects and aspects over time: distributions, not just dots

Status: exploring (2026-12-09). Script: `dev/subject-aspect-density.R` (run from the package
root); figures in `dev/subject-aspect-density/`. Material for a new vignette, tentatively
titled **"Visualizing History: Details Matter"**: the same data, shown in different ways and
with different choices of method, can tell noticeably different stories.

## The task

`vignette("visualizing-milestones")` shows milestones from 1500 on, by **subject**
(Physical, Mathematical, Human, Other) and by **aspect** (Cartography, Statistics &
Graphics, Technology, Other), as a jittered dot plot (`vignettes/R/subject-aspect-dotplot.R`).
The dot plot shows every milestone, but the reader has to judge *density over time* from
overplotted dots, and the trends the vignette describes ("Physical milestones almost
disappear after about 1900", ...) are hard to see in it.

The aim: find displays that show how the distribution over time differs between the
classes, and write a vignette about **what can be seen from such displays in their various
forms**: what each one shows well, what it hides, and what choices (scaling, bandwidth,
boundaries) change the picture.

## Four displays so far

Each figure has two panels, subject (top) and aspect (bottom), with the epochs marked by
dashed lines and named along the top. Colours as in the existing vignette (Okabe-Ito).

| File | Display | Shows well | Weaknesses |
|---|---|---|---|
| `1-raincloud.png` | ggdist raincloud: a density "cloud" (`stat_slab`) over a strip of dots (`stat_dots`) for each class; cloud thickness ∝ density × n | the shape *and* every milestone; cloud size shows relative numbers | the small classes (Other, Physical, Cartography) come out nearly flat beside the large ones; scaling each cloud to its own maximum would show shape but lose counts |
| `2-dots.png` | binned dot plot (ggdist `stat_dots`, 5-year bins): one dot per milestone, stacked | exact counts, no smoothing, no jitter; clusters (1870s, 1910–30, 1970–90) stand out | the bin width (5 years) is a choice; stacks are not comparable across rows when the rows differ a lot in n |
| `3-lines.png` | densities × n, overlaid: expected milestones per year in each class (as the vignette's "fig6-counts" plot) | direct comparison of the rate of each class at any year: when one overtakes another | depends heavily on the bandwidth (below); small classes are squashed against the axis |
| `4-share.png` | conditional density: share of each class over time, stacked to 100% | composition: "what kind of milestones, when"; the shift Physical → Human → Mathematical | hides the total (a share of very few milestones looks as solid as a share of many); unreliable before about 1650 |

## What they show (first reading)

Subjects:

* **Physical** milestones are spread from 1530 to about 1900 and nearly vanish after
  that; their share falls steadily from about 1710.
* **Human** milestones begin about 1740, peak around 1830 and again around 1870–80 (the
  era of moral and social statistics), and taper off after 1930.
* **Mathematical** ones have three bursts: about 1760, about 1910–30, and a large one
  1965–90, when they are nearly all the milestones.

Aspects:

* **Statistics & Graphics** follows the overall trend: the Golden Age peak (about 1880),
  the dip of the "Dark age" (about 1940), and the peak after 1970.
* **Cartography** rises from about 1750 to a peak around 1830–40, the period of thematic
  mapping, and its share is largest around 1800.
* **Technology** is spread evenly from about 1800 on; no clear peak.

## Choices that change the picture

* **Scaling.** A density has area 1, so it shows *when* a class's milestones occur, not *how
  many*. Scaling by n (rain cloud, lines) shows numbers but squashes small classes; scaling
  each to its own maximum (as in a ridgeline plot) shows shape but not numbers. Worth
  showing both, side by side, in the vignette.
* **Bandwidth.** The SJ bandwidth chosen for each class separately differs a lot: for
  subject, Mathematical 9.9 years, Physical 31.8, Human 26.2, Other 33.8; for aspect,
  Statistics & Graphics 16.6, Cartography 27.9, Technology 41.9, Other 24.9 (all
  milestones together: about 15). So Mathematical looks "peaky" and Technology flat partly
  because of the bandwidth. Alternatives: one common bandwidth for all classes; or show
  the effect of the bandwidth directly (a small multiple of two or three bandwidths).
  Compared in `5-bandwidth-classes.png` (one panel per class, own vs. common bandwidth)
  and `6-bandwidth-lines.png` (figure 3 drawn both ways); see "Bandwidth comparison" below.
* **Boundaries.** The densities use boundary correction at 1500 and 2010
  (`ggdist::density_bounded()`); without it they fall off at both ends, which would wrongly
  suggest a decline after 1990.
* **Trimming.** For comparing classes at the same year (lines, share), the densities are
  not trimmed to each class's own range of dates; trimmed, the share plot jumps where a
  class starts or ends.
* **Small numbers.** Before about 1650 there are few milestones (and only 11 in aspect
  "Other"), so shares there swing on a handful of items. The share plot could fade where
  the total density is low, or start at 1600.

## Bandwidth comparison (2026-12-22)

Common bandwidth: the SJ bandwidth of all 280 milestones taken together, 15.3 years.
Script section 5; densities × n, bounded, untrimmed, as in figure 3.

* **Wide own bandwidths (Physical, Human, Technology, both Others) hide structure.** With
  15 years, Human has two peaks (about 1835 and 1875: moral statistics, then the Golden
  Age) instead of one broad hump. Physical and Cartography have higher, sharper peaks
  (about 1865 and 1835). Technology is no longer a smooth rise to a plateau: it shows
  bursts around 1610, 1800–20 and 1880.
* **Narrow own bandwidth (Mathematical, 10 years) exaggerates.** The 1980 peak drops from
  1.6 to 1.25 per year, and the 1920 peak gets smaller.
* **Statistics & Graphics hardly changes** (its own bandwidth, 17 years, is close to 15).
* **In the overlaid plot the story changes.** With their own bandwidths, Human and
  Physical look like two smooth, similar humps that Mathematical overtakes around 1900.
  With the common bandwidth, Human clearly passes Physical around 1870, and the classes
  can be compared at the same resolution.
* **Cost of the common bandwidth:** the small classes (Other, n = 11 and 26; Technology)
  get wiggly, and some of those wiggles are only a few milestones.
* A possible lesson for the vignette: the per-class SJ choice is "optimal" for each class
  alone, but makes classes differ in how much detail they show. For comparing classes, use
  one common bandwidth, perhaps with a note on the noise in the small classes.

## Data notes

* From 1500 on there are 280 milestones; all have a subject, 279 an aspect (mid 202 has
  none at the time; it has since been fixed, see `dev/data-fixes.md`).
* Each milestone has one subject and one aspect. The duplicate rows in `milestone2aspect`
  (mids 58, 201) are dropped in the script.

## Next steps

* Decide on the bandwidth question (common vs. per class), and try a ridgeline version
  (each density scaled to its own maximum, ggdist `stat_slab(normalize = "groups")` or
  `ggridges`) to set beside the raincloud.
* Try fading the share plot where there are few milestones.
* A vignette outline: the question (how do subjects and aspects change over time?); the
  dot plot and its limits; densities and their choices (area 1 vs. scaled by n, bandwidth,
  boundaries); the four displays and what each shows; what the history says about the
  patterns (the epochs). Perhaps also by region (Europe vs. North America), which the
  existing vignette treats with base-R densities.
* If it becomes a vignette: ggdist, ggplot2 and patchwork in `Suggests`, and keep the
  figure sizes down for CRAN (PNG, moderate dpi).
