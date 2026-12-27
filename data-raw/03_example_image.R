# Synthetic images with bodies of known size, used only in the tests. 10 px = 1 mm.
# usage, from the package root: Rscript data-raw/03_example_image.R
source("R/image.R"); W <- 1400; H <- 1000
X <- matrix(seq_len(W), W, H); Y <- matrix(rep(seq_len(H), each = W), W, H)
nz <- function(s, a) { z <- lv_blur(matrix(rnorm(W * H), W), s); z / sd(z) * a }
ground <- function(soil) { b <- if (soil) c(62, 48, 38) else c(196, 160, 118); g <- nz(7, if (soil) 9 else 7) + nz(1.4, if (soil) 10 else 5); im <- array(0, c(W, H, 3)); for (k in 1:3) im[, , k] <- b[k] + g; im }
leaf <- function(im, cx, cy, a, b, th, col) {
  u <- (X - cx) * cos(th) + (Y - cy) * sin(th); v <- -(X - cx) * sin(th) + (Y - cy) * cos(th); t <- u / a; edge <- b * pmax(0, 1 - abs(t)^2.3)^.62 * (1 - .24 * t); d <- edge - abs(v); d[abs(t) > 1] <- -50
  sh <- lv_blur((d > 0) * 1, 9); sh <- sh[pmax(1, seq_len(W) - 9), pmax(1, seq_len(H) - 12)]; al <- pmin(pmax(lv_blur((d > 0) * 1, 1.1), 0), 1); vein <- exp(-(v / (3.4 * (1 - .6 * pmax(-1, pmin(1, t)))))^2)
  for (q in seq(-.82, .66, .165)) vein <- pmax(vein, .5 * exp(-((abs(v) * .82 - (u - q * a) + .0009 * v^2) / 2)^2) * (u > q * a)); lob <- lv_blur(abs(sin((abs(v) * .82 - u) / (.165 * a) * pi)), 3) * 9; tx <- nz(16, 4) + nz(1.6, 3) + lob - 5 + 7 * (v > 0)
  for (k in 1:3) im[, , k] <- (im[, , k] * (1 - .45 * sh)) * (1 - al) + al * (col[k] + tx + c(40, 40, 26)[k] * vein); im }
body <- function(im, x0, y0, len, w, th, bend, dark, light) {
  n <- 500; s <- seq(0, len - w, length.out = n); a <- th + bend * (s / len - .5); px <- x0 + cumsum(c(0, diff(s)) * cos(a)); py <- y0 + cumsum(c(0, diff(s)) * sin(a)); g <- w
  i <- max(1, floor(min(px) - g)):min(W, ceiling(max(px) + g)); j <- max(1, floor(min(py) - g)):min(H, ceiling(max(py) + g)); q <- as.matrix(expand.grid(i, j)); d <- rep(Inf, nrow(q)); b <- integer(nrow(q))
  for (k in seq_len(n)) { e <- (q[, 1] - px[k])^2 + (q[, 2] - py[k])^2; h <- e < d; d[h] <- e[h]; b[h] <- k }
  d <- sqrt(d); sg <- s[b] / w * 2 * pi * 1.15; hw <- w / 2 * (1 - .05 * (sin(sg) > .86)); sd <- (q[, 1] - px[b]) * -sin(a[b]) + (q[, 2] - py[b]) * cos(a[b]); al <- pmin(pmax(hw - d + .5, 0), 1); shd <- pmin(pmax((w * .75 - d) / (w * .3), 0), 1) * .4
  st <- pmin(1, exp(-((abs(sd) - w * .29) / (w * .06))^2) + .18 * (sin(sg) > .7)); head <- b > n * .955; lit <- 1.12 - .5 * (d / (w / 2))^2 + .12 * exp(-((sd + w * .16) / (w * .12))^2)
  for (k in 1:3) { z <- im[, , k]; c1 <- (dark[k] * (1 - st) + light[k] * st) * lit; c1[head] <- c(112, 66, 38)[k] * lit[head]; z[q] <- (z[q] * (1 - shd)) * (1 - al) + al * c1; im[, , k] <- z }
  list(im = im, row = data.frame(x0 = min(px) - w / 2, y0 = min(py) - w / 2, x1 = max(px) + w / 2, y1 = max(py) + w / 2, length_mm = len / 10)) }
finish <- function(im) { for (k in 1:3) im[, , k] <- lv_blur(im[, , k], .7); im[im < 0] <- 0; im[im > 255] <- 255; im }
save_as <- function(im, f, ...) magick::image_write(magick::image_read(aperm(im, c(2, 1, 3)) / 255), f, ...)
tone <- list(c(52, 42, 34, 206, 176, 126), c(96, 72, 50, 214, 186, 140), c(64, 58, 52, 190, 182, 168), c(120, 92, 62, 226, 200, 152))
scene <- function(seed, soil, leaves, larvae, f, ...) { set.seed(seed); im <- ground(soil); for (l in leaves) im <- leaf(im, l[1], l[2], l[3], l[4], l[5], c(l[6], l[6] + 38, l[6] * .5)); R <- list()
  for (b in larvae) { c0 <- tone[[b[7]]]; z <- body(im, b[1], b[2], b[3], b[4], b[5], b[6], c0[1:3], c0[4:6]); im <- z$im; R[[length(R) + 1]] <- z$row }; save_as(finish(im), f, ...); cbind(image = basename(f), do.call(rbind, R)) }
dir.create("tests/testthat/synthetic/batch", showWarnings = FALSE)
T1 <- scene(7, FALSE, list(c(480, 520, 450, 270, .25, 74), c(1060, 430, 320, 200, -.7, 86)), list(c(230, 470, 300, 42, .1, 1.1, 1), c(560, 640, 130, 20, -.6, .5, 2), c(1010, 420, 62, 11, .9, .2, 3)), "tests/testthat/synthetic/example_larvae.jpg", format = "jpeg", quality = 93)
write.csv(T1, "tests/testthat/synthetic/example_truth.csv", row.names = FALSE)
L <- function(a, b, s = 70) list(c(470, 540, 440, 265, a, s), c(1050, 430, 330, 205, b, s + 12)); j <- function(i) sprintf("tests/testthat/synthetic/batch/plant_%02d.jpg", i)
B <- rbind(scene(11, FALSE, L(.2, -.6), list(c(300, 520, 84, 14, .4, .5, 1), c(960, 450, 58, 10, -.5, .3, 3)), j(1), format = "jpeg", quality = 88),
  scene(12, TRUE, L(-.25, .5, 78), list(c(330, 560, 210, 30, -.2, .9, 2), c(1000, 400, 118, 18, .7, -.6, 1), c(560, 420, 66, 11, .3, .3, 4)), j(2), format = "jpeg", quality = 88),
  scene(13, FALSE, L(.45, -.3, 66), list(c(290, 430, 340, 46, .5, -.9, 1)), j(3), format = "jpeg", quality = 88),
  scene(14, TRUE, L(0, .8, 74), list(c(340, 480, 150, 22, .3, 1.2, 4), c(1010, 330, 172, 25, 1.2, .5, 2)), j(4), format = "jpeg", quality = 88),
  scene(15, FALSE, L(.1, -.9, 82), list(c(360, 580, 262, 37, -.35, .7, 3), c(1020, 480, 92, 15, -1, .5, 1), c(300, 440, 74, 12, -.2, .2, 2)), j(5), format = "jpeg", quality = 88),
  scene(16, TRUE, L(-.1, .2, 70), list(c(300, 500, 300, 41, .25, -1.1, 2), c(980, 400, 136, 21, .2, .8, 3)), j(6), format = "jpeg", quality = 88))
write.csv(B, "tests/testthat/synthetic/batch/truth.csv", row.names = FALSE)
