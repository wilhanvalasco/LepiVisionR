a <- commandArgs(TRUE); C <- a[1]; n <- read.csv(file.path(C, "forest_nodes.csv")); j <- readLines(file.path(C, "forest.json"), warn = FALSE)
r <- as.integer(strsplit(sub('.*"roots": \\[([^]]*)\\].*', "\\1", j), ",")[[1]])
lv_default_model <- list(version = "forest-2026.12", side = 2016, threshold = round(as.numeric(readLines(file.path(C, "forest_thr.txt"), warn = FALSE)), 3),
  trees = list(root = r, feature = as.integer(n$feature), cut = signif(n$cut, 7), left = as.integer(n$left), right = as.integer(n$right), prob = round(n$prob, 4)))
save(lv_default_model, file = "R/sysdata.rda", compress = "xz"); print(file.size("R/sysdata.rda")); print(lv_default_model$threshold)
