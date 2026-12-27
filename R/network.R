# Convolutional network evaluated in base R ---------------------------------
# A tensor is a matrix with one column per pixel (x fastest) and one row per channel, plus its width and height.
# With channels in rows, weights and biases of each channel recycle down the columns and no copies are needed.

lv_relu6 <- function(x) (abs(x) - abs(x - 6)) * 0.5 + 3

#' Pointwise convolution: one matrix product
#' @noRd
lv_pw <- function(t, o) { t$x <- o$w %*% t$x + o$b; t }

#' Columns holding the neighbour (i, j) of every output pixel; pixels outside the image point to an extra column of zeros
#' @noRd
lv_near <- function(w, h, stride) {
  ix <- seq(1L, w, stride); iy <- seq(1L, h, stride); n <- w * h
  lapply(0:8, function(k) { x <- ix + k %% 3L - 1L; y <- iy + k %/% 3L - 1L; x[x < 1L | x > w] <- NA; y[y < 1L | y > h] <- NA
    z <- as.vector(outer(x, (y - 1L) * w, "+")); z[is.na(z)] <- n + 1L; as.integer(z) })
}

#' 3 x 3 depthwise convolution, zero padding 1
#' @noRd
lv_dw <- function(t, o) {
  id <- lv_near(t$w, t$h, o$stride); p <- cbind(t$x, 0); y <- p[, id[[1]], drop = FALSE] * o$w[, 1] + o$b
  for (k in 2:9) y <- y + p[, id[[k]], drop = FALSE] * o$w[, k]
  list(x = y, w = as.integer(ceiling(t$w / o$stride)), h = as.integer(ceiling(t$h / o$stride)))
}

#' First layer: 3 x 3 convolution over the three colours, stride 2
#' @noRd
lv_stem <- function(t, o) {
  id <- lv_near(t$w, t$h, 2L); p <- cbind(t$x, 0); c0 <- nrow(t$x); y <- 0
  for (k in 1:9) y <- y + o$w[, (seq_len(c0) - 1L) * 9L + k, drop = FALSE] %*% p[, id[[k]], drop = FALSE]
  list(x = y + o$b, w = t$w %/% 2L, h = t$h %/% 2L)
}
lv_up <- function(t) list(x = t$x[, as.vector(outer(rep(seq_len(t$w), each = 2L), (rep(seq_len(t$h), each = 2L) - 1L) * t$w, "+")), drop = FALSE], w = 2L * t$w, h = 2L * t$h)

#' Probability map (half resolution) of one tile whose sides are multiples of 32
#' @noRd
lv_forward <- function(net, x) {
  act <- function(t) { t$x <- lv_relu6(t$x); t }
  t <- list(x = (t(matrix(x, ncol = 3L)) / 255 - c(0.485, 0.456, 0.406)) / c(0.229, 0.224, 0.225), w = dim(x)[1], h = dim(x)[2])
  t <- act(lv_stem(t, net$stem)); f <- list()
  for (b in net$blocks) {
    r <- t$x; if (!is.null(b$expand)) t <- act(lv_pw(t, b$expand))
    t <- lv_pw(act(lv_dw(t, b$dw)), b$project); if (b$skip) t$x <- t$x + r
    if (b$out) f[[length(f) + 1L]] <- t
  }
  y <- NULL
  for (i in 5:1) {
    l <- lv_pw(f[[i]], net$lateral[[i]]); if (!is.null(y)) l$x <- l$x + lv_up(y)$x
    d <- net$decode[[i]]; y <- act(lv_pw(act(lv_dw(l, d$dw)), d$project))
  }
  y <- lv_pw(y, net$head); matrix(1 / (1 + exp(-y$x)), y$w, y$h)
}

#' Probability map of a whole photograph, tile by tile, with overlapping borders blended
#' @noRd
lv_probability <- function(net, x, tile = 640L, overlap = 64L, cores = 1L) {
  W <- dim(x)[1]; H <- dim(x)[2]; w <- 32L * ceiling(W / 32); h <- 32L * ceiling(H / 32)
  x <- x[pmin(seq_len(w), W), pmin(seq_len(h), H), , drop = FALSE]
  start <- function(n) if (n <= tile) 1L else { k <- ceiling((n - overlap) / (tile - overlap)); as.integer(round(seq(0, n - tile, length.out = k) / 32) * 32 + 1) }
  at <- expand.grid(i = start(w), j = start(h)); P <- S <- matrix(0, w / 2, h / 2)
  ramp <- function(a, n, last) { v <- rep(1, n / 2); k <- overlap / 2; r <- (seq_len(k) - .5) / k; if (a > 1) v[1:k] <- r; if (!last) v[(n / 2 - k + 1):(n / 2)] <- rev(r); v }
  one <- function(q) lv_forward(net, x[at$i[q]:min(w, at$i[q] + tile - 1L), at$j[q]:min(h, at$j[q] + tile - 1L), , drop = FALSE])
  Q <- if (cores > 1 && .Platform$OS.type == "unix" && nrow(at) > 1) parallel::mclapply(seq_len(nrow(at)), one, mc.cores = cores) else lapply(seq_len(nrow(at)), one)
  for (q in seq_len(nrow(at))) {
    p <- Q[[q]]; if (!is.matrix(p)) p <- one(q)
    i <- at$i[q]; j <- at$j[q]; a <- (i - 1L) / 2 + seq_len(nrow(p)); b <- (j - 1L) / 2 + seq_len(ncol(p))
    g <- outer(ramp(i, 2 * nrow(p), max(a) >= w / 2), ramp(j, 2 * ncol(p), max(b) >= h / 2)); P[a, b] <- P[a, b] + p * g; S[a, b] <- S[a, b] + g
  }
  (P / S)[seq_len(ceiling(W / 2)), seq_len(ceiling(H / 2)), drop = FALSE]
}

# Detection and outline with the network -------------------------------------

lv_bilinear2 <- function(p) {
  up <- function(m) { n <- nrow(m); k <- (seq_len(2 * n) + .5) / 2; i <- pmin(pmax(floor(k), 1), n); j <- pmin(i + 1, n); f <- pmin(pmax(k - i, 0), 1); m[i, , drop = FALSE] * (1 - f) + m[j, , drop = FALSE] * f }
  t(up(t(up(p))))
}

#' Regions with probability above `level`, scored by their mean probability; coordinates in pixels of the photograph
#' @noRd
lv_regions <- function(p, scale, level = 0.2, min_px = 14) {
  l <- lv_label(p > level); k <- max(l); if (!k) return(NULL)
  w <- which(l > 0); g <- l[w]; n <- tabulate(g, k); x <- (w - 1L) %% nrow(p); y <- (w - 1L) %/% nrow(p); f <- function(v, h) as.vector(tapply(v, g, h))
  d <- data.frame(x0 = f(x, min), y0 = f(y, min), x1 = f(x, max) + 1, y1 = f(y, max) + 1, score = f(p[w], mean))[n >= min_px, , drop = FALSE]
  d[, 1:4] <- d[, 1:4] / scale; if (nrow(d)) d else NULL
}

#' Two looks: the whole photograph at a few sizes, then each region enlarged. The score is the geometric mean of both.
#' @noRd
lv_detect_net <- function(x, model, threshold, cores = 1L) {
  n <- max(dim(x)[1:2]); d <- NULL
  for (s in unique(pmin(model$sides, 2.5 * n))) { z <- lv_resize(x, s / n); r <- dim(z)[1] / dim(x)[1]; d <- rbind(d, lv_regions(lv_probability(model$net, z, cores = cores), r / 2, model$level)) }
  e <- list(box = data.frame(x0 = numeric(), y0 = numeric(), x1 = numeric(), y1 = numeric(), score = numeric()), look = list())
  if (is.null(d)) return(e)
  d <- d[lv_nms(as.matrix(d[, 1:4]), d$score), , drop = FALSE]; d <- d[d$score > max(model$first, threshold^2), , drop = FALSE]; if (!nrow(d)) return(e)
  look <- vector("list", nrow(d)); ord <- order(-d$score)
  for (i in ord) {
    b <- as.numeric(d[i, 1:4]); L <- lv_look(x, b, model); q <- lv_regions(L$p, L$scale / 2, model$level, 20)
    if (!is.null(q)) { q[, c(1, 3)] <- q[, c(1, 3)] + L$origin[1] - 1; q[, c(2, 4)] <- q[, c(2, 4)] + L$origin[2] - 1; q <- q[lv_iou(b, as.matrix(q[, 1:4]))[, 1] > 0.25, , drop = FALSE] }
    p2 <- if (is.null(q) || !nrow(q)) 0 else { k <- which.max(q$score); d[i, 1:4] <- q[k, 1:4]; q$score[k] }
    d$score[i] <- sqrt(d$score[i] * p2); if (p2 > 0) look[[i]] <- L
  }
  k <- which(d$score >= threshold); if (!length(k)) return(e); k <- k[lv_nms(as.matrix(d[k, 1:4, drop = FALSE]), d$score[k])]
  box <- d[k, , drop = FALSE]; rownames(box) <- NULL; list(box = box, look = look[k])
}

#' Enlarged view of one region, 320 x 320 pixels, and its probability map
#' @noRd
lv_look <- function(x, box, model, mirror = FALSE) {
  half <- max(box[3] - box[1], box[4] - box[2]) * model$zoom / 2; cx <- (box[1] + box[3]) / 2; cy <- (box[2] + box[4]) / 2; X <- round(cx - half):round(cx + half); Y <- round(cy - half):round(cy + half)
  # beyond the photograph the border pixel is repeated
  cr <- x[pmin(pmax(X, 1), dim(x)[1]), pmin(pmax(Y, 1), dim(x)[2]), , drop = FALSE]; z <- 320 / dim(cr)[1]
  cr <- lv_resize(cr, z); cr <- cr[pmin(1:320, dim(cr)[1]), pmin(1:320, dim(cr)[2]), , drop = FALSE]; if (mirror) cr <- cr[320:1, , , drop = FALSE]
  p <- lv_forward(model$net, cr); if (mirror) p <- p[160:1, , drop = FALSE]
  list(p = p, scale = z, origin = c(X[1], Y[1]))
}

#' Outline of one body from the enlarged view and its mirror image
#' @noRd
lv_segment_net <- function(x, box, model, look = NULL) {
  if (is.null(look)) look <- lv_look(x, box, model)
  at <- function(o, z) c((box[1] + box[3]) / 2 - o[1] + 1, (box[2] + box[4]) / 2 - o[2] + 1) * z # box centre in the view
  # the mirrored view must cover exactly the same pixels as the first one
  n <- round(320 / look$scale); same <- c(look$origin, look$origin + n - 1); m2 <- lv_look(x, same, replace(model, "zoom", 1), TRUE)
  p <- if (all(m2$origin == look$origin)) (look$p + m2$p) / 2 else look$p
  z <- look$scale; p <- lv_bilinear2(p); m <- p > 0.5; if (!any(m)) return(NULL)
  l <- lv_label(m); g <- which(l > 0); xx <- (g - 1) %% 320 + .5; yy <- (g - 1) %/% 320 + .5; ce <- at(look$origin, z)
  inside <- abs(xx - ce[1]) < (box[3] - box[1] + 1) * z / 2 + 3 & abs(yy - ce[2]) < (box[4] - box[2] + 1) * z / 2 + 3
  n <- tabulate(l[g][inside], max(l)); if (!any(n)) return(NULL)
  m <- lv_fill(l == which.max(n)); off <- look$origin; e <- which(m, arr.ind = TRUE); ex <- range(e[, 1]) / z + off[1] - 1; ey <- range(e[, 2]) / z + off[2] - 1
  list(mask = m, scale = z, origin = off, touches = any(m[1, ], m[320, ], m[, 1], m[, 320]), cut = ex[1] <= 2 || ey[1] <= 2 || ex[2] >= dim(x)[1] - 1 || ey[2] >= dim(x)[2] - 1)
}

#' Final outline: the network says where the body is, colour draws the finer edge when both agree
#' @noRd
lv_outline <- function(x, box, model, look = NULL, agree = 0.75) {
  n <- lv_segment_net(x, box, model, look); o <- lv_segment(x, box); if (is.null(n)) return(o); if (is.null(o) || o$touches) return(n)
  e <- which(o$mask, arr.ind = TRUE); at <- function(k) pmin(pmax(round(((e[, k] - .5) / o$scale + o$origin[k] - n$origin[k]) * n$scale + .5), 1), nrow(n$mask))
  inside <- mean(n$mask[cbind(at(1), at(2))]); r <- (sum(o$mask) / o$scale^2) / (sum(n$mask) / n$scale^2)
  if (inside * r / (1 + r - inside * r) > agree) { o$cut <- n$cut; o } else n
}
