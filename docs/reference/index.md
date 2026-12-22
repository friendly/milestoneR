# Package index

## Data Accessor Functions

Functions to retrieve the main database tables

- [`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md)
  : Milestone data from the Milestones Project

- [`print(`*`<milestones>`*`)`](https://friendly.github.io/milestoneR/reference/milestones.md)
  [`summary(`*`<milestones>`*`)`](https://friendly.github.io/milestoneR/reference/milestones.md)
  [`print(`*`<summary.milestones>`*`)`](https://friendly.github.io/milestoneR/reference/milestones.md)
  [`plot(`*`<milestones>`*`)`](https://friendly.github.io/milestoneR/reference/milestones.md)
  :

  The `milestones` class: print, summarize and plot a set of milestones

- [`authors()`](https://friendly.github.io/milestoneR/reference/authors.md)
  : Author data from the Milestones Project

- [`reference()`](https://friendly.github.io/milestoneR/reference/reference.md)
  [`reference`](https://friendly.github.io/milestoneR/reference/reference.md)
  :

  Retrieve the `reference` table from the milestones database

- [`mediaitem()`](https://friendly.github.io/milestoneR/reference/mediaitem.md)
  [`mediaitem`](https://friendly.github.io/milestoneR/reference/mediaitem.md)
  :

  Retrieve the `mediaitem` table from the milestones database

- [`keyword()`](https://friendly.github.io/milestoneR/reference/keyword.md)
  : Keyword data from the Milestones Project

- [`subject()`](https://friendly.github.io/milestoneR/reference/subject.md)
  : Subject classification data from the Milestones Project

- [`aspect()`](https://friendly.github.io/milestoneR/reference/aspect.md)
  : Aspect classification data from the Milestones Project

## Linking Tables

Functions to retrieve linking tables that connect milestones to other
entities

- [`milestone2author()`](https://friendly.github.io/milestoneR/reference/milestone2author.md)
  :

  Retrieve the `milestone2author` table from the milestones database

- [`milestone2reference()`](https://friendly.github.io/milestoneR/reference/milestone2reference.md)
  :

  Retrieve the `milestone2reference` table from the milestones database

- [`milestone2keyword()`](https://friendly.github.io/milestoneR/reference/milestone2keyword.md)
  :

  Retrieve the `milestone2keyword` table from the milestones database

- [`milestone2subject()`](https://friendly.github.io/milestoneR/reference/milestone2subject.md)
  :

  Retrieve the `milestone2subject` table from the milestones database

- [`milestone2aspect()`](https://friendly.github.io/milestoneR/reference/milestone2aspect.md)
  :

  Retrieve the `milestone2aspect` table from the milestones database

## Helper Functions

Functions to retrieve related information for milestones

- [`get_milestone_authors()`](https://friendly.github.io/milestoneR/reference/get_milestone_authors.md)
  : Get authors associated with milestone(s)
- [`get_milestone_references()`](https://friendly.github.io/milestoneR/reference/get_milestone_references.md)
  : Get references associated with milestone(s)
- [`get_milestone_keywords()`](https://friendly.github.io/milestoneR/reference/get_milestone_keywords.md)
  : Get keywords associated with milestone(s)
- [`get_milestone_subjects()`](https://friendly.github.io/milestoneR/reference/get_milestone_subjects.md)
  : Get subjects associated with milestone(s)
- [`get_milestone_aspects()`](https://friendly.github.io/milestoneR/reference/get_milestone_aspects.md)
  : Get aspects associated with milestone(s)
- [`get_milestone_media()`](https://friendly.github.io/milestoneR/reference/get_milestone_media.md)
  : Get media items associated with milestone(s)
- [`define_epochs()`](https://friendly.github.io/milestoneR/reference/epochs.md)
  [`print(`*`<milestone_epochs>`*`)`](https://friendly.github.io/milestoneR/reference/epochs.md)
  : Define Historical Epochs for Timeline Visualization
- [`epoch_boundaries()`](https://friendly.github.io/milestoneR/reference/epoch_boundaries.md)
  : Extract Epoch Boundaries
- [`get_epoch()`](https://friendly.github.io/milestoneR/reference/get_epoch.md)
  : Get Epoch for Given Year(s)

## Milestones over time

Plots of milestones over time, the dates and densities they show,
epochs, and the lives of authors

- [`plot_milestone()`](https://friendly.github.io/milestoneR/reference/plot_milestone.md)
  : Plot milestones over time
- [`geom_epochs()`](https://friendly.github.io/milestoneR/reference/geom_epochs.md)
  : Epochs in a plot of years
- [`milestone_dates()`](https://friendly.github.io/milestoneR/reference/milestone_dates.md)
  : Dates of milestones, by group
- [`milestone_density()`](https://friendly.github.io/milestoneR/reference/milestone_density.md)
  : Densities of milestone dates over time
- [`milestone_region()`](https://friendly.github.io/milestoneR/reference/milestone_region.md)
  : Region of milestones
- [`plot_author()`](https://friendly.github.io/milestoneR/reference/plot_author.md)
  : Plot the lives of milestone authors
- [`author_dates()`](https://friendly.github.io/milestoneR/reference/author_dates.md)
  : Lives of milestone authors

## Search Functions

Functions for searching and filtering milestones

- [`search_milestones()`](https://friendly.github.io/milestoneR/reference/search_milestones.md)
  : Search milestones by text pattern
- [`search_keywords()`](https://friendly.github.io/milestoneR/reference/search_keywords.md)
  : Search milestones by keyword
- [`search_authors()`](https://friendly.github.io/milestoneR/reference/search_authors.md)
  : Search milestones by author

## Print Functions

Functions for formatted display of database entries

- [`print_milestone()`](https://friendly.github.io/milestoneR/reference/print_milestone.md)
  : Print milestone entries in various formats
- [`print_milestone_cli()`](https://friendly.github.io/milestoneR/reference/print_milestone_cli.md)
  : Print milestone entries with enhanced CLI formatting
- [`print_reference()`](https://friendly.github.io/milestoneR/reference/print_reference.md)
  : Print reference entries in various formats
- [`print_author()`](https://friendly.github.io/milestoneR/reference/print_author.md)
  : Print author entries in various formats

## YAML Files

Export the database to editable YAML files, read them back, and check a
milestone’s record

- [`export_milestones_yaml()`](https://friendly.github.io/milestoneR/reference/export_milestones_yaml.md)
  : Export the Milestones database to YAML files
- [`read_milestones_yaml()`](https://friendly.github.io/milestoneR/reference/read_milestones_yaml.md)
  : Read Milestones YAML files into the package's data tables
- [`milestone_record()`](https://friendly.github.io/milestoneR/reference/milestone_record.md)
  [`print(`*`<milestone_record>`*`)`](https://friendly.github.io/milestoneR/reference/milestone_record.md)
  : A milestone's record, as an editor sees it

## Datasets

Database tables included in the package

- [`milestone()`](https://friendly.github.io/milestoneR/reference/milestone.md)
  : Milestone data from the Milestones Project

- [`authors()`](https://friendly.github.io/milestoneR/reference/authors.md)
  : Author data from the Milestones Project

- [`reference()`](https://friendly.github.io/milestoneR/reference/reference.md)
  [`reference`](https://friendly.github.io/milestoneR/reference/reference.md)
  :

  Retrieve the `reference` table from the milestones database

- [`mediaitem()`](https://friendly.github.io/milestoneR/reference/mediaitem.md)
  [`mediaitem`](https://friendly.github.io/milestoneR/reference/mediaitem.md)
  :

  Retrieve the `mediaitem` table from the milestones database

- [`keyword()`](https://friendly.github.io/milestoneR/reference/keyword.md)
  : Keyword data from the Milestones Project

- [`subject()`](https://friendly.github.io/milestoneR/reference/subject.md)
  : Subject classification data from the Milestones Project

- [`aspect()`](https://friendly.github.io/milestoneR/reference/aspect.md)
  : Aspect classification data from the Milestones Project

- [`milestone2author()`](https://friendly.github.io/milestoneR/reference/milestone2author.md)
  :

  Retrieve the `milestone2author` table from the milestones database

- [`milestone2reference()`](https://friendly.github.io/milestoneR/reference/milestone2reference.md)
  :

  Retrieve the `milestone2reference` table from the milestones database

- [`milestone2keyword()`](https://friendly.github.io/milestoneR/reference/milestone2keyword.md)
  :

  Retrieve the `milestone2keyword` table from the milestones database

- [`milestone2subject()`](https://friendly.github.io/milestoneR/reference/milestone2subject.md)
  :

  Retrieve the `milestone2subject` table from the milestones database

- [`milestone2aspect()`](https://friendly.github.io/milestoneR/reference/milestone2aspect.md)
  :

  Retrieve the `milestone2aspect` table from the milestones database
