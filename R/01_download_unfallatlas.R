# Download Unfallatlas data (accidents with personal injury)
# Source: https://www.opengeodata.nrw.de/produkte/transport_verkehr/unfallatlas/

years    <- c(2019, 2022, 2023, 2024)
base_url <- "https://www.opengeodata.nrw.de/produkte/transport_verkehr/unfallatlas/"
out_dir  <- "data/raw/unfallatlas"

options(timeout = 600)
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

for (year in years) {
  file_name <- paste0("Unfallorte", year, "_EPSG25832_CSV.zip")
  zip_path  <- file.path(out_dir, file_name)

  if (!file.exists(zip_path)) {
    download.file(paste0(base_url, file_name), zip_path, mode = "wb")
  }

  unzip(zip_path, exdir = file.path(out_dir, year), junkpaths = TRUE)
}

# load data and look at columns
f <- list.files("data/raw/unfallatlas", pattern = "\\.(csv|txt)$", recursive = TRUE, full.names = TRUE)
f
for (x in f) print(readLines(x, n = 2))
