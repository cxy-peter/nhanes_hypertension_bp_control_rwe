# Optional helper to download NHANES 2017-2018 source XPT files into data/raw/nhanes_2017_2018.

files <- c("DEMO_J", "BPX_J", "BPQ_J", "BMX_J", "DIQ_J", "SMQ_J", "MCQ_J")
outdir <- "data/raw/nhanes_2017_2018"
dir.create(outdir, recursive = TRUE, showWarnings = FALSE)

for (f in files) {
  url <- paste0("https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2017/DataFiles/", f, ".XPT")
  dest <- file.path(outdir, paste0(f, ".XPT"))
  message("Downloading ", url)
  utils::download.file(url, destfile = dest, mode = "wb")
}
message("Downloaded source XPT files to ", outdir)
