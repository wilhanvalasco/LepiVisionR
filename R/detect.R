# Candidate regions and screening ------------------------------------

lv_feature_names <- c("log_area", "elongation", "log_width", "solidity", "ring_leaf", "abs_dL", "da", "abs_db", "sdL", "dE",
                      "ring_dE", "edge", "ring_sdL", "wide_leaf", "wide_dE", "Lmean", "amean", "fill")

#' Relative-colour maps: how different each pixel is from the leaf around it
#' @noRd
lv_maps <- function(x) {
  lab <- lv_lab(x); L <- lab[, , 1]; a <- lab[, , 2]; b <- lab[, , 3]
  leaf <- lv_blur(a, 1) < -8 & b > 5 & L > 12
  leaf <- lv_open(leaf, 5)
  s <- max(dim(L)) / 50
  w <- lv_blur(leaf * 1, s); loc <- function(v) lv_blur(v * leaf, s) / pmax(w, 1e-3)
  dL <- L - loc(L); da <- a - loc(a); db <- b - loc(b)
  list(L = L, a = a, b = b, leaf = leaf, dL = dL, da = da, db = db, dE = sqrt(dL^2 + da^2 + db^2), support = w)
}

#' @noRd
lv_candidates <- function(x, min_length = 14) {
  mp <- lv_maps(x); n <- max(dim(mp$L)); as <- lv_blur(mp$da, 0.8)
  near <- lv_grow(mp$leaf, 2 * round(n / 130) + 1)
  soil <- lv_blur(mp$L, 1) < 24 & sqrt(mp$a^2 + mp$b^2) < 16
  out <- list(); k <- 0L
  bright <- lv_blur(mp$dL, 0.8); dim_soil <- lv_blur(mp$L, 1) < 34 & sqrt(mp$a^2 + mp$b^2) < 18
  # colour departure (two levels), the same without soil for bodies overhanging the leaf, and bright bodies
  sets <- list(as > 7 & near, as > 13 & near, as > 9 & near & !soil, as > 9 & near & !dim_soil,
               bright > 13 & near & mp$support > 0.3, bright > 20 & near)
  for (m in sets) {
    m <- lv_close(m & mp$support > 0.08, 3); l <- lv_label(m); if (!max(l)) next
    sz <- tabulate(l[l > 0]); ids <- which(sz >= min_length * 2.5 & sz <= 0.025 * length(m))
    if (!length(ids)) next
    w <- which(matrix(l %in% ids, nrow(l)), arr.ind = TRUE); lab <- l[w]; sp <- split(seq_len(nrow(w)), lab)
    for (ix in sp) {
      p <- w[ix, , drop = FALSE]; f <- lv_blob(p, mp); if (is.null(f)) next
      if (f$len < min_length || f$len > n * 0.4) next
      k <- k + 1L; out[[k]] <- f
    }
  }
  if (!k) return(NULL)
  F <- do.call(rbind, lapply(out, function(f) f$x)); colnames(F) <- lv_feature_names
  B <- do.call(rbind, lapply(out, function(f) f$box)); colnames(B) <- c("x0", "y0", "x1", "y1")
  list(features = F, box = B)
}

lv_blob <- function(p, mp) {
  x0 <- min(p[, 1]); x1 <- max(p[, 1]); y0 <- min(p[, 2]); y1 <- max(p[, 2]); nr <- nrow(mp$L); nc <- ncol(mp$L)
  edge <- x0 <= 1 || y0 <= 1 || x1 >= nr || y1 >= nc
  hw <- max(4L, min(40L, round(1.2 * min(x1 - x0, y1 - y0, 2 * sqrt(nrow(p)))))); pd <- hw + 4L; X0 <- max(1, x0 - pd); X1 <- min(nr, x1 + pd); Y0 <- max(1, y0 - pd); Y1 <- min(nc, y1 + pd)
  m <- matrix(FALSE, X1 - X0 + 1, Y1 - Y0 + 1); m[cbind(p[, 1] - X0 + 1, p[, 2] - Y0 + 1)] <- TRUE
  if (nrow(p) > 250) m <- lv_fill(m, 0.6)
  area <- sum(m); d <- lv_dist(m); width <- max(2 * max(d) - 1, 1)
  # length of an equivalent ribbon: robust to curvature and cheap
  len <- max(area / (0.8 * width), sqrt((x1 - x0)^2 + (y1 - y0)^2) * 0.8)
  h <- if (area > 3) { g <- grDevices::chull(p); q <- p[g, , drop = FALSE]; j <- c(2:nrow(q), 1)
    abs(sum(q[, 1] * q[j, 2] - q[j, 1] * q[, 2])) / 2 + nrow(q) } else 1
  ring <- lv_grow(m, 9) & !lv_grow(m, 3); sub <- function(z) z[X0:X1, Y0:Y1]
  L <- sub(mp$L)[m]; wide <- lv_grow(m, 2L * hw + 1L) & !lv_grow(m, 3); if (!any(ring)) return(NULL)
  v <- c(log(area), len / width, log(width), min(1.2, area / max(h, 1)), mean(sub(mp$leaf)[ring]),
         abs(mean(sub(mp$dL)[m])), mean(sub(mp$da)[m]), abs(mean(sub(mp$db)[m])), stats::sd(L),
         mean(sub(mp$dE)[m]), mean(sub(mp$dE)[ring]), edge * 1,
         stats::sd(sub(mp$L)[ring]), mean(sub(mp$leaf)[wide]), mean(sub(mp$dE)[wide]), mean(L), mean(sub(mp$a)[m]),
         area / ((x1 - x0 + 1) * (y1 - y0 + 1)))
  if (any(!is.finite(v))) return(NULL)
  list(x = v, box = c(x0, y0, x1, y1), len = len)
}

#' Random forest evaluated in base R: nodes of all trees in one table
#' @noRd
lv_predict <- function(model, F) {
  t <- model$trees; n <- nrow(F); k <- length(t$root); node <- rep(t$root, each = n); row <- rep(seq_len(n), k)
  live <- which(t$left[node] > 0L)
  while (length(live)) {
    q <- node[live]; go <- F[cbind(row[live], t$feature[q])] <= t$cut[q]
    node[live] <- ifelse(go, t$left[q], t$right[q]); live <- live[t$left[node[live]] > 0L]
  }
  rowMeans(matrix(t$prob[node], n))
}

lv_iou <- function(a, b) {
  w <- pmin(a[3], b[, 3]) - pmax(a[1], b[, 1]) + 1; h <- pmin(a[4], b[, 4]) - pmax(a[2], b[, 2]) + 1
  i <- pmax(w, 0) * pmax(h, 0); s <- function(z) (z[, 3] - z[, 1] + 1) * (z[, 4] - z[, 2] + 1)
  sa <- (a[3] - a[1] + 1) * (a[4] - a[2] + 1)
  cbind(iou = i / (sa + s(b) - i), cover = i / pmin(sa, s(b)))
}
lv_nms <- function(box, score) {
  o <- order(-score); keep <- integer()
  while (length(o)) { i <- o[1]; keep <- c(keep, i); o <- o[-1]; if (!length(o)) break
    v <- lv_iou(box[i, ], box[o, , drop = FALSE]); o <- o[v[, 1] < 0.2 & v[, 2] < 0.6] }
  keep
}
