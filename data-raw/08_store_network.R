# Stores the trained network (exported by data-raw/network/export.py) beside the random forest of 0.2.0.
a <- commandArgs(TRUE); j <- jsonlite::fromJSON(paste0(a[1], ".json"), simplifyVector = FALSE); s <- jsonlite::fromJSON(a[2]); load("R/sysdata.rda")
lv_network <- list(raw = readBin(paste0(a[1], ".bin"), "raw", file.size(paste0(a[1], ".bin"))),
  layers = lapply(j$layers, function(l) list(name = l$name, shape = as.integer(unlist(l$shape)), stride = as.integer(l$stride), at = as.integer(l$at))),
  blocks = lapply(j$blocks, function(b) list(skip = b$skip, out = b$out)), settings = s)
save(lv_default_model, lv_network, file = "R/sysdata.rda", compress = "xz", version = 2); print(file.size("R/sysdata.rda")); str(s)
