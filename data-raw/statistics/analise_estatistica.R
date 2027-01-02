# Statistical analysis of the lepiVisionR article. Base R and MASS only.
# usage: Rscript analise_estatistica.R <folder with the csv files>
D <- commandArgs(TRUE)[1]; if (is.na(D)) D <- "."
rd <- function(f) utils::read.csv(file.path(D, f)); B <- 5000; set.seed(2027); O <- list()
ci <- function(v) unname(stats::quantile(v, c(.025, .975), na.rm = TRUE)); pc <- function(v) round(100 * v, 1)
M <- rd("marcacoes.csv"); N <- rd("referencia.csv")

# 1. proportion found, correct marks, F1 and average precision, with cluster bootstrap
ap <- function(s, h, w, n) { o <- order(-s); tp <- cumsum(w[o] * h[o]); al <- cumsum(w[o]); p <- rev(cummax(rev(tp / pmax(al, 1)))); sum(diff(c(0, tp / n)) * p) }
res <- list(); boot <- list()
for (s in c("own", "web", "ufgd")) { ref <- N[N$conjunto == s, ]; g <- sort(unique(ref$grupo)); G <- length(g); n <- tapply(ref$lagartas, factor(ref$grupo, g), sum); W <- t(stats::rmultinom(B, G, rep(1, G)))
  for (m in c("rf", "cnn", "st", "v3", "final")) { d <- M[M$conjunto == s & M$metodo == m, ]; if (!nrow(d)) next
    for (rule in c("acerto", "acerto_regra2")) { if (rule != "acerto" && s != "ufgd") next
      a <- d[d$escore >= d$limiar, ]; f <- factor(a$grupo, g); tp <- tapply(a[[rule]], f, sum); fp <- tapply(1 - a[[rule]], f, sum); tp[is.na(tp)] <- 0; fp[is.na(fp)] <- 0
      TP <- W %*% tp; FP <- W %*% fp; NN <- W %*% n; b <- list(R = TP / NN, P = TP / pmax(TP + FP, 1), F1 = 2 * TP / (TP + FP + NN)); k <- paste(s, m, if (rule == "acerto") "iou" else "final", sep = "_"); boot[[k]] <- b
      A <- if (rule == "acerto") vapply(1:2000, function(i) ap(d$escore, d$acerto, W[i, match(d$grupo, g)], NN[i]), 0) else NA
      res[[k]] <- data.frame(chave = k, n = sum(n), TP = sum(tp), FP = sum(fp), R = sum(tp) / sum(n), Ri = ci(b$R)[1], Rs = ci(b$R)[2], P = sum(tp) / (sum(tp) + sum(fp)), Pi = ci(b$P)[1], Ps = ci(b$P)[2], F1 = 2 * sum(tp) / (sum(tp) + sum(fp) + sum(n)), Fi = ci(b$F1)[1], Fs = ci(b$F1)[2],
        AP = if (rule == "acerto") ap(d$escore, d$acerto, rep(1, nrow(d)), sum(n)) else NA, Ai = ci(A)[1], As = ci(A)[2]) } } }
# varied environments: clusters are the photographers
E <- rd("ambientes.csv"); pos <- E[E$n > 0, ]; neg <- E[E$n == 0, ]; g <- sort(unique(pos$autor)); W <- t(stats::rmultinom(B, length(g), rep(1, length(g)))); S <- function(v) W %*% tapply(v, factor(pos$autor, g), sum); NN <- S(pos$n)
for (m in c("anterior", "final")) { tp <- pos[[paste0("tp_", m)]]; fp <- pos[[paste0("fp_", m)]]; TP <- S(tp); FP <- S(fp); b <- list(R = TP / NN, P = TP / (TP + FP), F1 = 2 * TP / (TP + FP + NN)); k <- paste0("inat_", m); boot[[k]] <- b
  res[[k]] <- data.frame(chave = k, n = sum(pos$n), TP = sum(tp), FP = sum(fp), R = sum(tp) / sum(pos$n), Ri = ci(b$R)[1], Rs = ci(b$R)[2], P = sum(tp) / sum(tp + fp), Pi = ci(b$P)[1], Ps = ci(b$P)[2], F1 = 2 * sum(tp) / (sum(tp + fp) + sum(pos$n)), Fi = ci(b$F1)[1], Fs = ci(b$F1)[2], AP = NA, Ai = NA, As = NA) }
res <- do.call(rbind, res); utils::write.csv(res, file.path(D, "r_desempenho.csv"), row.names = FALSE); print(format(res, digits = 3), row.names = FALSE)
df <- function(a, b, k = "F1") { d <- boot[[a]][[k]] - boot[[b]][[k]]; cat(sprintf("dif %s %s - %s: %.3f (%.3f a %.3f)\n", k, a, b, res$F1[res$chave == a] * (k == "F1") + res$R[res$chave == a] * (k == "R") - res$F1[res$chave == b] * (k == "F1") - res$R[res$chave == b] * (k == "R"), ci(d)[1], ci(d)[2])) }
for (s in c("own", "web", "ufgd")) { df(paste0(s, "_final_iou"), paste0(s, "_rf_iou")); df(paste0(s, "_final_iou"), paste0(s, "_v3_iou")); df(paste0(s, "_v3_iou"), paste0(s, "_rf_iou")) }; df("inat_final", "inat_anterior", "R"); df("inat_final", "inat_anterior")
cat("sem lagarta com marca:", sum(neg$fp_anterior > 0), sum(neg$fp_final > 0), nrow(neg), "\n")
e <- stats::aggregate(cbind(n, tp_anterior, tp_final) ~ fundo, pos, sum); w <- t(vapply(seq_len(nrow(e)), function(i) stats::binom.test(e$tp_final[i], e$n[i])$conf.int[1:2], c(0, 0))); e$li <- w[, 1]; e$ls <- w[, 2]; utils::write.csv(e, file.path(D, "r_ambientes.csv"), row.names = FALSE); print(e)

# 2. exact McNemar test on the same caterpillars
L <- rd("lagartas_vaso.csv"); mc <- function(a, b) { x <- sum(a & !b); y <- sum(!a & b); cat(sprintf(" %d x %d, P = %.2g\n", x, y, stats::binom.test(x, x + y)$p.value)) }
cat("McNemar vaso final x floresta:"); mc(L$final == 1, L$rf == 1); cat("McNemar vaso ajustada x floresta:"); mc(L$v3 == 1, L$rf == 1); cat("McNemar ambientes final x anterior:"); mc(pos$tp_final > 0, pos$tp_anterior > 0)
for (m in c("rf", "v3", "final")) { cat(m, "por tamanho:"); print(tapply(L[[m]], cut(L$len, c(0, 100, 200, 2000)), function(v) paste(sum(v), length(v)))); cat(m, "por cor:"); print(tapply(L[[m]], L$a < -6, function(v) paste(sum(v), length(v)))) }

# 3. hierarchical probit model (Albert and Chib): found ~ method * (size + contrast + green body), with series and caterpillar as random effects
gibbs <- function(y1, y2, it = 22000, burn = 2000) { n <- nrow(L); z <- function(v) (v - mean(v)) / stats::sd(v); S <- z(log2(L$len)); K <- z(L$dE); Gr <- (L$a < -6) - .5
  des <- function(m, S. = S, K. = K, G. = Gr) cbind(1, m, S., K., G., m * S., m * K., m * G.); X <- rbind(des(-.5), des(.5)); y <- c(y1, y2); lar <- rep(1:n, 2); ser <- rep(as.integer(factor(L$series)), 2); q <- max(ser); P0 <- diag(c(1 / 2.5^2, rep(1 / 1.5^2, 7))); V <- solve(crossprod(X) + P0); Lc <- t(chol(V)); XV <- V %*% t(X)
  one <- function(seed) { set.seed(seed); b <- rep(0, 8); u <- rep(0, q); v <- rep(0, n); su <- sv <- .5; out <- matrix(NA, (it - burn) / 10, 7); lp <- function(a, x) -length(x) * log(a) - sum(x^2) / (2 * a^2) - a^2 / 2 + log(a)
    for (i in 1:it) { m <- drop(X %*% b) + u[ser] + v[lar]; p <- stats::pnorm(-m); r <- stats::runif(2 * n); t. <- m + stats::qnorm(pmin(pmax(ifelse(y == 1, p + r * (1 - p), r * p), 1e-12), 1 - 1e-12))
      b <- drop(XV %*% (t. - u[ser] - v[lar]) + Lc %*% stats::rnorm(8)); e <- t. - drop(X %*% b); a <- 1 / (tabulate(ser, q) + 1 / su^2); u <- a * drop(rowsum(e - v[lar], ser)) + sqrt(a) * stats::rnorm(q); a <- 1 / (2 + 1 / sv^2); v <- a * drop(rowsum(e - u[ser], lar)) + sqrt(a) * stats::rnorm(n)
      k <- su * exp(stats::rnorm(1, 0, .5)); if (log(stats::runif(1)) < lp(k, u) - lp(su, u)) su <- k; k <- sv * exp(stats::rnorm(1, 0, .5)); if (log(stats::runif(1)) < lp(k, v) - lp(sv, v)) sv <- k
      if (i > burn && i %% 10 == 0) { h <- sqrt(1 + su^2 + sv^2); f <- function(A) mean(stats::pnorm(drop(A %*% b) / h)); out[(i - burn) / 10, ] <- c(f(des(.5)) - f(des(-.5)), unlist(lapply(c(-.5, .5), function(m) c(f(des(m, S. = S + .5)) - f(des(m, S. = S - .5)), f(des(m, K. = K + .5)) - f(des(m, K. = K - .5)), f(des(m, G. = .5)) - f(des(m, G. = -.5)))))) } }; out }
  C <- lapply(1:4, one); Z <- do.call(rbind, C); w <- rowMeans(vapply(C, function(x) apply(x, 2, stats::var), rep(0, 7))); bb <- apply(vapply(C, colMeans, rep(0, 7)), 1, stats::var); r <- sqrt((w * (1 - 1 / nrow(C[[1]])) + bb) / w)
  data.frame(efeito = c("metodo", "tam_1", "contr_1", "verde_1", "tam_2", "contr_2", "verde_2"), media = pc(colMeans(Z)), li = pc(apply(Z, 2, stats::quantile, .025)), ls = pc(apply(Z, 2, stats::quantile, .975)), rhat = round(r, 3)) }
h <- gibbs(L$rf, L$final); cat("Modelo hierarquico, floresta (1) x rede final (2), pontos percentuais\n"); print(h)
cat("1 dp de log2 comprimento = fator", 2^stats::sd(log2(L$len)), "\n")

# 4. calibration of the probability
d <- M[M$metodo == "final" & M$escore > .3, ]; a <- d[d$conjunto == "ufgd", ]; p <- stats::plogis(-16.3395 + 23.1124 * a$escore); cat(sprintf("calibracao na lavoura: n %d, previsto %.3f, observado %.3f, Brier %.3f\n", nrow(a), mean(p), mean(a$acerto), mean((p - a$acerto)^2)))

# 5. length: bias and limits of agreement on the log scale, Deming regression
C <- rd("comprimentos.csv"); dem <- function(a, b) { sx <- stats::var(a); sy <- stats::var(b); k <- stats::cov(a, b); s <- (sy - sx + sqrt((sy - sx)^2 + 4 * k^2)) / (2 * k); c(mean(b) - s * mean(a), s) }
for (m in c("final", "hyb", "otsu", "net")) { q <- C[[c(final = "q_final", hyb = "qh", otsu = "qo", net = "qn")[m]]]; ok <- q == "ok" & !is.na(C[[m]]); x <- C$length_px[ok]; v <- C[[m]][ok]; e <- log(v / x); bm <- replicate(B, mean(sample(e, replace = TRUE))); bd <- replicate(B, { i <- sample(length(x), replace = TRUE); dem(x[i], v[i])[2] }); all <- abs(C[[m]] / C$length_px - 1); all[is.na(all)] <- 9
  cat(sprintf("%s: n %d, vies %.2f%% (%.2f a %.2f), limites %.1f a %.1f%%, EAM %.2f%%, max %.1f%%, >10%%: %d de %d, Deming %.4f (%.3f a %.3f), intercepto %.3f, CCC %.4f\n", m, sum(ok), 100 * expm1(mean(e)), 100 * expm1(ci(bm)[1]), 100 * expm1(ci(bm)[2]), 100 * expm1(mean(e) - 1.96 * stats::sd(e)), 100 * expm1(mean(e) + 1.96 * stats::sd(e)), 100 * mean(abs(expm1(e))), 100 * max(abs(expm1(e))), sum(all > .1), length(all), dem(x, v)[2], ci(bd)[1], ci(bd)[2], dem(x, v)[1], 2 * stats::cov(x, v) / (stats::var(x) + stats::var(v) + (mean(x) - mean(v))^2))) }

# 6. scale from the focus position: robust line (Huber) and agreement in millimetres
F <- rd("escala_pelo_foco.csv"); F <- F[!is.na(F$px_mm_vaso) & !is.na(F$posicao_foco), ]; cat("Spearman", stats::cor(F$posicao_foco, F$px_mm_vaso, method = "spearman"), "n", nrow(F), "\n"); u <- F[F$posicao_foco >= 50 & F$posicao_foco <= 115, ]; r <- MASS::rlm(px_mm_vaso ~ posicao_foco, u, psi = MASS::psi.huber, maxit = 100); print(stats::coef(r)); cat("dif media da escala", 100 * mean(abs(stats::fitted(r) / u$px_mm_vaso - 1)), "% n", nrow(u), "\n")
Z <- rd("milimetros_sem_vaso.csv"); Z <- Z[!is.na(Z$mm_vaso) & !is.na(Z$mm_foco), ]; e <- log(Z$mm_foco / Z$mm_vaso); b <- replicate(B, mean(abs(expm1(sample(e, replace = TRUE))))); cat(sprintf("mm sem vaso: n %d, vies %.1f%%, EAM %.1f%% (%.1f a %.1f), max %.0f%%, classe igual %d\n", nrow(Z), 100 * expm1(mean(e)), 100 * mean(abs(expm1(e))), 100 * ci(b)[1], 100 * ci(b)[2], 100 * max(abs(expm1(e))), sum((Z$mm_foco >= 15) == (Z$mm_vaso >= 15))))
cat(R.version.string, "MASS", as.character(utils::packageVersion("MASS")), "\n")
