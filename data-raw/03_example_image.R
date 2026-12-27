# Synthetic example (no real photograph is distributed). 10 px = 1 mm.
set.seed(7); W <- 1400; H <- 1000
x <- matrix(seq_len(W), W, H); y <- matrix(rep(seq_len(H), each = W), W, H)
sm <- function(m, s) matrix(as.numeric(imager::isoblur(imager::as.cimg(m), s)), W)
nz <- function(s, a) { z <- sm(matrix(rnorm(W * H), W), s); z / sd(z) * a }
im <- array(0, c(W, H, 3)); base <- c(196, 160, 118); g0 <- nz(6, 7) + nz(1.2, 5); for (k in 1:3) im[, , k] <- base[k] + g0
leaf <- function(im, cx, cy, a, b, th, col) { u <- (x - cx) * cos(th) + (y - cy) * sin(th); v <- -(x - cx) * sin(th) + (y - cy) * cos(th)
  r <- (u / a)^2 + (v / (b * (1 - .22 * u / a)))^2; al <- pmin(pmax(sm((r < 1) * 1, 1.2), 0), 1)
  vein <- exp(-(v / 2.4)^2); for (q in seq(-.75, .6, .27)) vein <- pmax(vein, .55 * exp(-((abs(v) * .75 - (u - q * a)) / 2.2)^2) * (u > q * a))
  t <- nz(10, 4) + nz(1.5, 3); for (k in 1:3) im[, , k] <- im[, , k] * (1 - al) + al * (col[k] + t + c(38, 34, 24)[k] * vein); im }
im <- leaf(im, 480, 520, 430, 290, .25, c(74, 112, 38)); im <- leaf(im, 1060, 430, 310, 215, -.7, c(88, 124, 44))
body <- function(im, x0, y0, len, w, th, bend, dark, light) { n <- 400; s <- seq(0, len - w, length.out = n); a <- th + bend * (s / len - .5); px <- x0 + cumsum(c(0, diff(s)) * cos(a)); py <- y0 + cumsum(c(0, diff(s)) * sin(a))
  i <- max(1, floor(min(px) - w)):ceiling(max(px) + w); j <- max(1, floor(min(py) - w)):ceiling(max(py) + w); q <- as.matrix(expand.grid(i, j)); d <- rep(Inf, nrow(q)); b <- integer(nrow(q))
  for (k in seq_len(n)) { e <- (q[, 1] - px[k])^2 + (q[, 2] - py[k])^2; h <- e < d; d[h] <- e[h]; b[h] <- k }
  d <- sqrt(d); sd <- (q[, 1] - px[b]) * -sin(a[b]) + (q[, 2] - py[b]) * cos(a[b]); al <- pmin(pmax(w / 2 - d + .5, 0), 1); st <- pmin(1, exp(-((abs(sd) - w * .27) / (w * .07))^2) + .25 * (sin(s[b] / w * 7) > .75))
  for (k in 1:3) { z <- im[, , k]; ij <- q; z[ij] <- z[ij] * (1 - al) + al * (dark[k] * (1 - st) + light[k] * st) * (1.05 - .35 * (d / (w / 2))^2); im[, , k] <- z }
  list(im = im, row = data.frame(x0 = min(px) - w / 2, y0 = min(py) - w / 2, x1 = max(px) + w / 2, y1 = max(py) + w / 2, length_mm = len / 10)) }
B <- list(); add <- function(...) { r <- body(im, ...); im <<- r$im; B[[length(B) + 1]] <<- r$row }
add(230, 470, 300, 42, .1, 1.1, c(52, 42, 34), c(206, 176, 126)); add(560, 640, 130, 20, -.6, .5, c(60, 50, 40), c(214, 190, 140)); add(1010, 420, 62, 11, .9, .2, c(84, 74, 62), c(190, 176, 150))
im[im < 0] <- 0; im[im > 255] <- 255; for (k in 1:3) im[, , k] <- sm(im[, , k], .7)
png::writePNG(aperm(im, c(2, 1, 3)) / 255, "inst/extdata/example_larvae.png"); write.csv(do.call(rbind, B), "inst/extdata/example_truth.csv", row.names = FALSE)
