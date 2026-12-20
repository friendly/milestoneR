# Contributing to the Milestones Project

The [Milestones Project](https://friendly.github.io/milestoneR/) is a
collection of the milestones in the history of data visualization: the
innovations, precursors and developments that led to modern data
graphics and visual thinking. Its data are in this repository, and the
`milestoneR` package and the Milestones website are both built from
them. Friendly, Sigal & Harnanansingh (2015) describe the project’s
framework: how the milestones are recorded (a short tag, a description,
authors, references, images and keywords), and how they are organized,
by epoch and by two categories, their *aspect* (form: cartography,
statistics & graphics, technology) and their *subject* (content: human,
physical, mathematical).

You can help in two ways:

- **Nominate a new milestone**, described below. This is the main way to
  take part.
- **Correct or add to an existing milestone** (a wrong date, a better
  image, a missing reference): open an
  [issue](https://github.com/friendly/milestoneR/issues) and say which
  milestone and what should change. Larger tasks we need help with are
  listed in
  [`issues/help-wanted.md`](https://github.com/friendly/milestoneR/blob/master/issues/help-wanted.md).

## Writing the modern history of data visualization

The collection is rich up to about 1990, and thin after that: it has
about a dozen milestones from the 1990s and only a handful since 2000.
Part of the reason is that it is hard to tell, close up, which recent
work later history will count as a milestone. We are now opening
nominations to fill that gap, and would especially welcome nominations
from the **1990s to the present**. Nominations from any period are
welcome, though.

## What counts as a milestone?

We consider three kinds of contribution:

- **true innovations**: something new, such as a new graphic form or
  method;
- **important precursors**: work that anticipated a later development;
- **developments and extensions** that took an earlier idea
  substantially further.

They belong to one or more of these themes (from Friendly, 2005):

1.  **Graphic forms.** New ways of representing data: e.g. the bar
    chart, pie chart and line graph (Playfair), the scatterplot, the
    boxplot (Tukey), the mosaic plot; in thematic cartography, isolines
    (Halley), the choropleth map (Dupin) and the flow map (Minard).

2.  **Graphic content: data collection and recording.** Data displays
    depend on data, so this includes contributions to measurement,
    recording devices, and the collection and dissemination of
    statistical data (vital statistics, the census, social and economic
    data).

3.  **Technology and enablement.** Advances in printing and reproduction
    (the printing press, lithography), imaging (photography, film) and
    rendering (computing, displays) that made new kinds of display
    possible.

4.  **Theory and practice.** Advances in the treatment and analysis of
    data, such as probability and errors of measurement, estimation and
    modelling, and exploratory data analysis, and the spread of these
    ideas in use.

5.  **Perception, design and standards.** Theory and experiments on how
    people read graphic displays, proposals for graphic standards, and
    theories of graphic elements and forms.

6.  **Implementation and dissemination.** The steps that make a method
    widely available and used, mainly in software, but also in other
    ways (teaching, publishing, popularization).

A milestone should be a specific contribution, by identifiable people
(or an organization), at a known date (or date range), with a source
that can be cited. It earns its place by what it changed: what people
could show, see or do with data afterwards. For recent work, where
history has not yet decided, the editors look in particular for evidence
of influence: wide adoption, work that built on it, a lasting change in
practice.

To give that influence time to show, a milestone must be **at least 4
years old**: work from four or more years before the current year.

## How to nominate a milestone

1.  **Check that it isn’t there already.** Each milestone has a file
    named by year and author in
    [`data-raw/yaml/milestones/`](https://github.com/friendly/milestoneR/blob/master/data-raw/yaml/milestones),
    e.g. `1786Playfair.yaml`. To search their text, use GitHub’s search,
    e.g. for
    [Playfair](https://github.com/search?q=repo%3Afriendly%2FmilestoneR+path%3Adata-raw%2Fyaml%2Fmilestones+Playfair&type=code),
    or, in R,
    [`milestoneR::search_milestones()`](https://friendly.github.io/milestoneR/reference/search_milestones.md),
    [`search_authors()`](https://friendly.github.io/milestoneR/reference/search_authors.md)
    and
    [`search_keywords()`](https://friendly.github.io/milestoneR/reference/search_keywords.md).

2.  **Open a nomination**: [New issue → *Nominate a
    milestone*](https://github.com/friendly/milestoneR/issues/new?template=new-milestone.yml).
    The form asks for the date, a short title, who, a description, why
    it is a milestone, references, and images or links. Fill in what you
    can.

3.  **Discussion.** The editors and others may comment, ask for more
    information or suggest related work. Please keep an eye on the
    issue. The editor is currently [Michael
    Friendly](https://github.com/friendly); others may join as
    reviewers.

4.  **Decision.** The issue is labelled with where it stands:

    | Label        | Meaning                                        |
    |--------------|------------------------------------------------|
    | `nomination` | new; not yet reviewed                          |
    | `needs-info` | we need more from you (see the latest comment) |
    | `accepted`   | will be added to the collection                |
    | `added`      | in the collection; the issue is closed         |
    | `declined`   | not added; the comment says why                |
    | `duplicate`  | already in the collection, or nominated before |

    A declined nomination can be reopened with new information.

5.  **Adding it.** An editor writes the accepted milestone into the data
    and links it to your issue, and it appears on the website and in the
    next release of `milestoneR`. Contributors are credited by name on
    the milestone and in a list of the project’s contributors (unless
    you’d rather not be).

### Writing it yourself

If you are comfortable with git and YAML, you can add an accepted
milestone yourself with a pull request:

1.  Copy
    [`data-raw/templates/milestone.yaml`](https://github.com/friendly/milestoneR/blob/master/data-raw/templates/milestone.yaml)
    to `data-raw/yaml/milestones/<slug>.yaml` and fill it in. The
    comments in the template explain each field; any file in
    `data-raw/yaml/milestones/` is an example.

2.  New authors go in `data-raw/yaml/authors.yaml`, new references in
    `data-raw/yaml/references.yaml`, and new keywords in
    `data-raw/yaml/vocabulary.yaml` (templates for each are in
    [`data-raw/templates/`](https://github.com/friendly/milestoneR/blob/master/data-raw/templates)).

3.  Check the files with
    `milestoneR::read_milestones_yaml("data-raw/yaml")`. It stops with a
    list of any problems (an unknown author, reference or keyword, a bad
    date).

4.  Open a pull request that says `Closes #<issue number>`.

## How text is written

- The files are UTF-8. Write accented and other characters as themselves
  (Lumière, Gauß, Wrocław, en dashes), not as HTML entities like
  `&egrave;`.

- Descriptions and notes are plain text, with
  [Markdown](https://commonmark.org/help/) where needed: a blank line
  for a new paragraph, `*italics*`, `[text](url)` for a link. No HTML.

## Images and rights

Images should show the contribution itself, preferably from the original
source. For each image, please say where it comes from and, if you know,
its terms of reuse. Images whose rights are unclear can still be listed;
they are marked as needing rights before further use.

## License

The Milestones data (the text and the records in `data-raw/yaml/`) are
licensed under [CC BY
4.0](https://creativecommons.org/licenses/by/4.0/); see
[`data-raw/yaml/LICENSE.md`](https://github.com/friendly/milestoneR/blob/master/data-raw/yaml/LICENSE.md).
By nominating a milestone or contributing to the data, you agree that
your contribution is published under the same license. Images are not
covered: each keeps its own terms.

## References

Friendly, M. (2005). Milestones in the history of data visualization: A
case study in statistical historiography. In C. Weihs & W. Gaul (Eds.),
*Classification: The Ubiquitous Challenge* (pp. 34–52). Springer.
<https://doi.org/10.1007/3-540-28084-7_4>

Friendly, M., Sigal, M., & Harnanansingh, D. (2015). The Milestones
Project: A database for the history of data visualization. In C.
Kostelnick & M. Kimball (Eds.), *Visible Numbers: Essays on the History
of Statistical Graphics* (chap. 10). Ashgate Press / Routledge.
<https://www.datavis.ca/papers/MilestonesProject.pdf>
