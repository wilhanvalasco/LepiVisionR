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

# The operations below are written in base R on purpose: no compiled image library, so nothing
# beyond 'magick' has to be installed on any system.

#' Area average when shrinking, Catmull-Rom interpolation when enlarging
#' @noRd
lv_resize <- function(x, scale) {
  if (abs(scale - 1) < 1e-9) return(x)
  d <- dim(x); w <- max(1L, round(d[1] * scale)); h <- max(1L, round(d[2] * scale)); out <- array(0, c(w, h, d[3]))
  f <- if (scale < 1) lv_shrink_dim else lv_enlarge_dim
  for (k in seq_len(d[3])) out[, , k] <- t(f(t(f(matrix(x[, , k], d[1]), w)), h))
  out[out < 0] <- 0; out[out > 255] <- 255
  out
}
lv_shrink_dim <- function(m, n) {
  nr <- nrow(m); nc <- ncol(m); s <- rbind(0, matrix(cumsum(m), nr)); s[1, ] <- c(0, s[nr + 1, -nc])
  e <- seq(0, nr, length.out = n + 1); i <- pmin(floor(e), nr - 1); f <- e - i
  v <- s[i + 1, , drop = FALSE] * (1 - f) + s[i + 2, , drop = FALSE] * f
  (v[-1, , drop = FALSE] - v[-(n + 1), , drop = FALSE]) * n / nr
}
lv_enlarge_dim <- function(m, n) {
  nr <- nrow(m); p <- (seq_len(n) - .5) * nr / n + .5; i <- floor(p); t <- p - i; g <- function(k) m[pmin(pmax(i + k, 1), nr), , drop = FALSE]
  g(-1) * (-t^3 + 2 * t^2 - t) / 2 + g(0) * (3 * t^3 - 5 * t^2 + 2) / 2 + g(1) * (-3 * t^3 + 4 * t^2 + t) / 2 + g(2) * (t^3 - t^2) / 2
}

#' Gaussian blur with replicated borders; three box passes for wide kernels
#' @noRd
lv_blur <- function(m, sigma) t(lv_blur_dim(t(lv_blur_dim(m, sigma)), sigma))
lv_blur_dim <- function(m, sigma) {
  n <- nrow(m)
  if (sigma <= 4) {
    r <- max(1L, ceiling(3 * sigma)); w <- stats::dnorm(0:r, sd = sigma); w <- w / (w[1] + 2 * sum(w[-1])); i <- seq_len(n); a <- m * w[1]
    for (k in seq_len(r)) a <- a + w[k + 1] * (m[pmax(i - k, 1L), , drop = FALSE] + m[pmin(i + k, n), , drop = FALSE])
    return(a)
  }
  r <- (sqrt(4 * sigma^2 + 1) - 1) / 2; k <- floor(r); f <- r - k; P <- 3L * (k + 2L)
  z <- m[pmin(pmax(seq(1 - P, n + P), 1), n), , drop = FALSE]; nr <- nrow(z)
  for (pass in 1:3) {
    s <- matrix(cumsum(z), nr); i <- seq_len(nr); hi <- pmin(i + k, nr); lo <- pmax(i - k - 1L, 1L)
    z <- (s[hi, , drop = FALSE] - s[lo, , drop = FALSE] + f * (z[pmin(i + k + 1L, nr), , drop = FALSE] + z[pmax(i - k - 1L, 1L), , drop = FALSE])) / (2 * k + 1 + 2 * f)
  }
  z[P + seq_len(n), , drop = FALSE]
}

# binary morphology with an n x n square, by counting pixels in the window
lv_grow <- function(m, n) t(lv_grow_dim(t(lv_grow_dim(m, n %/% 2L)), n %/% 2L))
lv_grow_dim <- function(m, r) {
  if (r < 1) return(m); n <- nrow(m); s <- rbind(0L, matrix(cumsum(as.integer(m)), n)); s[1, ] <- c(0L, s[n + 1, -ncol(m)]); i <- seq_len(n)
  s[pmin(i + r, n) + 1L, , drop = FALSE] - s[pmax(i - r, 1L), , drop = FALSE] > 0L
}
lv_shrink <- function(m, n) !lv_grow(!m, n)
lv_open <- function(m, n) lv_grow(lv_shrink(m, n), n)
lv_close <- function(m, n) lv_shrink(lv_grow(m, n), n)

#' Connected components (8 neighbours): runs along columns, joined by overlap
#' @noRd
lv_label <- function(m) {
  nr <- nrow(m); nc <- ncol(m); out <- matrix(0L, nr, nc); if (!any(m)) return(out)
  v <- as.integer(rbind(FALSE, m, FALSE)); d <- diff(c(0L, v)); s <- which(d == 1L); e <- which(d == -1L) - 1L; n <- length(s); w <- nr + 2L
  a <- findInterval(s + w - 2L, e) + 1L; b <- findInterval(e + w + 1L, s); len <- pmax(b - a + 1L, 0L)
  i <- rep.int(seq_len(n), len); j <- sequence(len, from = a); par <- seq_len(n)
  repeat {
    pi <- par[i]; pj <- par[j]; q <- which(pi != pj); if (!length(q)) break
    i <- i[q]; j <- j[q]; hi <- pmax(pi[q], pj[q]); lo <- pmin(pi[q], pj[q]); o <- order(lo, decreasing = TRUE); par[hi[o]] <- lo[o]
    repeat { up <- par[par]; if (identical(up, par)) break; par <- up }
  }
  id <- match(par, sort(unique(par))); z <- integer(length(v)); z[sequence(e - s + 1L, from = s)] <- rep.int(id, e - s + 1L)
  out[] <- matrix(z, w)[2:(nr + 1), ]; out
}

#' Euclidean distance to the background
#' @noRd
lv_dist <- function(m) {
  z <- matrix(FALSE, nrow(m) + 2, ncol(m) + 2); z[2:(nrow(m) + 1), 2:(ncol(m) + 1)] <- m; n <- nrow(z); k <- ncol(z)
  p <- row(z); up <- matrix(cummax(ifelse(z, 0L, p + (col(z) - 1L) * n)), n) - (col(z) - 1L) * n; f <- z[n:1, , drop = FALSE]
  dn <- matrix(cummax(ifelse(f, 0L, p + (col(z) - 1L) * n)), n) - (col(z) - 1L) * n
  g <- pmin(p - up, (p - dn)[n:1, , drop = FALSE]); dim(g) <- dim(z); g <- g^2; d <- g; j <- 1L
  while (j < k && j^2 < max(d)) { l <- pmax(seq_len(k) - j, 1L); r <- pmin(seq_len(k) + j, k); d <- pmin(d, g[, l, drop = FALSE] + j^2, g[, r, drop = FALSE] + j^2); dim(d) <- dim(z); j <- j + 1L }
  sqrt(d)[2:(nrow(m) + 1), 2:(ncol(m) + 1), drop = FALSE]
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
