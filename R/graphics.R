# Visual language shared by plots, report and application -----------------------

lv_pal <- list(ink = "#0B1512", text = "#24302B", muted = "#6B7A73", line = "#E4EAE7", paper = "#FFFFFF", red = "#E11D2E", green = "#0B5D44",
               class = c(small = "#F7B267", medium = "#EF5B4C", large = "#8E1128", undetermined = "#9AA8A1", "not calibrated" = "#9AA8A1", "check outline" = "#C9D2CD"))

lv_words <- list(
  en = c(small = "small", medium = "medium", large = "large", undetermined = "undetermined", "not calibrated" = "no scale", "check outline" = "check outline",
    median = "median", length = "Body length", larvae = "caterpillars", title = "Caterpillar size report", count = "Caterpillars", photos = "Photographs", med = "Median length", range = "Range",
    review = "To review", dist = "Length distribution", comp = "Size classes", byimg = "By photograph", photo = "Photograph", table = "All measurements", id = "ID", mm = "Length", ci = "95% interval", width = "Width", class = "Size", score = "Score",
    quality = "Quality", manual = "manual", method = "How to read this report",
    m1 = "Length follows the curved midline of each body. The interval combines the scale and outline uncertainty. A size close to a class limit is reported as undetermined.",
    m2 = "Areas without a detection are not proof of absence. Size is not an instar estimate, a species identification or a control recommendation.", src = "Class limits", none = "No caterpillars were detected.", nomm = "No scale was set, so lengths are in pixels.", by = "Prepared by", place = "Site", notes = "Notes"),
  pt = c(small = "pequena", medium = "m\u00e9dia", large = "grande", undetermined = "indeterminada", "not calibrated" = "sem escala", "check outline" = "revisar contorno",
    median = "mediana", length = "Comprimento corporal", larvae = "lagartas", title = "Relat\u00f3rio de tamanho de lagartas", count = "Lagartas", photos = "Fotografias", med = "Comprimento mediano", range = "M\u00ednimo e m\u00e1ximo",
    review = "Para revisar", dist = "Distribui\u00e7\u00e3o dos comprimentos", comp = "Classes de tamanho", byimg = "Por fotografia", photo = "Fotografia", table = "Todas as medidas", id = "ID", mm = "Comprimento", ci = "Intervalo de 95%", width = "Largura", class = "Tamanho", score = "Confian\u00e7a",
    quality = "Qualidade", manual = "manual", method = "Como ler este relat\u00f3rio",
    m1 = "O comprimento segue a linha central curva de cada corpo. O intervalo combina a incerteza da escala e do contorno. Um tamanho pr\u00f3ximo do limite entre classes aparece como indeterminado.",
    m2 = "Regi\u00e3o sem detec\u00e7\u00e3o n\u00e3o garante aus\u00eancia de lagarta. Tamanho n\u00e3o \u00e9 estimativa de \u00ednstar, identifica\u00e7\u00e3o de esp\u00e9cie nem recomenda\u00e7\u00e3o de controle.", src = "Limites das classes", none = "Nenhuma lagarta foi detectada.", nomm = "Sem escala definida: comprimentos em pixels.", by = "Elaborado por", place = "Local", notes = "Observa\u00e7\u00f5es"))
lv_quality_pt <- c(ok = "ok", "check: outline reaches the box" = "revisar: contorno toca a caixa", "check: body leaves the photograph" = "revisar: corpo sai da fotografia", "check: body curled on itself or poor outline" = "revisar: corpo enrolado ou contorno ruim",
  "check: irregular outline" = "revisar: contorno irregular", "check: too few pixels" = "revisar: poucos pixels", "not measured" = "n\u00e3o medida")
lv_num <- function(v, lang, d = 1) { s <- formatC(v, format = "f", digits = d); if (lang == "pt") s <- sub(".", ",", s, fixed = TRUE); s }

#' Measured lengths with unit; mm only when every accepted body is calibrated
#' @noRd
lv_lengths <- function(d) {
  d <- d[d$quality == "ok" & !is.na(d$length_px), , drop = FALSE]; mm <- nrow(d) > 0 && !anyNA(d$length_mm)
  list(v = if (mm) d$length_mm else d$length_px, class = d$size_class, image = d$image, id = d$larva_id, unit = if (mm) "mm" else "px", mm = mm)
}

#' Deterministic beeswarm: vertical offsets that avoid overlap
#' @noRd
lv_swarm <- function(x, r) {
  o <- order(x); y <- numeric(length(x)); done <- integer()
  for (i in o) { near <- done[abs(x[done] - x[i]) < 2 * r]; if (length(near)) {
      h <- sqrt(pmax(0, 4 * r^2 - (x[near] - x[i])^2)); k <- c(0, y[near] + h, y[near] - h); ok <- vapply(k, function(q) all(abs(q - y[near]) >= h - 1e-6), TRUE)
      k <- k[ok]; y[i] <- k[which.min(abs(k))] }
    done <- c(done, i) }
  y
}

lv_svg_open <- function(w, h, label) sprintf("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 %g %g' role='img' aria-label='%s' style='width:100%%;height:auto;display:block' font-family='Inter,\"IBM Plex Sans\",system-ui,sans-serif'>", w, h, label)
lv_svg_text <- function(x, y, s, size = 12, fill = lv_pal$muted, anchor = "start", weight = 400) sprintf("<text x='%.1f' y='%.1f' font-size='%g' fill='%s' text-anchor='%s' font-weight='%d'>%s</text>", x, y, size, fill, anchor, weight, lv_esc(s))

#' Ridge, swarm and class scale in one drawing
#' @noRd
lv_svg_sizes <- function(d, scheme, lang = "en") {
  z <- lv_lengths(d); w <- lv_words[[lang]]; if (!length(z$v)) return("")
  W <- 760; L <- 26; R <- 26; hi <- max(z$v, if (z$mm) max(scheme$limits) * 1.25) * 1.06; X <- function(v) L + v / hi * (W - L - R); n <- length(z$v); base <- if (n >= 5) 150 else 74; med <- stats::median(z$v); r <- if (n > 60) 4 else 5.5
  y <- lv_swarm(X(z$v), r + .8); H <- base + 40 + max(18, max(abs(y)) + r) * 2 + 60; mid <- base + 26 + max(18, max(abs(y)) + r); uid <- paste0("g", substr(gsub("[^0-9]", "", format(sum(z$v) * 1e4, scientific = FALSE)), 1, 8))
  s <- lv_svg_open(W, round(H), w[["dist"]]); tk <- pretty(c(0, hi), 6); tk <- tk[tk <= hi]
  if (n >= 5) { q <- stats::density(z$v, from = 0, to = hi, n = 240, bw = max(stats::bw.nrd0(z$v), hi / 40)); py <- base - q$y / max(q$y) * 104
    line <- paste(sprintf("%.1f,%.1f", X(q$x), py), collapse = " ")
    cut <- if (z$mm) c(0, scheme$limits, hi) else c(0, hi); co <- if (z$mm) lv_pal$class[scheme$labels] else lv_pal$red; b <- (hi / 100) * 2.2
    st <- unlist(lapply(seq_along(co), function(i) c(max(0, cut[i] + (i > 1) * b), min(hi, cut[i + 1] - (i < length(co)) * b)))); 
    s <- c(s, sprintf("<defs><linearGradient id='%s' x1='%g' x2='%g' y1='0' y2='0' gradientUnits='userSpaceOnUse'>%s</linearGradient><linearGradient id='%sf' x1='0' x2='0' y1='0' y2='1'><stop offset='0' stop-color='#fff' stop-opacity='.9'/><stop offset='1' stop-color='#fff' stop-opacity='.12'/></linearGradient><mask id='%sm'><rect width='%g' height='%g' fill='url(#%sf)'/></mask></defs>",
      uid, X(0), X(hi), paste0(sprintf("<stop offset='%.3f' stop-color='%s'/>", st / hi, rep(co, each = 2)), collapse = ""), uid, uid, W, base, uid),
      sprintf("<polygon points='%.1f,%g %s %.1f,%g' fill='url(#%s)' mask='url(#%sm)'/>", X(0), base, line, X(hi), base, uid, uid), sprintf("<polyline points='%s' fill='none' stroke='url(#%s)' stroke-width='2' stroke-linejoin='round'/>", line, uid)) }
  s <- c(s, sprintf("<line x1='%g' x2='%g' y1='%g' y2='%g' stroke='%s'/>", X(0), X(hi), base, base, lv_pal$line))
  if (z$mm) { ed <- c(0, scheme$limits, hi); for (i in seq_along(scheme$labels)) s <- c(s, lv_svg_text((X(ed[i]) + X(ed[i + 1])) / 2, 16, w[[scheme$labels[i]]], 12, lv_pal$text, "middle", 500))
    s <- c(s, sprintf("<line x1='%.1f' x2='%.1f' y1='26' y2='%.1f' stroke='#B9C5BF' stroke-dasharray='1 4' stroke-linecap='round'/>", X(scheme$limits), X(scheme$limits), H - 48)) }
  s <- c(s, sprintf("<circle cx='%.1f' cy='%.1f' r='%g' fill='%s' stroke='#fff' stroke-width='1'><title>%s: %s %s</title></circle>", X(z$v), mid + y, r, if (z$mm) lv_pal$class[z$class] else lv_pal$red, lv_esc(z$id), lv_num(z$v, lang), z$unit),
    sprintf("<path d='M%.1f %gl-5 -7h10z' fill='%s'/>", X(med), base - 1, lv_pal$ink), lv_svg_text(X(med), base - 13, paste(w[["median"]], lv_num(med, lang), z$unit), 12, lv_pal$ink, if (X(med) < 90) "start" else if (X(med) > W - 90) "end" else "middle", 600))
  s <- c(s, lv_svg_text(X(tk), H - 32, format(tk, trim = TRUE), 11, lv_pal$muted, "middle"), lv_svg_text(W - R, H - 7, paste0(w[["length"]], " (", z$unit, ")"), 11, lv_pal$muted, "end"), "</svg>")
  paste(s, collapse = "")
}

#' Share of each size class as one continuous ribbon
#' @noRd
lv_html_classes <- function(d, scheme, lang = "en") {
  w <- lv_words[[lang]]; k <- c(scheme$labels, "undetermined", "not calibrated", "check outline"); n <- vapply(k, function(i) sum(d$size_class == i), 0L); k <- k[n > 0]; n <- n[n > 0]; if (!length(n)) return("")
  paste0("<div class='ribbon'>", paste0(sprintf("<i style='flex:%d;background:%s'></i>", n, lv_pal$class[k]), collapse = ""), "</div><div class='keys'>",
    paste0(sprintf("<div><i style='background:%s'></i><b>%d</b><span>%s</span><em>%s%%</em></div>", lv_pal$class[k], n, lv_esc(w[k]), lv_num(100 * n / sum(n), lang, 0)), collapse = ""), "</div>")
}

#' One row per photograph: range, bodies and median on a common scale
#' @noRd
lv_svg_images <- function(x, lang = "en") {
  z <- lv_lengths(x$results); w <- lv_words[[lang]]; f <- x$images$image; if (!length(z$v) || length(f) < 2) return("")
  W <- 760; L <- 190; R <- 66; rh <- 34; hi <- max(z$v) * 1.06; X <- function(v) L + v / hi * (W - L - R); H <- length(f) * rh + 52; tk <- pretty(c(0, hi), 5); tk <- tk[tk <= hi]
  s <- c(lv_svg_open(W, H, w[["byimg"]]), sprintf("<line x1='%.1f' x2='%.1f' y1='8' y2='%g' stroke='%s'/>", X(tk), X(tk), H - 42, lv_pal$line))
  for (i in seq_along(f)) { y <- (i - .5) * rh + 6; v <- z$v[z$image == f[i]]; co <- if (z$mm) lv_pal$class[z$class[z$image == f[i]]] else rep(lv_pal$red, length(v)); nm <- if (nchar(f[i]) > 26) paste0(substr(f[i], 1, 24), "\u2026") else f[i]
    s <- c(s, lv_svg_text(0, y + 4, nm, 12, lv_pal$text), lv_svg_text(W, y + 4, x$images$n_larvae[i], 13, lv_pal$ink, "end", 600))
    if (length(v)) s <- c(s, sprintf("<line x1='%.1f' x2='%.1f' y1='%g' y2='%g' stroke='#C9D4CE' stroke-width='6' stroke-linecap='round'/>", X(min(v)), X(max(v)), y, y), sprintf("<circle cx='%.1f' cy='%g' r='5' fill='%s' stroke='#fff'/>", X(v), y, co), sprintf("<line x1='%.1f' x2='%.1f' y1='%g' y2='%g' stroke='%s' stroke-width='2' stroke-linecap='round'/>", X(stats::median(v)), X(stats::median(v)), y - 11, y + 11, lv_pal$ink)) }
  paste(c(s, lv_svg_text(X(tk), H - 26, format(tk, trim = TRUE), 11, lv_pal$muted, "middle"), lv_svg_text(X(hi), H - 7, paste0(w[["length"]], " (", z$unit, ")"), 11, lv_pal$muted, "end"), "</svg>"), collapse = "")
}

lv_base64 <- function(raw) {
  a <- c(LETTERS, letters, 0:9, "+", "/"); n <- length(raw); if (!n) return(""); p <- (3 - n %% 3) %% 3; b <- matrix(c(as.integer(raw), integer(p)), 3)
  i <- rbind(b[1, ] %/% 4, (b[1, ] %% 4) * 16 + b[2, ] %/% 16, (b[2, ] %% 16) * 4 + b[3, ] %/% 64, b[3, ] %% 64); s <- a[i + 1]; if (p) s[length(s) - seq_len(p) + 1] <- "="
  paste(s, collapse = "")
}
#' Annotated photograph as a JPEG data address
#' @noRd
lv_thumb <- function(x, i, side = 900) {
  f <- tempfile(fileext = ".jpg"); on.exit(unlink(f)); s <- side / max(x$images$width[i], x$images$height[i]); w <- round(x$images$width[i] * s); h <- round(x$images$height[i] * s)
  grDevices::jpeg(f, w, h, quality = 84, res = 110); tryCatch(lv_draw(x, i, labels = FALSE), finally = grDevices::dev.off())
  paste0("data:image/jpeg;base64,", lv_base64(readBin(f, "raw", file.size(f))))
}

#' Plot an analysis
#'
#' `type = "image"` draws outlines and midlines over the photograph. `type = "sizes"` shows the distribution of
#' body lengths against the size classes.
#'
#' @param x A `larva_analysis` object.
#' @param type `"image"` or `"sizes"`.
#' @param image Image name or index.
#' @param zoom `NULL` for the whole image or a `larva_id` to zoom on.
#' @param labels Write the measurements beside each caterpillar.
#' @param lang `"en"` or `"pt"`, language of the text in `type = "sizes"`.
#' @param ... Not used.
#' @return `x`, invisibly.
#' @examples
#' f <- system.file("extdata", "photos", "1_easy.jpg", package = "LepiVisionR")
#' res <- analyze_larvae(f, calibration = 10, quiet = TRUE)
#' plot(res)
#' plot(res, type = "sizes")
#' @export
plot.larva_analysis <- function(x, type = c("image", "sizes"), image = 1, zoom = NULL, labels = TRUE, lang = c("en", "pt"), ...) {
  if (is.numeric(type)) { image <- type; type <- "image" }
  type <- match.arg(type); lang <- match.arg(lang)
  if (type == "sizes") { lv_plot_sizes(x, lang); return(invisible(x)) }
  if (!is.null(zoom)) image <- x$results$image[match(zoom, x$results$larva_id)]
  i <- if (is.numeric(image)) image else match(basename(image), x$images$image)
  if (is.na(i) || i > nrow(x$images)) stop("Image not in this analysis.", call. = FALSE)
  lv_draw(x, i, zoom, labels); invisible(x)
}

lv_draw <- function(x, i, zoom = NULL, labels = TRUE, pixels = 1600) {
  im <- x$images[i, ]; r <- x$results[x$results$image == im$image, , drop = FALSE]; xl <- c(0, im$width); yl <- c(im$height, 0)
  if (!is.null(zoom)) { b <- r[r$larva_id == zoom, ]; h <- .75 * max(b$x1 - b$x0, b$y1 - b$y0); cx <- (b$x0 + b$x1) / 2; cy <- (b$y0 + b$y1) / 2
    xl <- c(max(0, cx - h), min(im$width, cx + h)); yl <- c(min(im$height, cy + h), max(0, cy - h)) }
  p <- magick::image_orient(magick::image_read(im$path)[1]); g <- sprintf("%dx%d+%d+%d", ceiling(xl[2] - xl[1]), ceiling(yl[1] - yl[2]), floor(xl[1]), floor(yl[2]))
  p <- magick::image_resize(magick::image_crop(p, g, repage = TRUE), sprintf("%dx%d>", pixels, pixels)); op <- graphics::par(mar = c(0, 0, 0, 0), xpd = NA); on.exit(graphics::par(op), add = TRUE)
  graphics::plot(NA, xlim = xl, ylim = yl, asp = 1, axes = FALSE, xlab = "", ylab = "", xaxs = "i", yaxs = "i"); graphics::rasterImage(grDevices::as.raster(p), xl[1], yl[1], xl[2], yl[2])
  small <- if (is.null(zoom)) max(im$width, im$height) / 45 else 0
  for (k in seq_len(nrow(r))) { s <- x$shapes[[r$larva_id[k]]]; if (is.null(s)) next; q <- s$contour
    graphics::polygon(q, col = grDevices::adjustcolor(lv_pal$red, .28), border = "white", lwd = 3.4); graphics::polygon(q, border = lv_pal$red, lwd = 1.9); graphics::lines(s$midline, col = "white", lwd = 1.2)
    a <- (r$x0[k] + r$x1[k]) / 2; b <- (r$y0[k] + r$y1[k]) / 2; e <- max(r$x1[k] - r$x0[k], r$y1[k] - r$y0[k])
    if (e < 2 * small) { t <- seq(0, 2 * pi, length.out = 90); graphics::lines(a + (e * .6 + small * .5) * cos(t), b + (e * .6 + small * .5) * sin(t), col = lv_pal$red, lwd = 1.7) }
    if (labels) { u <- if (is.na(r$length_mm[k])) paste0(round(r$length_px[k]), " px") else paste0(formatC(r$length_mm[k], format = "f", digits = 1), " mm"); cx <- .8
      sw <- graphics::strwidth(u, cex = cx, font = 2) * .62; sh <- abs(graphics::strheight(u, cex = cx)) * 1.05; yy <- r$y0[k] - sh * 2.2 - small * .5; graphics::rect(a - sw, yy + sh, a + sw, yy - sh, col = lv_pal$ink, border = NA); graphics::text(a, yy, u, col = "white", cex = cx, font = 2) } }
}

lv_plot_sizes <- function(x, lang) {
  z <- lv_lengths(x$results); w <- lv_words[[lang]]; if (!length(z$v)) stop("No accepted measurements to plot.", call. = FALSE)
  lim <- if (z$mm) x$scheme$limits; hi <- max(z$v, lim * 1.25) * 1.06; op <- graphics::par(mar = c(3.4, 1, 1.6, 1), mgp = c(2, .5, 0), xpd = NA); on.exit(graphics::par(op), add = TRUE)
  graphics::plot(NA, xlim = c(0, hi), ylim = c(-.55, 1.15), axes = FALSE, xlab = "", ylab = "", xaxs = "i"); ed <- c(0, lim, hi); co <- if (z$mm) lv_pal$class[x$scheme$labels] else lv_pal$red
  if (length(z$v) >= 5) { q <- stats::density(z$v, from = 0, to = hi, n = 400, bw = max(stats::bw.nrd0(z$v), hi / 40)); h <- q$y / max(q$y); ramp <- grDevices::colorRamp(co)
    pos <- (ed[-1] + ed[-length(ed)]) / 2; tt <- if (length(co) > 1) (stats::approx(pos, seq_along(pos), q$x, rule = 2)$y - 1) / (length(pos) - 1) else rep(0, length(q$x)); fill <- if (length(co) > 1) grDevices::rgb(ramp(tt), maxColorValue = 255) else rep(co, length(q$x))
    m <- 60; d <- diff(q$x[1:2]) / 2; for (j in seq_len(m)) { k <- h > (j - 1) / m; if (any(k)) graphics::rect(q$x[k] - d, (j - 1) / m, q$x[k] + d, pmin(j / m, h[k]), col = grDevices::adjustcolor(fill[k], .12 + .75 * j / m), border = NA) }
    graphics::segments(q$x[-400], h[-400], q$x[-1], h[-1], col = fill, lwd = 2) }
  graphics::segments(0, 0, hi, 0, col = lv_pal$line); if (length(lim)) graphics::segments(lim, -.5, lim, 1.08, col = "#B9C5BF", lty = 3)
  if (z$mm) graphics::text((ed[-1] + ed[-length(ed)]) / 2, 1.15, w[x$scheme$labels], adj = c(.5, 0), cex = .85, col = lv_pal$text)
  us <- graphics::par("pin"); r <- .055 * us[2] / 1.7; y <- lv_swarm(z$v / hi * us[1], r); graphics::points(z$v, -.28 + y / us[2] * 1.7, pch = 21, cex = 1.25, lwd = .8, col = "white", bg = if (z$mm) lv_pal$class[z$class] else lv_pal$red)
  md <- stats::median(z$v); graphics::points(md, .03, pch = 25, bg = lv_pal$ink, col = lv_pal$ink, cex = .8); graphics::text(md, .12, paste(w[["median"]], lv_num(md, lang), z$unit), cex = .85, font = 2, col = lv_pal$ink)
  graphics::axis(1, col = NA, col.ticks = NA, col.axis = lv_pal$muted, cex.axis = .8); graphics::mtext(paste0(w[["length"]], " (", z$unit, ")"), 1, 2, cex = .85, col = lv_pal$muted)
}
