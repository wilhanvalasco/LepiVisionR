#' Export measurements, images and a report
#'
#' @param x A `larva_analysis` object, or a list of them (one per photograph).
#' @param dir Output folder, created if needed.
#' @param what What to write: `"csv"` and `"xlsx"` tables, annotated `"images"`, binary `"masks"`, one `"crops"` image per
#'   caterpillar, the HTML `"report"` and the same report as `"pdf"`. `"xlsx"` needs the \pkg{zip} package.
#' @param lang Language of the report, `"en"` or `"pt"`.
#' @param info Optional named list for the report header: `title`, `author`, `site`, `notes`.
#' @return Paths of the files written, invisibly.
#' @examples
#' f <- system.file("extdata", "photos", "1_easy.jpg", package = "LepiVisionR")
#' res <- analyze_larvae(f, calibration = 10, quiet = TRUE)
#' export_results(res, file.path(tempdir(), "larvae"), what = c("csv", "report"))
#' @export
export_results <- function(x, dir, what = c("csv", "images", "report"), lang = c("en", "pt"), info = list()) {
  x <- lv_merge(x); lang <- match.arg(lang); what <- match.arg(what, c("csv", "xlsx", "images", "masks", "crops", "report", "pdf"), several.ok = TRUE)
  dir.create(dir, showWarnings = FALSE, recursive = TRUE); out <- character(); r <- x$results; im <- x$images[names(x$images) != "path"]
  sub <- function(d) { p <- file.path(dir, d); dir.create(p, showWarnings = FALSE); p }
  if ("csv" %in% what) { f <- file.path(dir, c("larvae.csv", "images.csv")); utils::write.csv(r, f[1], row.names = FALSE); utils::write.csv(im, f[2], row.names = FALSE); out <- c(out, f) }
  if ("xlsx" %in% what) { f <- file.path(dir, "larvae.xlsx"); s <- x$settings
    lv_xlsx(list(larvae = r, images = im, settings = data.frame(setting = c(names(s), "size_scheme", "size_limits_mm"), value = c(vapply(s, as.character, ""), x$scheme$source, paste(x$scheme$limits, collapse = "; ")))), f); out <- c(out, f) }
  base <- tools::file_path_sans_ext(x$images$image); fine <- which(x$images$status != "failed")
  if ("images" %in% what) { p <- sub("annotated"); for (i in fine) { f <- file.path(p, paste0(base[i], "_annotated.png")); s <- 2000 / max(x$images$width[i], x$images$height[i])
      grDevices::png(f, round(x$images$width[i] * s), round(x$images$height[i] * s), res = 160); tryCatch(lv_draw(x, i), finally = grDevices::dev.off()); out <- c(out, f) } }
  if ("masks" %in% what) { p <- sub("masks"); for (i in fine) { f <- file.path(p, paste0(base[i], "_mask.png")); g <- magick::image_draw(magick::image_blank(x$images$width[i], x$images$height[i], "black"), antialias = FALSE)
      for (id in r$larva_id[r$image == x$images$image[i]]) if (!is.null(x$shapes[[id]])) graphics::polygon(x$shapes[[id]]$contour, col = "white", border = NA)
      grDevices::dev.off(); magick::image_write(magick::image_convert(g, type = "bilevel"), f, format = "png"); out <- c(out, f) } }
  if ("crops" %in% what && nrow(r)) { p <- sub("crops"); for (id in r$larva_id) { f <- file.path(p, paste0(id, ".png")); grDevices::png(f, 700, 700, res = 130); tryCatch(lv_draw(x, match(r$image[r$larva_id == id], x$images$image), id), finally = grDevices::dev.off()); out <- c(out, f) } }
  if ("report" %in% what) { f <- file.path(dir, "report.html"); writeLines(enc2utf8(lv_report(x, lang, info)), f, useBytes = TRUE); out <- c(out, f) }
  if ("pdf" %in% what) { f <- file.path(dir, "report.pdf"); lv_pdf(x, f, lang, info); out <- c(out, f) }
  invisible(out)
}

#' Join analyses of single photographs
#' @noRd
lv_merge <- function(x) {
  if (inherits(x, "larva_analysis")) return(x)
  if (!is.list(x) || !length(x) || !all(vapply(x, inherits, TRUE, "larva_analysis"))) stop("`x` must come from analyze_larvae().", call. = FALSE)
  y <- x[[1]]; y$results <- do.call(rbind, lapply(x, `[[`, "results")); y$images <- do.call(rbind, lapply(x, `[[`, "images")); y$shapes <- do.call(c, unname(lapply(x, `[[`, "shapes"))); rownames(y$results) <- rownames(y$images) <- NULL
  y
}

lv_esc <- function(s) gsub("'", "&#39;", gsub(">", "&gt;", gsub("<", "&lt;", gsub("&", "&amp;", as.character(s), fixed = TRUE), fixed = TRUE), fixed = TRUE), fixed = TRUE)

#' Minimal Office Open XML workbook, inline strings
#' @noRd
lv_xlsx <- function(sheets, file) {
  if (!requireNamespace("zip", quietly = TRUE)) stop("Excel files need the zip package: install.packages(\"zip\")", call. = FALSE)
  d <- tempfile("xlsx"); on.exit(unlink(d, recursive = TRUE)); for (p in c("_rels", "xl/_rels", "xl/worksheets")) dir.create(file.path(d, p), recursive = TRUE)
  h <- "<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>"; w <- function(s, f) writeLines(enc2utf8(paste0(h, s)), file.path(d, f), useBytes = TRUE); n <- length(sheets); ns <- "http://schemas.openxmlformats.org/"
  x <- function(s) gsub("[[:cntrl:]]", " ", lv_esc(s)); col <- function(i) ifelse(i > 26, paste0(LETTERS[(i - 1) %/% 26], LETTERS[(i - 1) %% 26 + 1]), LETTERS[(i - 1) %% 26 + 1])
  for (k in seq_len(n)) { t <- sheets[[k]]; cell <- function(v, i, r, st = 0) if (is.na(v)) "" else if (is.numeric(v)) sprintf("<c r=\"%s%d\"><v>%s</v></c>", col(i), r, format(v, digits = 15)) else sprintf("<c r=\"%s%d\" t=\"inlineStr\" s=\"%d\"><is><t>%s</t></is></c>", col(i), r, st, x(v))
    rows <- c(paste0("<row r=\"1\">", paste0(vapply(seq_along(t), function(i) cell(names(t)[i], i, 1, 1), ""), collapse = ""), "</row>"), vapply(seq_len(nrow(t)), function(r) paste0("<row r=\"", r + 1, "\">", paste0(vapply(seq_along(t), function(i) cell(t[[i]][r], i, r + 1), ""), collapse = ""), "</row>"), ""))
    w(paste0("<worksheet xmlns=\"", ns, "spreadsheetml/2006/main\"><sheetViews><sheetView workbookViewId=\"0\"><pane ySplit=\"1\" topLeftCell=\"A2\" activePane=\"bottomLeft\" state=\"frozen\"/></sheetView></sheetViews><cols><col min=\"1\" max=\"", length(t), "\" width=\"19\" customWidth=\"1\"/></cols><sheetData>", paste(rows, collapse = ""), "</sheetData></worksheet>"), sprintf("xl/worksheets/sheet%d.xml", k)) }
  w(paste0("<styleSheet xmlns=\"", ns, "spreadsheetml/2006/main\"><fonts count=\"2\"><font><sz val=\"11\"/><name val=\"Calibri\"/></font><font><b/><sz val=\"11\"/><name val=\"Calibri\"/></font></fonts><fills count=\"2\"><fill><patternFill patternType=\"none\"/></fill><fill><patternFill patternType=\"gray125\"/></fill></fills><borders count=\"1\"><border/></borders><cellStyleXfs count=\"1\"><xf/></cellStyleXfs><cellXfs count=\"2\"><xf fontId=\"0\"/><xf fontId=\"1\" applyFont=\"1\"/></cellXfs></styleSheet>"), "xl/styles.xml")
  w(paste0("<workbook xmlns=\"", ns, "spreadsheetml/2006/main\" xmlns:r=\"", ns, "officeDocument/2006/relationships\"><sheets>", paste0(sprintf("<sheet name=\"%s\" sheetId=\"%d\" r:id=\"rId%d\"/>", names(sheets), seq_len(n), seq_len(n)), collapse = ""), "</sheets></workbook>"), "xl/workbook.xml")
  rel <- function(id, type, to) sprintf("<Relationship Id=\"%s\" Type=\"%sofficeDocument/2006/relationships/%s\" Target=\"%s\"/>", id, ns, type, to); R <- function(s) paste0("<Relationships xmlns=\"", ns, "package/2006/relationships\">", paste(s, collapse = ""), "</Relationships>")
  w(R(c(rel(paste0("rId", seq_len(n)), "worksheet", sprintf("worksheets/sheet%d.xml", seq_len(n))), rel(paste0("rId", n + 1), "styles", "styles.xml"))), "xl/_rels/workbook.xml.rels"); w(R(rel("rId1", "officeDocument", "xl/workbook.xml")), "_rels/.rels")
  ct <- "application/vnd.openxmlformats-officedocument.spreadsheetml."; w(paste0("<Types xmlns=\"", ns, "package/2006/content-types\"><Default Extension=\"rels\" ContentType=\"application/vnd.openxmlformats-package.relationships+xml\"/><Default Extension=\"xml\" ContentType=\"application/xml\"/><Override PartName=\"/xl/workbook.xml\" ContentType=\"", ct, "sheet.main+xml\"/><Override PartName=\"/xl/styles.xml\" ContentType=\"", ct, "styles+xml\"/>", paste0(sprintf("<Override PartName=\"/xl/worksheets/sheet%d.xml\" ContentType=\"%sworksheet+xml\"/>", seq_len(n), ct), collapse = ""), "</Types>"), "[Content_Types].xml")
  file <- file.path(normalizePath(dirname(file)), basename(file)); unlink(file); zip::zip(file, c("[Content_Types].xml", "_rels", "xl"), root = d); invisible(file)
}

#' Self-contained HTML report
#' @noRd
lv_report <- function(x, lang = "en", info = list()) {
  w <- lv_words[[lang]]; r <- x$results; z <- lv_lengths(r); e <- function(k) if (length(info[[k]]) && nzchar(info[[k]])) lv_esc(info[[k]]); u <- function(v) paste(lv_num(v, lang), z$unit)
  kpi <- function(k, v) sprintf("<div><span>%s</span><b>%s</b></div>", w[[k]], v); q <- function(s) if (lang == "pt") unname(lv_quality_pt[s]) else s
  len <- function(i) if (is.na(r$length_px[i])) "&ndash;" else if (is.na(r$length_mm[i])) paste(round(r$length_px[i]), "px") else paste(lv_num(r$length_mm[i], lang), "mm"); iv <- function(i) if (is.na(r$length_mm[i])) "&ndash;" else paste(lv_num(r$length_mm_low[i], lang), if (lang == "pt") "a" else "to", lv_num(r$length_mm_high[i], lang))
  body <- if (!nrow(r)) sprintf("<p>%s</p>", w[["none"]]) else paste0("<table><thead><tr>", paste0("<th>", w[c("id", "mm", "ci", "width", "class", "score", "quality")], "</th>", collapse = ""), "</tr></thead><tbody>", paste0(vapply(seq_len(nrow(r)), function(i)
    sprintf("<tr><td>%s</td><td><b>%s</b></td><td>%s</td><td>%s</td><td><i class='dot' style='background:%s'></i>%s</td><td>%s</td><td>%s</td></tr>", lv_esc(r$larva_id[i]), len(i), iv(i), if (is.na(r$width_mm[i])) "&ndash;" else paste(lv_num(r$width_mm[i], lang), "mm"), lv_pal$class[[r$size_class[i]]], w[[r$size_class[i]]], if (is.na(r$score[i])) w[["manual"]] else paste0(round(100 * r$score[i]), "%"), lv_esc(q(r$quality[i]))), ""), collapse = ""), "</tbody></table>")
  figs <- paste0(vapply(which(x$images$status != "failed"), function(i) sprintf("<figure><img alt='' src='%s'><figcaption>%s<b>%d</b></figcaption></figure>", lv_thumb(x, i), lv_esc(x$images$image[i]), x$images$n_larvae[i]), ""), collapse = "")
  meta <- c(if (!is.null(e("author"))) sprintf("<span>%s <b>%s</b></span>", w[["by"]], e("author")), if (!is.null(e("site"))) sprintf("<span>%s <b>%s</b></span>", w[["place"]], e("site")), sprintf("<span>%s</span>", if (lang == "pt") format(Sys.Date(), "%d/%m/%Y") else format(Sys.Date(), "%Y-%m-%d")))
  sec <- function(t, s) if (nzchar(s)) sprintf("<section><h2>%s</h2>%s</section>", w[[t]], s) else ""
  paste0("<!doctype html><html lang='", if (lang == "pt") "pt-BR" else "en", "'><head><meta charset='utf-8'><meta name='viewport' content='width=device-width,initial-scale=1'><title>", if (is.null(e("title"))) w[["title"]] else e("title"), "</title><style>", lv_report_css, "</style></head><body><header><p>LepiVisionR</p><h1>", if (is.null(e("title"))) w[["title"]] else e("title"), "</h1><div class='meta'>", paste(meta, collapse = ""), "</div></header><main><div class='kpis'>",
    kpi("count", nrow(r)), kpi("photos", nrow(x$images)), if (length(z$v)) paste0(kpi("med", u(stats::median(z$v))), kpi("range", paste(lv_num(min(z$v), lang), if (lang == "pt") "a" else "to", u(max(z$v))))) else "", kpi("review", sum(r$quality != "ok")), "</div>",
    if (length(z$v) && !z$mm) sprintf("<p class='note'>%s</p>", w[["nomm"]]) else "", sec("dist", lv_svg_sizes(r, x$scheme, lang)), sec("comp", lv_html_classes(r, x$scheme, lang)), sec("byimg", lv_svg_images(x, lang)), sprintf("<section><div class='figs%s'>%s</div></section>", if (nrow(x$images) == 1) " one" else "", figs), sec("table", body),
    if (!is.null(e("notes"))) sec("notes", sprintf("<p>%s</p>", e("notes"))) else "", sprintf("<section class='method'><h2>%s</h2><p>%s</p><p>%s</p><p>%s: %s.%s</p><p>LepiVisionR %s, %s %s.</p></section></main></body></html>", w[["method"]], w[["m1"]], w[["m2"]], w[["src"]], lv_esc(x$scheme$source), if (is.na(x$scheme$url)) "" else sprintf(" <a href='%s'>%s</a>", x$scheme$url, "link"), x$settings$package, if (lang == "pt") "modelo" else "model", x$settings$model))
}
lv_report_css <- paste0("*{box-sizing:border-box}body{margin:0;background:#fff;color:#24302B;font:15px/1.6 Inter,'IBM Plex Sans',system-ui,-apple-system,'Segoe UI',sans-serif;-webkit-print-color-adjust:exact;print-color-adjust:exact}",
  "header{background:#0B1512;color:#fff;padding:44px max(28px,calc(50vw - 440px)) 36px}header p{margin:0 0 14px;color:#8FB5A5;font-size:13px}h1{font-size:34px;line-height:1.15;font-weight:600;letter-spacing:-.02em;margin:0 0 16px;text-wrap:balance}.meta{display:flex;flex-wrap:wrap;gap:4px 26px;color:#A9BDB4;font-size:13px}.meta b{color:#fff;font-weight:500}",
  "main{max-width:936px;margin:0 auto;padding:0 28px 60px}.kpis{display:flex;flex-wrap:wrap;gap:16px 44px;padding:26px 0;border-bottom:1px solid #E4EAE7}.kpis span{display:block;color:#6B7A73;font-size:13px}.kpis b{font-size:26px;font-weight:600;letter-spacing:-.02em;color:#0B1512;font-variant-numeric:tabular-nums}section{margin-top:40px;break-inside:avoid}h2{font-size:18px;font-weight:600;letter-spacing:-.01em;color:#0B1512;margin:0 0 14px}",
  ".ribbon{display:flex;gap:3px;height:22px}.ribbon i{border-radius:3px}.ribbon i:first-child{border-radius:11px 3px 3px 11px}.ribbon i:last-child{border-radius:3px 11px 11px 3px}.ribbon i:only-child{border-radius:11px}.keys{display:flex;flex-wrap:wrap;gap:8px 30px;margin-top:14px}.keys div{display:flex;align-items:baseline;gap:7px}.keys i,.dot{display:inline-block;width:9px;height:9px;border-radius:50%}.keys b{font-size:18px;color:#0B1512}.keys em{font-style:normal;color:#6B7A73;font-size:13px}.dot{margin-right:7px}",
  ".figs{display:grid;grid-template-columns:repeat(auto-fill,minmax(270px,1fr));gap:18px}.figs.one{grid-template-columns:1fr}figure{margin:0;break-inside:avoid}figure img{width:100%;border-radius:8px;display:block}figcaption{display:flex;justify-content:space-between;font-size:13px;color:#6B7A73;margin-top:6px;word-break:break-all}figcaption b{color:#0B1512}table{width:100%;border-collapse:collapse;font-size:13.5px;font-variant-numeric:tabular-nums}th{text-align:left;color:#6B7A73;font-weight:500}th,td{padding:8px 10px 8px 0;border-bottom:1px solid #E4EAE7}td b{font-weight:600}.note{color:#6B7A73}.method{font-size:13px;color:#6B7A73}.method p{max-width:72ch;margin:0 0 8px}a{color:#0B5D44}@media print{header{padding-left:28px;padding-right:28px}section{margin-top:26px}}")

#' Report as a PDF file, drawn with base graphics
#' @noRd
lv_pdf <- function(x, file, lang = "en", info = list()) {
  w <- lv_words[[lang]]; r <- x$results; z <- lv_lengths(r); has <- function(k) length(info[[k]]) && nzchar(info[[k]]); W <- 8.27; H <- 11.69; M <- .75
  grDevices::pdf(file, W, H, title = if (has("title")) info$title else w[["title"]], pointsize = 10, useDingbats = FALSE); on.exit(grDevices::dev.off()); page <- 0L
  op <- graphics::par(no.readonly = TRUE); font <- function(...) graphics::text(..., family = "Helvetica", adj = c(0, 1))
  fresh <- function() { page <<- page + 1L; graphics::par(fig = c(0, 1, 0, 1), mar = rep(0, 4), new = FALSE, xpd = NA); graphics::plot(NA, xlim = c(0, W), ylim = c(H, 0), axes = FALSE, xlab = "", ylab = "", xaxs = "i", yaxs = "i")
    graphics::text(M, H - .45, paste0("LepiVisionR ", x$settings$package), adj = c(0, .5), cex = .75, col = lv_pal$muted); graphics::text(W - M, H - .45, page, adj = c(1, .5), cex = .75, col = lv_pal$muted) }
  back <- function() { graphics::par(fig = c(0, 1, 0, 1), mar = rep(0, 4), new = TRUE); graphics::plot(NA, xlim = c(0, W), ylim = c(H, 0), axes = FALSE, xlab = "", ylab = "", xaxs = "i", yaxs = "i") }
  box <- function(x0, y0, x1, y1) { graphics::par(fig = c(x0 / W, x1 / W, 1 - y1 / H, 1 - y0 / H), new = TRUE) }
  head <- function(y, k) { font(M, y, w[[k]], cex = 1.25, font = 2, col = lv_pal$green); y + .34 }
  fresh(); y <- M; for (l in strwrap(if (has("title")) info$title else w[["title"]], 44)) { font(M, y, l, cex = 2, font = 2, col = lv_pal$ink); y <- y + .36 }
  meta <- c(if (has("author")) paste(w[["by"]], info$author), if (has("site")) paste(w[["place"]], info$site), if (lang == "pt") format(Sys.Date(), "%d/%m/%Y") else format(Sys.Date(), "%Y-%m-%d")); font(M, y + .05, paste(meta, collapse = "     "), cex = .95, col = lv_pal$muted); y <- y + .55
  k <- c(count = nrow(r), photos = nrow(x$images)); if (length(z$v)) k <- c(k, med = paste(lv_num(stats::median(z$v), lang), z$unit), range = paste(lv_num(min(z$v), lang), if (lang == "pt") "a" else "to", lv_num(max(z$v), lang))); k <- c(k, review = sum(r$quality != "ok"))
  xs <- seq(M, W - M, length.out = length(k) + 1)[seq_along(k)]; font(xs, y, w[names(k)], cex = .8, col = lv_pal$muted); font(xs, y + .18, k, cex = 1.35, font = 2, col = lv_pal$ink); y <- y + .75
  if (length(z$v)) { y <- head(y, "dist"); box(M, y, W - M, y + 2.6); lv_plot_sizes(x, lang); back(); y <- y + 2.8 }
  if (has("notes")) { y <- head(y, "notes"); for (l in strwrap(info$notes, 105)) { font(M, y, l, cex = .95, col = lv_pal$text); y <- y + .18 }; y <- y + .2 }
  y <- head(y, "method"); for (l in strwrap(c(w[["m1"]], w[["m2"]], paste0(w[["src"]], ": ", x$scheme$source, ".")), 105)) { font(M, y, l, cex = .9, col = lv_pal$text); y <- y + .18 }
  im <- which(x$images$status != "failed"); s <- (W - 2 * M - .3) / 2
  for (i in seq_along(im)) { q <- (i - 1) %% 4; if (!q) { fresh(); invisible(head(M, "photos")) }; a <- M + (q %% 2) * (s + .3); b <- M + .5 + (q %/% 2) * 4.9; f <- x$images$width[im[i]] / x$images$height[im[i]]; h <- min(s / f, 4.4); u <- h * f
    box(a, b, a + u, b + h); graphics::par(mar = rep(0, 4)); lv_draw(x, im[i], labels = FALSE, pixels = 720); back(); font(a, b + h + .06, x$images$image[im[i]], cex = .75, col = lv_pal$muted); graphics::text(a + u, b + h + .06, x$images$n_larvae[im[i]], adj = c(1, 1), cex = .9, font = 2) }
  if (nrow(r)) { at <- M + c(0, 2.35, 3.25, 4.5, 5.35); tx <- cbind(r$larva_id, ifelse(is.na(r$length_px), "", ifelse(is.na(r$length_mm), paste(round(r$length_px), "px"), paste(lv_num(r$length_mm, lang), "mm"))), ifelse(is.na(r$length_mm), "", paste(lv_num(r$length_mm_low, lang), if (lang == "pt") "a" else "to", lv_num(r$length_mm_high, lang))),
      w[r$size_class], if (lang == "pt") lv_quality_pt[r$quality] else r$quality); y <- H
    for (i in seq_len(nrow(tx))) { if (y > H - 1) { fresh(); y <- head(M, "table"); font(at, y, w[c("id", "mm", "ci", "class", "quality")], cex = .8, font = 2, col = lv_pal$ink); y <- y + .22; graphics::segments(M, y, W - M, y, col = lv_pal$ink) }
      font(at, y + .05, substr(tx[i, ], 1, 44), cex = .78, col = lv_pal$text); y <- y + .225; graphics::segments(M, y, W - M, y, col = lv_pal$line) } }
  invisible(file)
}
