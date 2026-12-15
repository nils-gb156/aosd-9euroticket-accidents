# Combine the yearly Unfallatlas files into one clean point dataset
# Input:  data/raw/unfallatlas/<year>/*.csv or *.txt  (from 01_download_unfallatlas.R)
# Output: data/processed/accidents.gpkg

library(sf)

files <- list.files("data/raw/unfallatlas", pattern = "\\.(csv|txt)$",
                    recursive = TRUE, full.names = TRUE)

# Columns we keep (original names)
keep <- c("ULAND", "UREGBEZ", "UKREIS", "UGEMEINDE", "UJAHR", "UMONAT", "USTUNDE", "UWOCHENTAG", "UKATEGORIE", "UART", "UTYP1", "ULICHTVERH", "IstStrassenzustand", "IstRad", "IstPKW", "IstFuss", "IstKrad", "IstGkfz", "IstSonstige", "LINREFX", "LINREFY")

read_year <- function(file) {
  # read everything as text to keep leading zeros in the region codes
  d <- read.csv2(file, colClasses = "character")
  # 2019 uses a different name for the road condition column
  names(d)[names(d) == "STRZUSTAND"] <- "IstStrassenzustand"
  d[, keep]
}

acc <- do.call(rbind, lapply(files, read_year))

# English column names
names(acc) <- c("state", "gov_region", "district", "municipality", "year", "month", "hour", "weekday", "severity", "accident_kind", "accident_type", "light", "road_condition", "bike", "car", "pedestrian", "motorcycle", "goods_vehicle", "other", "x", "y")

# Region keys (official municipality key, AGS)
acc$district_id     <- paste0(acc$state, acc$gov_region, acc$district)
acc$municipality_id <- paste0(acc$district_id, acc$municipality)

# Numbers: codes to integer, coordinates use a decimal comma
int_cols <- c("year", "month", "hour", "weekday", "severity", "accident_kind", "accident_type", "light", "road_condition", "bike", "car", "pedestrian", "motorcycle", "goods_vehicle", "other")
acc[int_cols] <- lapply(acc[int_cols], as.integer)
acc$x <- as.numeric(sub(",", ".", acc$x))
acc$y <- as.numeric(sub(",", ".", acc$y))

# Study period: May to September
acc <- acc[acc$month %in% 5:9, ]

# Mecklenburg-Vorpommern (state 13) is missing in 2019 -> drop it in all years
acc <- acc[acc$state != "13", ]

# Points in ETRS89 / UTM 32N
acc <- st_as_sf(acc, coords = c("x", "y"), crs = 25832)

dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)
st_write(acc, "data/processed/accidents.gpkg", delete_dsn = TRUE)

# Quick check: accidents per year and month
table(acc$year, acc$month)
