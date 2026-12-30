# MF Check (TODO)

Things for MF to check and decide or fix, found while cleaning the data (December 2026). Each
needs knowledge of the sources or a decision, so they were not fixed by script. Tick them
off here as they are done.

Most fixes go in `data-raw/fix-data.R` (a new numbered section, or a row in an existing
table), then `source("data-raw/export-yaml.R")` and run the tests; see `dev/data-fixes.md`.
`milestone_record("<slug>")` shows a milestone's whole record, with flags for problems.

## References

- [ ] **Tucker:2002** (rid 530): only "Tucker, Ledyard", article, January 2002, and a hash for
  its title (`e5df5efb835d43a8556c3468858727b7`). No milestone links it, but the 1944Harman
  description cites it: "[(work carried out under the Adjutant General for development of
  the Armed Forces General Classification Test) (Tucker, 2002)]". Tucker's rotation papers
  are from 1944 and 1955; nothing from 2002 was found. What is it? Either fill in the
  reference and link it to 1944Harman (`milestone2reference`), or delete it and the
  citation in the description.
- [ ] **MandeaMayaud:2004** title: "Guillaume Le Nautonier, un precurseur dans l'histoire du
  géomagnétisme magnetism". "precurseur" is probably "précurseur", and the trailing
  "magnetism" looks like a stray keyword. Check against the article.
- [ ] **Martonne:1919:map** title: "Répartition de Nationalities dans les Pays où dominant les
  Roumains". "Nationalities" is probably "Nationalités"; check the map.
- [ ] **FriendlyDenis:2001:valois**: the key says 2001, the year field 2000. The 1935Unknown
  description now cites it as "(Friendly & Denis, 2000)". Which is right?
- [ ] **Minard:1869a** note: "Location: ENPC: Fol 10975, 10974/C612" then "P55, R50--51".
  What are P55 and R50--51 (Palsky? Robinson?)? Worth spelling out.
- [ ] **Wording of `\Loc{}`**: your BibTeX macro for where a copy is held was written out as
  "Location: ..." (Adams:1679 "Location: RGS: S0012110"; Minard:1869a). Change the wording if
  you prefer something else ("Copy: ...", "Held at ...").
- [ ] **Italics lost**: `\emph{}` was removed from the notes of Sussmilch:1741 and
  Playfair:1786 (book titles), because reference notes are printed as plain text. OK?
- [ ] **37 references cited by no milestone**, including a junk "Test, A (2008)" (rid 591).
  Some may be lost links; see `dev/data-fixes.md`, Open.

## Milestone text

- [ ] **LaTeX maths** in descriptions and notes: `$sim$` (1844Minard, 1874Mayr), `$log y,
  log x$` (1931Martin), `m$^2$` (1874Mayr), and formulas in 1750Boscovich, 1752Euler,
  1839Verhulst (the logistic curve) and the 1637Fermat note. Decide: rewrite as plain
  text / Markdown (e.g. "height ~ amount"), or keep `$...$` for a renderer that does
  maths (the new website?).
- [ ] **`--` for a dash**: 1798Senefelder ("1818--19"), Minard:1869a note ("R50--51").
  Use "-" (or an en dash)?
- [ ] **Citations cut out of notes**: in 1666Talon and 1839Daguerre a "see" pointed to a
  citation that had been lost ("...American", seeThe returns..."; "in 1845 seeand
  subsequent"); the "see" was dropped. If you know what they cited, add it back.
- [ ] **2005Rosling** note: a quotation opens with a straight quote and closes with a curly
  one (”). Make them match?

## Media

- [ ] **Four links corrected without the site to check them** (`fix-data.R`, section 5). The
  stored addresses had the images folder put in front of them. Two were confirmed in the
  Wayback Machine; the other two are the best match in the site backup. When the site is
  back, check:
  - 1869Minard: `http://datavis.ca/gallery/re-minard.php` (was `uploads/files/re-minard.html`,
    which never existed)
  - 1854Guerry: `http://datavis.ca/papers/ordonnateur/ordonnateur.pdf` (was
    `gallery/guerry/ordonnateur.pdf`). This item also has no title.
- [ ] **Images without a source**: none of the 449 images has `source:` (where it comes
  from, rights). See `help-wanted.md`, rights.

## Authors

Found by `author_dates()` (2026-12-22), while preparing `plot_author()`. The easy ones and
those that could be looked up are fixed (`fix-data.R` section 11; `dev/data-fixes.md`).

- [ ] **1736Bernoulli (mid 60), polar coordinates**: the authors are Jacob Bernoulli
  (1655-1705) and Gregorio Fontana (1735-1803), who was a baby in 1736; Bernoulli was dead.
  The description is muddled too. Who should the authors be, and is 1736 the right date
  (Bernoulli's work on polar coordinates is from 1691; Newton's from the 1670s, published
  1736)?
- [ ] **1930vonFoerster (mid 206), timeline on a log scale**: Heinz von Foerster was born in
  1911, so this has him at 19. No reference is given. The table of historical events on
  logarithmic paper may be later (his doomsday paper with Mora and Amiot is from 1960).
  What is the date and the source?
- [ ] **Organizations as authors**: ASA (1839-), ASME (1880-), ISI (1885-), International
  Statistical Congress (1853-1876), U.S. Bureau of the Census (1903-), OMB (1970-),
  Ministère de Travaux Publics (1830-1870), Employees of New York City. Their `lived` is
  when they were founded. Add a field to the author table (`type: person | organization`)?
  `author_dates()` now guesses from the name. Also: ISI (founded 1885) is credited with
  "1853ISI" (mid 125), and the Bureau of the Census (1903) with "1872USCensus" (mid 139);
  should those be the International Statistical Congress and the Census Office?
- [ ] **Still living?** Recorded as living (`lived` like "1945-"); no obituary found for
  these, but please check those you know: Hartigan, Wegman, Mihalisin, Ramana Rao (also,
  "1963-" may be a guess), Monmonier, Tierney, Tufte, Wainer, Shneiderman, Buja, Cook,
  Freeth, Wickham, Friendly.
- [ ] **No years at all** (42 people): e.g. Andrews, Asimov, Card, Chambers, Cleveland,
  Costelloe, Croxton, Fowlkes, J. H. Friedman, Furnas, Haskell, Hurley, Karsten, Kleiner,
  McDonald, Stigler, P. Tukey, Unwin, Wills, and now Richard A. Becker. These can't appear in
  plots of lifespans. Birth years for the living would be enough (and only if they are
  public).
- [ ] **Vague years**: Buxton and Carla-Boniface ("1700s"), Cubberly and Fontaine ("1900s"),
  Serjev ("1800s"), Krzywinski ("1971", born?). Fourcroy "1766-c.1810" and H. P. Friedman
  "c. 1930-2010" are read as 1766-1810 and 1930-2010.
- [ ] **Posthumous milestones**: Bayes (died 1761; "1763" is the posthumous essay) and
  Lambert's 1779 work (he died 1777) are fine as dated, but a plot of authors' ages will
  show them past their deaths. Keep as is (and mark them in the plot)?

## Missing information

`milestone_record()` flags these; filling them in needs sources.

- [ ] **No `added` date (6)**: 1924Ezekial, 1854Minard, 1843Lovelace, 11710BCUtrilla, 1816Brandes,
  2006Wickham
- [ ] **No location (29)**: 335BCPeutinger, 90Ptolemy, 1500Vinci, 1569Mercator,
  1570Ortelius, 1572Brahe, 1581Galilei, 1603Scheiner, 1620Gunter, 1623Schickard,
  1632Galilei, 1646Kirscher, 1654Petty, 1663Wren, 1701Halley, 1710Blon, 1733deMoivre,
  1741Sussmilch, 1782Carla-Boniface, 1782Fourcroy, 1786Playfair, 1787Chladni,
  1795Pouchet, 1796Southern, 1798Seaman, 1800Howard, 1820sFaraday, 1935Unknown,
  2002Flanagan
- [ ] **No image (70)**: 240BCEratosthenes, 170BCparchment, 134BCHipparchus, 1550Rheticus,
  1581Galilei, 1600sUnknown, 1666Talon, 1693Halley, 1710Blon, 1712Hauksbee, 1724Cruquius,
  1736Newton, 1748Achenwall, 1752Euler, 1758Mayer, 1765Lambert, 1778Charpentier,
  1794Buxton, 1800Keith, 1809Gauss, 1833aGuerry, 1833Scrope, 1852Unknown, 1853ISI,
  1857ISI, 1857aISI, 1872USCongress, 1872USCensus, 1872Schwabe, 1879Jevons,
  1879Cheysson, 1883Unknown, 1899Galton, 1910Unknown, 1910Peddle, 1913Costelloe,
  1914Engineers, 1915Association, 1916Warne, 1918Cubberly, 1920Haskell, 1931Martin,
  1933Neurath, 1935Unknown, 1937Funkhouser, 1939Bush, 1957Backus, 1966Pickett,
  1969Tukey, 1969Barnard, 1969Fowlkes, 1971Biderman, 1973USBudget, 1973Barabba,
  1975Census, 1975Chernoff, 1976USCensus, 1977Association, 1978Newton, 1979Monmonier,
  1981Tukey, 1982McDonald, 1985Asimov, 1990Hurley, 1990Tukey, 1992Friendly,
  1980Apperley, 1854Guerry, 1810Laplace, 1924Ezekial (some are ideas or terms, for which a
  link is enough)

To list them again (any flag in place of "no image"):

```r
recs <- lapply(milestone()$mid, milestone_record)
vapply(Filter(function(r) "no image" %in% r$flags, recs), `[[`, "", "slug")
```
