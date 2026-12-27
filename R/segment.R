#' Segment one body inside a box at full resolution
#' @param x image array (0-255), box in pixels.
#' @noRd
lv_segment <- function(x, box, target = 260) {
  bw <- box[3] - box[1] + 1; bh <- box[4] - box[2] + 1; pad <- max(6, round(0.12 * max(bw, bh)))
  X0 <- max(1, box[1] - pad); Y0 <- max(1, box[2] - pad); X1 <- min(dim(x)[1], box[3] + pad); Y1 <- min(dim(x)[2], box[4] + pad)
  z <- min(4, target / max(X1 - X0, Y1 - Y0)); cr <- lv_resize(x[X0:X1, Y0:Y1, , drop = FALSE], z)
  lab <- lv_lab(cr); a <- lv_blur(lab[, , 2], 1.2); L <- lv_blur(lab[, , 1], 1.2); ch <- sqrt(lab[, , 2]^2 + lab[, , 3]^2)
  leaf <- a < -8
  # colour or lightness, whichever separates the centre from the border of the crop better
  rim <- matrix(TRUE, nrow(a), ncol(a)); e <- max(3, round(pad * z * .7)); rim[(e + 1):(nrow(a) - e), (e + 1):(ncol(a) - e)] <- FALSE
  sep <- function(v) { t <- lv_otsu(as.numeric(v)); f <- v > t; if (!any(f) || all(f)) return(0)
    (mean(v[f]) - stats::median(v[rim])) / (stats::mad(v[rim]) + 2) * (1 - mean(f[rim])) }
  use_L <- sep(L) > 1.5 * sep(a) && mean(leaf) > 0.5
  v <- if (use_L) L else a; m <- v > lv_otsu(as.numeric(v))
  # when soil is in the box, separate body and soil by lightness
  soil <- !leaf & L < 26 & ch < 14
  if (!use_L && mean(soil) > 0.12) {
    tl <- lv_otsu(L[!leaf]); br <- !leaf & L > tl
    if (mean(L[br]) > 34 && sum(br) > 0.15 * sum(!leaf)) m <- br
  }
  m <- lv_close(m, 5); m <- lv_open(m, max(3, 2 * round(0.006 * max(dim(m))) + 1))
  l <- lv_label(m); if (!max(l)) return(NULL)
  cx <- nrow(m) / 2; cy <- ncol(m) / 2
  sc <- vapply(seq_len(max(l)), function(i) { w <- which(l == i, arr.ind = TRUE)
    nrow(w) / (1 + (mean((w[, 1] - cx)^2) / cx^2 + mean((w[, 2] - cy)^2) / cy^2)) }, 0)
  m <- lv_fill(l == which.max(sc))
  list(mask = m, scale = z, origin = c(X0, Y0), touches = any(m[1, ], m[nrow(m), ], m[, 1], m[, ncol(m)]))
}

#' @noRd
lv_contour <- function(m) {
  z <- matrix(0, nrow(m) + 2, ncol(m) + 2); z[2:(nrow(m) + 1), 2:(ncol(m) + 1)] <- m
  c0 <- grDevices::contourLines(seq_len(nrow(z)) - 1, seq_len(ncol(z)) - 1, z, levels = 0.5)
  if (!length(c0)) return(NULL)
  c0 <- c0[[which.max(vapply(c0, function(q) length(q$x), 0L))]]
  cbind(c0$x, c0$y)
}
