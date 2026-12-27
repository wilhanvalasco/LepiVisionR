#' Draw outlines and midlines over the photograph
#'
#' @param x A `larva_analysis` object.
#' @param image Image name or index.
#' @param zoom `NULL` for the whole image or a `larva_id` to zoom on.
#' @param labels Write the measurements beside each caterpillar.
#' @param ... Not used.
#' @return `x`, invisibly.
#' @examples
#' f <- system.file("extdata", "example_larvae.png", package = "LepiVisionR")
#' plot(analyze_larvae(f, quiet = TRUE))
#' @export
plot.larva_analysis <- function(x, image = 1, zoom = NULL, labels = TRUE, ...) {
  if (!is.null(zoom)) image <- x$results$image[match(zoom, x$results$larva_id)]
  i <- if (is.numeric(image)) image else match(basename(image), x$images$image)
  if (is.na(i) || i > nrow(x$images)) stop("Image not in this analysis.", call. = FALSE)
  im <- x$images[i, ]; r <- x$results[x$results$image == im$image, , drop = FALSE]
  a <- lv_read(im$path) / 255; xl <- c(0, im$width); yl <- c(im$height, 0)
  if (!is.null(zoom)) { b <- r[r$larva_id == zoom, ]; h <- .75 * max(b$x1 - b$x0, b$y1 - b$y0)
    cx <- (b$x0 + b$x1) / 2; cy <- (b$y0 + b$y1) / 2
    xl <- c(max(0, cx - h), min(im$width, cx + h)); yl <- c(min(im$height, cy + h), max(0, cy - h)) }
  X <- max(1, floor(xl[1])):ceiling(xl[2]); Y <- max(1, floor(yl[2])):ceiling(yl[1]); a <- a[X, Y, , drop = FALSE]
  op <- graphics::par(mar = c(0, 0, 0, 0)); on.exit(graphics::par(op), add = TRUE)
  graphics::plot(NA, xlim = xl, ylim = yl, asp = 1, axes = FALSE, xlab = "", ylab = "", xaxs = "i", yaxs = "i")
  graphics::rasterImage(as.raster(aperm(a, c(2, 1, 3))), min(X) - 1, max(Y), max(X), min(Y) - 1)
  for (id in r$larva_id) { s <- x$shapes[[id]]; if (is.null(s)) next
    graphics::lines(rbind(s$contour, s$contour[1, ]), col = "#60A5FA", lwd = 1.4); graphics::lines(s$midline, col = "#FFFFFF", lwd = 1.1) }
  if (labels && nrow(r)) graphics::text((r$x0 + r$x1) / 2, r$y0, ifelse(is.na(r$length_mm), paste0(r$length_px, " px"),
    paste0(r$length_mm, " mm")), pos = 3, col = "white", cex = .8, font = 2)
  invisible(x)
}

#' Save results, annotated images and a report
#'
#' @param x A `larva_analysis` object.
#' @param dir Output folder, created if needed.
#' @param images Also save the annotated images (PNG).
#' @param report Also write a self-contained HTML report.
#' @return Paths of the files written, invisibly.
#' @examples
#' f <- system.file("extdata", "example_larvae.png", package = "LepiVisionR")
#' export_results(analyze_larvae(f, quiet = TRUE), file.path(tempdir(), "larvae"), images = FALSE)
#' @export
export_results <- function(x, dir, images = TRUE, report = TRUE) {
  if (!inherits(x, "larva_analysis")) stop("`x` must come from analyze_larvae().", call. = FALSE)
  dir.create(dir, showWarnings = FALSE, recursive = TRUE); out <- file.path(dir, c("larvae.csv", "images.csv"))
  utils::write.csv(x$results, out[1], row.names = FALSE); utils::write.csv(x$images[names(x$images) != "path"], out[2], row.names = FALSE)
  if (images) for (i in seq_len(nrow(x$images))) {
    f <- file.path(dir, paste0(tools::file_path_sans_ext(x$images$image[i]), "_annotated.png")); s <- 1600 / max(x$images$width[i], x$images$height[i])
    grDevices::png(f, round(x$images$width[i] * s), round(x$images$height[i] * s), res = 130)
    tryCatch(plot(x, i), finally = grDevices::dev.off()); out <- c(out, f) }
  if (report) { f <- file.path(dir, "report.html"); writeLines(lv_report(x), f, useBytes = TRUE); out <- c(out, f) }
  invisible(out)
}

lv_esc <- function(s) gsub(">", "&gt;", gsub("<", "&lt;", gsub("&", "&amp;", as.character(s), fixed = TRUE), fixed = TRUE), fixed = TRUE)
lv_report <- function(x) {
  r <- x$results; v <- c("larva_id", "score", "length_px", "length_mm", "length_mm_low", "length_mm_high", "size_class", "class_probability", "quality")
  tb <- paste0("<tr>", apply(as.matrix(format(r[, v], trim = TRUE)), 1, function(z) paste0("<td>", lv_esc(z), "</td>", collapse = "")), "</tr>", collapse = "\n")
  if (!nrow(r)) tb <- "<tr><td colspan='9'>No caterpillars detected.</td></tr>"
  c("<!doctype html><html lang='en'><meta charset='utf-8'><title>LepiVisionR report</title>",
    "<style>body{font:15px/1.6 Inter,system-ui,sans-serif;color:#111827;max-width:1000px;margin:48px auto;padding:0 24px}h1{font-weight:600;color:#0F172A}",
    "table{border-collapse:collapse;width:100%;font-size:13px}td,th{border-bottom:1px solid #E2E8F0;padding:7px 6px;text-align:left}th{color:#64748B;font-weight:500}p{color:#334155}</style>",
    sprintf("<h1>Caterpillar size report</h1><p>%d caterpillar(s) in %d image(s). LepiVisionR %s, model %s, %s.</p>", nrow(r), nrow(x$images), x$settings$package, x$settings$model, x$settings$date),
    "<table><tr>", paste0("<th>", c("ID", "Score", "Length (px)", "Length (mm)", "Low 95%", "High 95%", "Size class", "Probability", "Quality"), "</th>", collapse = ""), "</tr>", tb, "</table>",
    sprintf("<p>Size classes: %s.%s</p>", lv_esc(x$scheme$source), if (is.na(x$scheme$url)) "" else sprintf(" <a href='%s'>Source</a>", x$scheme$url)),
    "<p>Areas without a detection are not proof of absence. Size is not an instar estimate or a control recommendation.</p></html>")
}
