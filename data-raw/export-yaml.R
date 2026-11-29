# export-yaml.R -- one-time export of the Milestones tables (data/*.RData, from the MySQL
# database via the .csv files) to YAML files in data-raw/yaml/.
#
# From version 0.4.0 the YAML files are intended to become the editable source of the data.
# Once they are, edit the files, not the database, and rebuild data/ from them with
# read_milestones_yaml() (see yaml-to-data.R). Re-running this script would overwrite
# those edits.

pkgload::load_all(".")
export_milestones_yaml(here::here("data-raw", "yaml"), overwrite = TRUE)

# Check: reading back gives the same tables (see dev/check-yaml-roundtrip.R for the full
# comparison)
tabs <- read_milestones_yaml(here::here("data-raw", "yaml"))
sapply(tabs, nrow)
