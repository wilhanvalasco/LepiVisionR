# Escala sem vaso nem régua: ajuste e validação com cada série deixada de fora
# uso: Rscript escala_pelo_foco.R [pasta das fotografias próprias, opcional]
# Rode a partir de 05_Analysis/Scripts/v0.4.0. Refaz 04_Tables/S7_escala_pelo_foco.csv
set.seed(2026)
E <- "../../../02_Data/Extracted_Data/v0.4.0/"; d <- read.csv(paste0(E, "escala_pelo_foco.csv")); z <- read.csv(paste0(E, "milimetros_sem_vaso.csv"))

# regressão robusta de Huber (k = 1,345; escala pelo desvio absoluto mediano)
huber <- function(x, y, k = 1.345) { A <- cbind(1, x); b <- qr.solve(A, y); for (i in 1:500) { r <- y - A %*% b; u <- abs(r) / (median(abs(r - median(r))) / 0.6745); w <- as.numeric(ifelse(u <= k, 1, k / u)); b <- solve(t(A * w) %*% A, t(A * w) %*% y) }; as.numeric(b) }

v <- d[!is.na(d$px_mm_vaso) & !is.na(d$posicao_foco), ]; u <- v[v$posicao_foco >= 50 & v$posicao_foco <= 115, ]
b <- huber(u$posicao_foco, u$px_mm_vaso); cat(sprintf("a = %.3f, b = %.4f, n = %d; Spearman nas %d fotos: %.2f\n", b[1], b[2], nrow(u), nrow(v), cor(v$posicao_foco, v$px_mm_vaso, method = "spearman")))
fora <- function(d) { p <- numeric(nrow(d)); for (s in unique(d$serie)) { o <- d$serie != s; q <- huber(d$posicao_foco[o], d$px_mm_vaso[o]); p[!o] <- q[1] + q[2] * d$posicao_foco[!o] }; p }
tipica <- function(d) { p <- numeric(nrow(d)); for (s in unique(d$serie)) p[d$serie == s] <- median(d$px_mm_vaso[d$serie != s]); p }

resumo <- function(nome, est, ref, serie) { ok <- !is.na(est) & !is.na(ref); e <- 100 * (est / ref - 1)[ok]; g <- split(abs(e), serie[ok]); m <- replicate(5000, mean(unlist(g[sample(length(g), replace = TRUE)])))
  data.frame(comparacao = nome, n = length(e), vies_pct = mean(e), dp_pct = sd(e), EAM_pct = mean(abs(e)), EAM_li = quantile(m, .025), EAM_ls = quantile(m, .975), max_pct = max(abs(e)), row.names = NULL) }
S <- rbind(resumo("escala, foco de 50 a 115", fora(u), u$px_mm_vaso, u$serie), resumo("escala, todas as posições de foco", fora(v), v$px_mm_vaso, v$serie),
  resumo("escala, supondo distância típica", tipica(u), u$px_mm_vaso, u$serie), resumo("comprimento em mm, rede e reta sem a série", z$mm_foco, z$mm_vaso, z$serie))
S[-(1:2)] <- round(S[-(1:2)], 1); print(S); write.csv(S, "../../../04_Tables/S7_escala_pelo_foco.csv", row.names = FALSE)
ok <- !is.na(z$mm_foco) & !is.na(z$mm_vaso); cat("mesma classe em 15 mm:", sum((z$mm_vaso >= 15)[ok] == (z$mm_foco >= 15)[ok]), "de", sum(ok), "\n")

# conferência opcional: relê o foco nas fotografias originais com o pacote
a <- commandArgs(TRUE); if (length(a)) { f <- list.files(a[1], "[.]heic$", ignore.case = TRUE, full.names = TRUE); print(LepiVisionR::photo_scale(f)) }
