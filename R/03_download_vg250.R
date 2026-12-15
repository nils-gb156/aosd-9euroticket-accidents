# Download district boundaries with population (VG250-EW, BKG, as of 31.12.2022)
# Source: https://daten.gdz.bkg.bund.de/produkte/vg/vg250-ew_ebenen_1231/2022/
# Output: data/processed/districts.gpkg

library(sf)

url     <- "https://daten.gdz.bkg.bund.de/produkte/vg/vg250-ew_ebenen_1231/2022/vg250-ew_12-31.utm32s.gpkg.ebenen.zip"
out_dir <- "data/raw/vg250"
zip_path <- file.path(out_dir, "vg250-ew_2022.zip")

options(timeout = 600)
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

if (!file.exists(zip_path)) {
  download.file(url, zip_path, mode = "wb")
}
unzip(zip_path, exdir = out_dir)

# Find the GeoPackage inside the unzipped folders
gpkg <- list.files(out_dir, pattern = "\\.gpkg$", recursive = TRUE, full.names = TRUE)[1]
st_layers(gpkg)

# District layer (Kreise); GF == 4 keeps the land areas (one row per district)
districts <- st_read(gpkg, layer = "vg250_krs")
districts <- districts[districts$GF == 4, ]

# Keep only what we need: district key, name, population
districts <- districts[, c("AGS", "GEN", "EWZ")]
names(districts)[1:3] <- c("district_id", "name", "population")

dir.create("data/processed", showWarnings = FALSE)
st_write(districts, "data/processed/districts.gpkg", delete_dsn = TRUE)

nrow(districts)   # should be 400 districts
