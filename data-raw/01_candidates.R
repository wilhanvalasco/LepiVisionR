# Candidate regions of every photograph, using the package's own code.
# usage: Rscript 01_candidates.R <package dir> <work dir> <part> <parts>
a <- commandArgs(TRUE); part <- as.integer(a[3]); n <- as.integer(a[4])
for (f in list.files(file.path(a[1], "R"), "\\.R$", full.names = TRUE)) source(f)
ks <- sort(as.integer(sub("\\.jpg$", "", list.files(file.path(a[2], "full"))))); ks <- ks[seq_along(ks) %% n == part %% n]
R <- lapply(ks, function(k) { x <- lv_read(sprintf("%s/full/%d.jpg", a[2], k)); s <- 2016 / max(dim(x)[1:2]); y <- lv_resize(x, s)
  cd <- lv_candidates(y); list(k = k, s = s, f = cd$features, box = cd$box, dim = dim(y)[1:2]) })
saveRDS(R, sprintf("%s/cand_%d.rds", a[2], part))
