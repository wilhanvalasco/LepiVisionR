# Image input and colour ----------------------------------------------------

#' @noRd
lv_read <- function(path) {
  if (!file.exists(path)) stop("Image not found: ", path, call. = FALSE)
  im <- tryCatch(magick::image_read(path), error = function(e)
    stop("Could not read '", basename(path), "'. ", conditionMessage(e), call. = FALSE))
  im <- magick::image_orient(im[1])
  im <- magick::image_convert(im, colorspace = "sRGB", depth = 8)
  d <- magick::image_data(im, channels = "rgb")
  x <- aperm(array(as.integer(unclass(d)), dim = dim(d)), c(2, 3, 1)) # width x height x 3
  storage.mode(x) <- "double"
  x
}

#' sRGB (0-255) to CIELAB, D65. x: array w x h x 3
#' @noRd
lv_lab <- function(x) {
  lut <- (0:255) / 255
  lut <- ifelse(lut <= 0.04045, lut / 12.92, ((lut + 0.055) / 1.055)^2.4)
  dm <- dim(x)
  i <- pmin(pmax(round(x), 0), 255) + 1
  r <- lut[i[, , 1]]; g <- lut[i[, , 2]]; b <- lut[i[, , 3]]
  f <- function(t) ifelse(t > 0.008856452, t^(1 / 3), 7.787037 * t + 16 / 116)
  X <- f((0.4124564 * r + 0.3575761 * g + 0.1804375 * b) / 0.95047)
  Y <- f(0.2126729 * r + 0.7151522 * g + 0.0721750 * b)
  Z <- f((0.0193339 * r + 0.1191920 * g + 0.9503041 * b) / 1.08883)
  array(c(116 * Y - 16, 500 * (X - Y), 200 * (Y - Z)), dim = dm)
}

#' @noRd
lv_resize <- function(x, scale) {
  if (abs(scale - 1) < 1e-9) return(x)
  w <- max(1L, round(dim(x)[1] * scale)); h <- max(1L, round(dim(x)[2] * scale))
  im <- imager::as.cimg(array(x, c(dim(x)[1:2], 1, 3)))
  # moving average when shrinking, cubic when enlarging
  y <- imager::resize(im, w, h, interpolation_type = if (scale < 1) 2L else 5L)
  y <- array(as.numeric(y), c(w, h, 3)); y[y < 0] <- 0; y[y > 255] <- 255
  y
}

lv_blur <- function(m, sigma) {
  matrix(as.numeric(imager::isoblur(imager::as.cimg(m), sigma, gaussian = TRUE)), nrow(m))
}
lv_grow <- function(m, n) matrix(as.numeric(imager::dilate_square(imager::as.cimg(m * 1), n)) > .5, nrow(m))
lv_shrink <- function(m, n) matrix(as.numeric(imager::erode_square(imager::as.cimg(m * 1), n)) > .5, nrow(m))
lv_open <- function(m, n) lv_grow(lv_shrink(m, n), n)
lv_close <- function(m, n) lv_shrink(lv_grow(m, n), n)
lv_label <- function(m) {
  l <- matrix(as.integer(imager::label(imager::as.cimg(m * 1), high_connectivity = TRUE)), nrow(m))
  l[!m] <- NA_integer_
  l[] <- match(l, sort(unique(l[m]))); l[is.na(l)] <- 0L
  l
}
lv_dist <- function(m) {
  p <- matrix(0, nrow(m) + 2, ncol(m) + 2); p[2:(nrow(m) + 1), 2:(ncol(m) + 1)] <- m
  d <- matrix(as.numeric(imager::distance_transform(imager::as.cimg(p), 0)), nrow(p))
  d[2:(nrow(m) + 1), 2:(ncol(m) + 1), drop = FALSE]
}
lv_fill <- function(m, max_fraction = 0.08) {
  p <- matrix(TRUE, nrow(m) + 2, ncol(m) + 2); p[2:(nrow(m) + 1), 2:(ncol(m) + 1)] <- !m
  l <- lv_label(p); n <- tabulate(l[l > 0]); keep <- which(n < max_fraction * sum(m)); keep <- setdiff(keep, l[1, 1])
  h <- matrix(l %in% keep, nrow(p))[2:(nrow(m) + 1), 2:(ncol(m) + 1), drop = FALSE]
  m | h
}
lv_otsu <- function(v) {
  b <- seq(min(v), max(v), length.out = 257); if (b[1] == b[257]) return(b[1])
  h <- tabulate(findInterval(v, b, all.inside = TRUE), 256); mid <- (b[-1] + b[-257]) / 2
  w <- cumsum(h); mu <- cumsum(h * mid); n <- w[256]
  s <- (mu[256] * w / n - mu)^2 / (w * (n - w)); s[!is.finite(s)] <- -Inf
  mid[which.max(s)]
}
