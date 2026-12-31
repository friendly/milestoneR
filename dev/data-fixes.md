# Data fixes for milestoneR

Problems found in the Milestones data, and how they were fixed. Most were found by the
tests (`tests/testthat/test-data.R`; see `tests.md`), some while fixing others. Started
2026-12-09 on the `data-fixes` branch. Tracked in `issues/TASKS.md`.

The fixes are made by `data-raw/fix-data.R`, which runs after the `read_*.R` scripts build
`data/` from the database `.csv` files. Each fix is a numbered section, most as an explicit
table of old -> new values with the reason or source, applied only where the old value is
still there, so the script can be run again safely. After running it: re-export the YAML
(`source("data-raw/export-yaml.R")`), update the row counts and `known` lists in
`test-data.R` if needed, and run the tests. `NEWS.md` lists the fixes under "Data fixes".

The same fixes apply to the database behind the Milestones website (and any new version
of it, e.g. for a Cloudflare-hosted site).

## Rule for `location`

`location` is the place **where the work was most likely done**, which can differ from:

- where it was *published*: Chladni worked in Wittenberg, and published in Leipzig (1787). The place
  of publication belongs in the reference (`address`);
- where the author was *born*: Phillips was born in New Zealand, and worked in London (1958);
- where a copy *is now*.

Give a city if a source supports it, otherwise the country, last ("Wittenberg, Germany"). Use
"Europe" or "North America" if no more is known, and leave it out if there was no place. (Decided by
MF, 2026-12-31. Followed for the 28 locations filled in then; the older ones haven't been checked,
and some are where the author was born, e.g. Libya for 240BCEratosthenes, who measured the earth in
Egypt.)

## Open

- [ ] (2026-12-22) Authors that are organizations (ASA, ASME, ISI, International
  Statistical Congress, U.S. Bureau of the Census, OMB, Ministère de Travaux Publics,
  Employees of New York City) have their founding years in `lived`, as if born. There is no
  field to say which authors are organizations; `author_dates()` guesses from the name. A
  field (e.g. `type: person | organization`) would be better. See `issues/MF-check.md`.
- [ ] (2026-12-22) Other author problems found by `author_dates()`: see `issues/MF-check.md`,
  "Authors".
- [ ] 37 references are cited by no milestone (including `Pearson:1978`, Quetelet 1831,
  Dupin 1827, Stigler 1986, and a junk "Test, A (2008)", rid 591). Some may be lost
  links. Unresolved.

## Done

- [x] (2026-12-31) Section 17 of `fix-data.R`: the Peutinger map was dated 366-335 BC; it is AD
  335-366 (Dilke's date for the lost original, which shows Constantinople). The slug changes from
  `335BCPeutinger` to `335Peutinger`.

- [x] (2026-12-31) Section 16 of `fix-data.R`, found checking the regions for the themes article:
  - 28 of the 29 milestones without a `location` now have one: where the work was most
    likely done (see the rule above), with the basis for each in the script. A city where a source was found for it,
    otherwise the country. 1935Unknown (lapse of interest) has no place. 2002Flanagan has
    only "North America": no definite source was found (MF).
  - 1958Phillips had "NZ", where Phillips was born; the work was done in London.
  - Ortelius was born and died in "Antwerp, France"; now Belgium.

- [x] (2026-12-31) Section 15 of `fix-data.R`: Dupin's choropleth map was in the data twice, as
  1819Dupin (mid 94) and 1826Dupin (mid 99). The 1819 entry said itself that the map dates from
  1826, and that it was "now deprecated", but was still published. Removed; its two images and
  its remark on the date moved to 1826Dupin. There are now 296 milestones.

- [x] (2026-12-30) Section 14 of `fix-data.R`, found while coding themes for the milestones:
  - The description of the Antikythera mechanism (100BCUnknown) began with settings pasted
    from Word ("Normal 0 false false false MicrosoftInternetExplorer4"); removed.
  - Chladni's (aid 58) place of death was garbled, "WrocÅ‚aw" (UTF-8 read as Windows-1252);
    now "Wrocław".
  - The palaeolithic map of Abauntz (mid 296) was dated 0. Its reference, Utrilla:2009, gives
    13,660 calBP, years before 1950, so 11710 BC. It is now the earliest milestone. Its slug
    has the date in it, and changes from `0Utrilla` to `11710BCUtrilla`.
  - A search of all text columns for the same kinds of damage found no others.

- [x] (2026-12-22) Section 12 of `fix-data.R`, found checking the YAML:
  "La M'ethode Graphique" (1878Marey media title) is "La Méthode Graphique"; the note of
  1846Lalanne had "Calculatorcombining" and was cut off at a LaTeX accent ("described by
  Tourn{è"), now "(described by Tournès, 2000)."; the author of `Tournes:2000` is Tournès
  (grave), not "Tournés".

- [x] (2026-12-22) Authors' lives (section 11 of `fix-data.R`, 35 cells), found while
  designing `plot_author()`:
  - Richard A. Becker (aid 26, S language) had the birth and death of Richard Becker the
    German physicist (1887-1955, Hamburg, Bad Schwalbach); cleared.
  - Schulze (aid 259) had lived "1687-1687" and died 1687-10-10; died 1744-10-10.
  - Recorded as living, but died (year, and date where found, with sources in the script):
    Rosling, Fienberg, Wilkinson, Chernoff, Inselberg, Keiding, Spence, Barabba, Carol
    Newton. Spence's birthplace began with the word "Birthplace".
  - Frère de Montizon (aid 94): "1788-" is 1790-1859 (BnF authority record); and "Frere"
    lost its accent.
  - Found by `plot_author(type = "age")` (11d): Fourcroy (aid 91) was 16 at his 1782 table,
    as the wrong man ("1766-c.1810", Charles Louis); the table is by Charles-René de
    Fourcroy, 1715-1791. Von Foerster was born in "Vienna, Italy" (now Austria, and its
    latitude and longitude).

- [x] `milestone2author` links 16 rows to `aid` 1 (15 milestones) and `aid` 45 (mid 237),
  which are not in `authors()`. Dropped authors, or missing rows? Mostly fixed
  (`data-raw/fix-data.R`, section 6, 2026-12-09): `aid` 1 was "Unknown"; links dropped for
  11 milestones whose author is unknown (incl. 335BCPeutinger); 1933Neurath and
  1798Senefelder relinked to their authors; 1975Census relinked from 45 to 286 (U.S.
  Bureau of the Census); 1857ISI and 1857aISI linked to a new author, the International
  Statistical Congress (`aid` 354).
- [x] `milestone2subject` and `milestone2aspect` each have a row for mid 297, which is not in
  `milestone()`, with id 0 (the orphan rows already noted in TASKS). mid 297 is an empty
  draft in the database; rows dropped (`data-raw/fix-data.R`, 2026-12-09, branch
  `data-fixes`).
- [x] Duplicate rows in link tables: `milestone2aspect` mid 58 (Technology) and 201
  (Statistics & Graphics); `milestone2reference` mid 149 (rid 382) and 152 (rid 402);
  `milestone2keyword` mid 107 (crime), 203 (nomogram), 229 (biplot), 273 (table lens).
  Dropped (`data-raw/fix-data.R`, 2026-12-09).
- [x] mid 202 has no aspect. Now Statistics & Graphics (section 6, 2026-12-09).
- [x] (2026-12-18) 1973USBudget, 1974USCensus and 1975Census (mids 232, 234, 237) had
  subject Mathematical, though they are about social and economic data; now Human, as for
  1976USCensus (section 6). Section 6 also now updates the name column (`subject`,
  `aspect`) when it changes a link, not only when it adds one.
- [x] HTML entities: 17 text cells (`author` 6, `mediaitem` 9, `milestone` 1, `reference` 1).
  Decoded (`data-raw/fix-data.R`, 2026-12-09); e.g. `lname` "Lumi&egrave;re" is now
  "Lumière", so it prints correctly in every format.
- [x] (2026-12-09) 24 authors have a `birthdate` or `deathdate` whose year disagrees with
  `lived`, e.g. Abbott (aid 2): lived 1838–1926, deathdate 2010-12-26; Bertin (aid 34):
  1918–2010, deathdate 2005-03-10. Most of the wrong dates are 2002–2012, so they look like
  the dates the records were edited. `print_author()` shows them. The aids are listed in
  `test-data.R` (`known$bad_dates_aid`). Fixed (`data-raw/fix-data.R`, section 4,
  2026-12-09): 20 were real dates with their parts scrambled when stored (stored day = real
  two-digit year, stored year = real month, stored month = real day); 4 had a wrong digit or
  a wrong `lived`. Checked against sources where the day was in doubt (Kruskal, Cheysson).
  Also noticed: aid 131 is spelled "Harmon"; it should be Harry H. Harman. Fixed in the
  author and media title (section 5); the slug of mid 214 is still `1944Harmon` (a key, so
  left as it is for now). Slug changed to `1944Harman` too (2026-12-09).
- [x] (2026-12-09) Abbott's *Flatland* (rid 365) was a reference of 1701Halley,
  1798Senefelder and 1960sFisher, as well as 1884Abbott. Links dropped (section 6).
  Cause, from the PHP admin code (`admin/includes/milestones.php`,
  `xhr/db_milestone_edit.php`): on a milestone's edit page each existing reference is a
  drop-down list of the references of its type, sorted by author, which leaves out
  references with an empty author and has no blank "Choose..." entry. A reference with no
  author (6 books, all edited volumes) is not in its own list, so the browser shows the
  first entry (for books, *Flatland*), and saving (which deletes and re-inserts all of a
  milestone's references) replaces it. Adding a reference was safe ("Choose..." first).
  Only books were affected: the first article (Anderson 1928) and chapter (Barnard 1969)
  are cited only by their own milestones. The lost references are no-author books that no
  milestone cites; restored (section 6): `Thrower:1981` (*The Three Voyages of Edmond
  Halley*) for 1701Halley and `Tomlinson:1988` (*Reflections on a Revolution ...
  1958-1988*) for 1960sFisher. For 1798Senefelder the third such book, `Pearson:1978`,
  doesn't fit, so `Senefelder:1819` (*A Complete Course of Lithography*), also cited by no
  milestone and mentioned in its description, is added instead.
  Lesson for a new admin interface: drop-down lists need a blank entry, and must include
  every reference.
- [x] (2026-12-21) Found by `milestone_record()` (flags for unbalanced quotes, links with a
  file path, LaTeX in text); fixed in `data-raw/fix-data.R`: section 8 and four rows of
  section 5.
  - 85 quotations closed with `''` (TeX style): `''` -> `"` in milestone tags, descriptions
    and notes and media titles (no other text had any). Every one closes a quotation, apart
    from 1939Bush (`''World Wide Web''`, also right after the change) and 1637Fermat.
  - Mismatched quotes: 1869Minard (never closed), 1869Zeuner (closed outside the
    parenthesis), 1637Fermat (`calculus''" ''(Boyer`).
  - Four media links (miid 728, 729, 730, 1904) had `http://datavis.ca/milestones/uploads/images/`
    put in front of another path, so export wrote them as image files. Correct addresses
    from the site backup (`datavis.ca-download/datavis.zip`, file names only) and the
    Wayback Machine: `milestones/uploads/files/levasseur/...` and `.../minard/biography.pdf`
    exist as stored; `re-minard.html` never did, the page is `gallery/re-minard.php`;
    Guerry's ordonnateur paper is in `papers/ordonnateur/`, not `gallery/guerry/`.
  - LaTeX in 5 references: `\emph{}` (Sussmilch:1741, Playfair:1786 notes), `\'` and
    `` \` `` (MandeaMayaud:2004 title, Sussmilch:1741), `\Loc{}` (Adams:1679; Minard:1869a
    without the backslash) -> "Location: ...". Minard:1869a's title was cut off at
    `fran{\c{`; completed from the map: "... l'armée française dans la campagne de
    {R}ussie 1812-1813". Fowlkes:1969 title ended in a stray `",`.
- [x] (2026-12-21) `cite{...}` left from LaTeX `\cite` (without its backslash) in 14
  descriptions, 15 citations (one written `cite(...)`): now author-year from the reference
  with that key, e.g. "(Winchester, 2001)", "[Robinson, 1982, p. 57]" inside parentheses,
  "Lalanne [1846]" where the text names the author (`fix-data.R`, section 9). 1765Lambert's
  parenthesis, never closed, is closed. 1935Unknown cites `FriendlyDenis:2001:valois`,
  whose year is 2000: written "(Friendly & Denis, 2000)".
- [x] (2026-12-21) Words run together, found by spell-checking the text (`hunspell`) for words
  that split into two: 1944Aiken note ("relay-basedHarvard", "mothflew", "whichstated"),
  1662Graunt note ("questionhas", "Wilcoxwho", "ofthe"), 1801Smith, 1829Guerry, 1913City
  ("Brintonthe") notes, 1854Guerry description, two media titles ("Zworykin,portrait",
  "AlInselberg"). In 1666Talon ("seeThe") and 1839Daguerre ("seeand") a "see" pointed to a
  citation that had been cut out; the "see" is dropped (section 9).
- [x] (2026-12-21) Accents that lost their LaTeX backslash (`\'e` as `'e`): the author of
  Lalanne:1845 and Lalanne:1846, "L'eon" -> "Léon"; Martonne:1919:map title
  ("R'epartition", "o'u"), Martonne:1920 journal ("G'eographie"), the title of a 1752Euler
  media item ("De'couverte"); and "d'Ocagne'sbook" (1884Ocagne media). Found by searching
  for a letter, an apostrophe and a lowercase letter that is not a French elision or an
  English contraction (`fix-data.R`, section 10). Left: "Nationalities" in the
  Martonne:1919:map title, probably "Nationalités", not verified.
- [ ] Still in the text:
  - LaTeX maths: `$sim$` (1844Minard, 1874Mayr), `$log y, log x$` (1931Martin), `m$^2$`,
    and formulas in 1750Boscovich, 1752Euler, 1839Verhulst, 1637Fermat (note). Some are
    real formulas (Verhulst's logistic curve), so they need a decision: Markdown/plain
    text, or keep `$...$` for a renderer that does maths.
  - Reference Tucker:2002 (rid 530: Ledyard Tucker, article, January 2002) has a hash for
    its title ("e5df5efb835d43a8556c3468858727b7"), and no other fields. No milestone links
    it, though the 1944Harman description cites it ("(Tucker, 2002)"). What it is could not
    be found (Tucker's rotation papers are 1944 and 1955); needs MF.
  - `--` for a dash (1798Senefelder "1818--19", Minard:1869a note "R50--51").
  - MandeaMayaud:2004 title: "precurseur" (précurseur?) and a trailing "magnetism" that
    looks like a stray keyword; not verified, so left.
  - CRLF line ends in many reference notes in `data/` (the YAML export already cleans them).
- [x] (2026-12-09) Duplicate reference: rid 579 repeated rid 577 (d'Ocagne 1885), with the
  same BibTeX key `Ocagne:1885`, and no milestone cited it. Dropped (section 7).
