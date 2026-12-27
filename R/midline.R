# Body length along the midline ----------------------------------------------

#' Zhang-Suen thinning, vectorised over a small logical matrix
#' @noRd
lv_thin <- function(m) {
  a <- matrix(0L, nrow(m) + 2, ncol(m) + 2); a[2:(nrow(m) + 1), 2:(ncol(m) + 1)] <- m * 1L
  nr <- nrow(a); nc <- ncol(a)
  sh <- function(a, i, j) { b <- matrix(0L, nr, nc)
    r <- max(1, 1 + i):min(nr, nr + i); k <- max(1, 1 + j):min(nc, nc + j)
    b[r - i, k - j] <- a[r, k]; b }
  repeat {
    ch <- FALSE
    for (s in 1:2) {
      p <- list(sh(a, -1, 0), sh(a, -1, 1), sh(a, 0, 1), sh(a, 1, 1), sh(a, 1, 0), sh(a, 1, -1), sh(a, 0, -1), sh(a, -1, -1))
      B <- Reduce(`+`, p); A <- 0L
      for (q in 1:8) A <- A + (p[[q]] == 0L & p[[q %% 8 + 1]] == 1L)
      c1 <- if (s == 1) p[[1]] * p[[3]] * p[[5]] == 0 & p[[3]] * p[[5]] * p[[7]] == 0
            else p[[1]] * p[[3]] * p[[7]] == 0 & p[[1]] * p[[5]] * p[[7]] == 0
      del <- a == 1L & B >= 2 & B <= 6 & A == 1L & c1
      if (any(del)) { a[del] <- 0L; ch <- TRUE }
    }
    if (!ch) break
  }
  a[2:(nr - 1), 2:(nc - 1)] == 1L
}

#' Geodesic distances over skeleton pixels (Dijkstra on an 8-neighbour graph)
#' @noRd
lv_geo <- function(p, from) {
  n <- nrow(p); key <- paste(p[, 1], p[, 2]); d <- rep(Inf, n); prev <- rep(NA_integer_, n); d[from] <- 0
  done <- logical(n); o <- as.matrix(expand.grid(-1:1, -1:1))[-5, ]; w <- sqrt(rowSums(o^2))
  nb <- vapply(1:8, function(k) match(paste(p[, 1] + o[k, 1], p[, 2] + o[k, 2]), key), integer(n))
  nb <- matrix(nb, n)
  repeat {
    q <- which(!done & is.finite(d)); if (!length(q)) break
    u <- q[which.min(d[q])]; done[u] <- TRUE
    v <- nb[u, ]; ok <- !is.na(v); alt <- d[u] + w[ok]; v <- v[ok]
    better <- alt < d[v]; d[v[better]] <- alt[better]; prev[v[better]] <- u
  }
  list(d = d, prev = prev)
}

#' Measure one body mask. Returns lengths in pixels of the mask.
#' @noRd
lv_midline <- function(m) {
  if (sum(m) < 20) return(NULL)
  pad <- 4L
  z <- matrix(FALSE, nrow(m) + 2 * pad, ncol(m) + 2 * pad); z[pad + seq_len(nrow(m)), pad + seq_len(ncol(m))] <- m
  m <- z; dt <- lv_dist(m)
  sm <- lv_blur(m * 1, max(1, max(dt) / 5)) > 0.5
  if (sum(sm) < 10) sm <- m
  p <- which(lv_thin(sm), arr.ind = TRUE)
  if (nrow(p) < 5) return(NULL)
  far <- function(i) { g <- lv_geo(p, i); g$d[!is.finite(g$d)] <- -1; list(i = which.max(g$d), g = g) }
  a <- far(1L)$i; f <- far(a); i <- f$i; path <- i
  while (!is.na(f$g$prev[i])) { i <- f$g$prev[i]; path <- c(path, i) }
  q <- p[path, , drop = FALSE] + 0
  if (nrow(q) < 5) return(NULL)
  step <- max(3L, nrow(q) %/% 10L); step <- min(step, nrow(q) - 1L)
  ext <- function(e, inn) { d <- e - inn; d <- d / sqrt(sum(d^2)); out <- NULL; k <- e + d
    while (all(k >= 1) && k[1] <= nrow(m) && k[2] <= ncol(m) && m[round(k[1]), round(k[2])]) { out <- rbind(out, k); k <- k + d }
    out }
  h <- ext(q[1, ], q[1 + step, ]); t <- ext(q[nrow(q), ], q[nrow(q) - step, ])
  q <- rbind(if (!is.null(h)) h[rev(seq_len(nrow(h))), , drop = FALSE], q, t)
  s <- c(0, cumsum(sqrt(rowSums(diff(q)^2)))); df <- min(12, max(4, round(nrow(q) / 12)))
  g <- seq(0, max(s), length.out = 200)
  fit <- function(v) if (length(unique(s)) > 6)
    stats::predict(stats::smooth.spline(s, v, df = df), g)$y else stats::approx(s, v, g)$y
  cv <- cbind(fit(q[, 1]), fit(q[, 2]))
  len <- sum(sqrt(rowSums(diff(cv)^2)))
  ij <- cbind(pmin(pmax(round(cv[31:170, 1]), 1), nrow(m)), pmin(pmax(round(cv[31:170, 2]), 1), ncol(m)))
  wd <- 2 * dt[ij] - 1
  list(length = len, width = stats::median(wd), width_max = max(wd),
       chord = sqrt(sum((cv[1, ] - cv[200, ])^2)), line = cv - pad)
}
