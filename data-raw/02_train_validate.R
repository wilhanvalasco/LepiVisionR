# Nested, series-grouped validation of the detector, then the final model.
# Outer folds: one whole photographic series held out. Threshold: chosen only inside the training series.
suppressWarnings(library(nnet))
a <- commandArgs(TRUE); if (length(a)) { P <- a[1]; C <- a[2] }
for (f in list.files(file.path(P, "R"), full.names = TRUE)) source(f)
CAND <- do.call(c, lapply(1:2, function(i) readRDS(sprintf("%s/cand_%d.rds", C, i)))); names(CAND) <- vapply(CAND, function(z) as.character(z$k), ""); CAND <- CAND[order(as.integer(names(CAND)))]
TR <- read.csv(file.path(C, "truth.csv")); ser <- LETTERS[(match(names(CAND), names(CAND)) - 1) %/% 10 + 1]; names(ser) <- names(CAND)
lab <- lapply(CAND, function(z) { b <- as.matrix(TR[TR$k == z$k, c("x0", "y0", "x1", "y1")]) * z$s; m <- rep(0, nrow(z$box))
  for (i in seq_len(nrow(b))) m <- pmax(m, lv_iou(b[i, ], z$box)[, 1]); m })
X <- do.call(rbind, lapply(CAND, `[[`, "f")); G <- rep(names(CAND), vapply(CAND, function(z) nrow(z$box), 0L)); I <- unlist(lab, use.names = FALSE)
use <- I >= .4 | I < .1; y <- as.integer(I >= .4)
cat("candidates", nrow(X), "positive", sum(y), "ceiling recall IoU>=.3:", mean(unlist(lapply(CAND, function(z) { b <- as.matrix(TR[TR$k == z$k, c("x0", "y0", "x1", "y1")]) * z$s
  if (nrow(b)) apply(b, 1, function(q) max(lv_iou(q, z$box)[, 1])) >= .3 }))), "\n")
train <- function(tr, type, seed = 1) { i <- G %in% tr & use; ce <- colMeans(X[i, ]); sc <- apply(X[i, ], 2, sd); sc[sc < 1e-6] <- 1
  Z <- sweep(sweep(X[i, ], 2, ce), 2, sc, "/"); Z <- pmin(pmax(Z, -5), 5); t <- y[i]; w <- ifelse(t == 1, sum(t == 0) / sum(t) / 4, 1)
  if (type == "rule") return(list(rule = TRUE))
  nets <- lapply(if (type == "mlp") 1:7 else 1, function(r) { set.seed(seed * 100 + r)
    if (type == "mlp") { k <- nnet(Z, t, weights = w, size = 6, decay = .5, maxit = 400, entropy = TRUE, trace = FALSE); q <- matrix(k$wts[1:(6 * 13)], 13)
      list(b1 = q[1, ], W1 = q[-1, ], b2 = k$wts[79], W2 = matrix(k$wts[80:85])) }
    else { k <- nnet(Z, t, weights = w, size = 0, skip = TRUE, decay = .5, maxit = 400, entropy = TRUE, trace = FALSE); list(lin = k$wts) } })
  list(center = ce, scale = sc, nets = nets, type = type) }
score <- function(m, F) { if (!is.null(m$rule)) { colnames(F) <- lv_feature_names # contrast and shape rule, no learning
    return(plogis((F[, "da"] + F[, "abs_dL"] / 2 - 18) / 6 + pmin(F[, "elongation"], 6) - 3 + 4 * (F[, "ring_leaf"] - .9) + 6 * (F[, "solidity"] - .8))) }
  if (m$type == "logistic") { Z <- pmin(pmax(sweep(sweep(F, 2, m$center), 2, m$scale, "/"), -5), 5); return(plogis(m$nets[[1]]$lin[1] + as.numeric(Z %*% m$nets[[1]]$lin[-1]))) }
  lv_predict(m, F) }
detect <- function(m, k) { z <- CAND[[k]]; p <- score(m, z$f); i <- which(p > .02); if (!length(i)) return(NULL); i <- i[lv_nms(z$box[i, , drop = FALSE], p[i])]
  data.frame(k = as.integer(k), z$box[i, , drop = FALSE] / z$s, p = p[i]) }
match_ <- function(D, ks, iou = .3) { D <- D[order(-D$p), ]; T <- TR[TR$k %in% as.integer(ks), ]; hit <- rep(NA_integer_, nrow(D)); io <- rep(0, nrow(D)); used <- logical(nrow(T))
  for (i in seq_len(nrow(D))) { j <- which(T$k == D$k[i] & !used); if (!length(j)) next; v <- lv_iou(unlist(D[i, c("x0", "y0", "x1", "y1")]), as.matrix(T[j, c("x0", "y0", "x1", "y1")]))[, 1]
    if (max(v) >= iou) { hit[i] <- j[which.max(v)]; used[hit[i]] <- TRUE; io[i] <- max(v) } }
  D$truth <- ifelse(is.na(hit), NA, T$annotation_id[hit]); D$iou <- io; D }
curve <- function(D, n) { D <- D[order(-D$p), ]; tp <- cumsum(!is.na(D$truth)); data.frame(p = D$p, precision = tp / seq_along(tp), recall = tp / n, f1 = 2 * tp / (seq_along(tp) + n)) }
ap <- function(q) { pr <- rev(cummax(rev(q$precision))); sum(diff(c(0, q$recall)) * pr) }
out <- list(); thr <- list()
for (type in c("rule", "logistic", "mlp")) for (s in unique(ser)) {
  tr <- names(ser)[ser != s]; te <- names(ser)[ser == s]
  inner <- do.call(rbind, lapply(setdiff(unique(ser), s), function(v) { m <- train(names(ser)[!ser %in% c(s, v)], type); match_(do.call(rbind, lapply(names(ser)[ser == v], detect, m = m)), names(ser)[ser == v]) }))
  q <- curve(inner, sum(TR$k %in% as.integer(tr))); th <- q$p[which.max(q$f1)]; m <- train(tr, type)
  D <- match_(do.call(rbind, lapply(te, detect, m = m)), te); D$model <- type; D$series <- s; D$threshold <- th; out[[length(out) + 1]] <- D }
DET <- do.call(rbind, out); write.csv(DET, file.path(C, "detections_cv.csv"), row.names = FALSE)
for (type in unique(DET$model)) { D <- DET[DET$model == type, ]; K <- D[D$p >= D$threshold, ]; tp <- sum(!is.na(K$truth)); q <- curve(D, nrow(TR))
  cat(sprintf("%-9s P %.3f R %.3f F1 %.3f AP %.3f FP %d FN %d IoU mean %.2f  R@IoU.5 %.3f\n", type, tp / nrow(K), tp / nrow(TR), 2 * tp / (nrow(K) + nrow(TR)), ap(q), nrow(K) - tp, nrow(TR) - tp, mean(K$iou[K$iou > 0]), sum(K$iou >= .5) / nrow(TR))) }
