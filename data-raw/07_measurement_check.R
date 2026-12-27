# Agreement of the package's length with the reviewed reference, repeatability to box placement, and accuracy on synthetic bodies.
a <- commandArgs(TRUE); P <- a[1]; C <- a[2]; for (f in list.files(file.path(P, "R"), full.names = TRUE)) if (basename(f) != "sysdata.rda") source(f)
T <- read.csv(file.path(C, "truth.csv")); set.seed(11); out <- list()
for (k in unique(T$k)) { x <- lv_read(sprintf("%s/full/%d.jpg", C, k)); for (i in which(T$k == k)) { b <- round(as.numeric(T[i, c("x0", "y0", "x1", "y1")])); d <- max(b[3] - b[1], b[4] - b[2]); L <- W <- numeric(9); ql <- NA
    for (r in 1:9) { q <- if (r == 1) b else round(b + runif(4, -.02, .10) * d * c(-1, -1, 1, 1)); q <- c(max(1, q[1]), max(1, q[2]), min(dim(x)[1], q[3]), min(dim(x)[2], q[4]))
      s <- lv_segment(x, q); m <- if (!is.null(s)) lv_midline(s$mask); L[r] <- if (is.null(m)) NA else m$length / s$scale; W[r] <- if (is.null(m)) NA else m$width / s$scale
      if (r == 1 && !is.null(m)) ql <- lv_quality(data.frame(area_px = sum(s$mask) / s$scale^2, length_px = L[1], width_px = W[1]), s, m) }
    out[[length(out) + 1]] <- data.frame(T[i, c("annotation_id", "k", "series", "step_code", "scene", "length_px", "length_usable", "issue")], pkg_px = L[1], width_px = W[1], quality = ql, rep_sd = sd(L[-1], na.rm = TRUE), rep_mean = mean(L[-1], na.rm = TRUE)) } }
M <- do.call(rbind, out); write.csv(M, file.path(C, "measure.csv"), row.names = FALSE)
u <- M[M$length_usable == "True" | M$length_usable == TRUE, ]; r <- log(u$pkg_px / u$length_px); cat("n", nrow(u), "bias% ", 100 * (exp(mean(r)) - 1), "median |err|%", 100 * median(abs(exp(r) - 1)), "within10%", mean(abs(exp(r) - 1) < .1), "\n")
ok <- u[u$quality == "ok", ]; r <- log(ok$pkg_px / ok$length_px); cat("quality ok n", nrow(ok), "median |err|%", 100 * median(abs(exp(r) - 1)), "within10%", mean(abs(exp(r) - 1) < .1), "\n"); print(u[abs(u$pkg_px / u$length_px - 1) > .1, c("k", "step_code", "length_px", "pkg_px", "quality")], row.names = FALSE)
cat("repeatability CV% median", 100 * median(M$rep_sd / M$rep_mean, na.rm = TRUE), "\n")
