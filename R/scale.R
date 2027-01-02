# Scale without a reference in the photograph -----------------------------------

#' Lenses calibrated by the author: px per mm = a + b * focus position, for a photograph 4032 px on the longer side
#' @noRd
lv_lenses <- list(list(lens = "iPhone 8 back camera 3.99mm f/1.8", a = 2.034, b = 0.2043, range = c(50, 115), cv = 0.10, typical = NA_real_, cv_typical = NA_real_, n = 55L))

#' Camera data written in the file (Exif, JPEG or HEIC). Returns NULL when there is none, as in pictures sent by messaging apps
#' @noRd
lv_meta <- function(path) {
  b <- readBin(path, "raw", file.size(path)); at <- NA
  for (h in list(c(charToRaw("Exif"), as.raw(c(0, 0)), charToRaw("MM"), as.raw(c(0, 42))), c(charToRaw("Exif"), as.raw(c(0, 0)), charToRaw("II"), as.raw(c(42, 0))))) {
    i <- grepRaw(h, b, fixed = TRUE); if (length(i)) { at <- i + 6L; break } }
  if (is.na(at)) return(NULL)
  b <- b[at:length(b)]; little <- b[1] == as.raw(0x49)
  int <- function(x, size, le) { x <- as.integer(x); if (le) x <- rev(x); sum(x * 256^((size - 1):0)) }
  ifd <- function(b, o, le) { n <- int(b[o + 1:2], 2, le); if (is.na(n) || n > 500) return(list()); out <- list()
    for (k in seq_len(n)) { e <- b[o + 2 + 12 * (k - 1) + 1:12]; if (length(e) < 12) break; ty <- int(e[3:4], 2, le); ct <- int(e[5:8], 4, le); sz <- c(1, 1, 2, 4, 8, 1, 1, 2, 4, 8, 4, 8)[ty] * ct; if (is.na(sz)) next
      p <- if (sz <= 4) 8 + 12 * (k - 1) + o + 2 else int(e[9:12], 4, le); if (p + sz > length(b)) next
      out[[sprintf("%04X", int(e[1:2], 2, le))]] <- list(type = ty, n = ct, raw = b[p + seq_len(sz)]) }
    out }
  num <- function(v, le) { if (is.null(v)) return(NA_real_); s <- c(1, 1, 2, 4, 4, 1, 1, 2, 4, 4)[v$type]; f <- function(j) { q <- int(v$raw[(j - 1) * s + seq_len(s)], s, le); if (v$type %in% c(9, 10) && q >= 2^31) q - 2^32 else q }
    if (v$type %in% c(5, 10)) f(1) / f(2) else f(1) }
  text <- function(v) if (is.null(v)) NA_character_ else { r <- v$raw[v$raw != as.raw(0)]; trimws(rawToChar(r)) }
  z <- ifd(b, int(b[5:8], 4, little), little); if (is.null(z[["8769"]])) return(NULL); x <- ifd(b, num(z[["8769"]], little), little)
  focus <- NA_real_; m <- x[["927C"]]$raw
  if (!is.null(m) && length(m) > 20 && identical(m[1:5], charToRaw("Apple"))) focus <- num(ifd(m, 14, FALSE)[["002F"]], FALSE)
  zoom <- num(x[["A404"]], little)
  list(model = text(z[["0110"]]), lens = text(x[["A434"]]), focus = focus, zoom = if (is.finite(zoom) && zoom > 0) zoom else 1, side = c(num(x[["A002"]], little), num(x[["A003"]], little)))
}

#' Scale estimated from the camera, without a reference in the photograph
#'
#' Phones write in the file the position of the lens when it focused. The
#' closer the leaf, the farther the lens moves, so this position gives the
#' distance and, with it, the number of pixels per millimetre. The relation is
#' particular to each lens. The package ships the one of the rear camera of the
#' iPhone 8, measured in the study. For another phone, use [calibrate_phone()]
#' once.
#'
#' The estimate fails, and `NA` is returned with the reason, when the picture
#' lost its camera data (as happens in messaging apps), was cropped, or was
#' focused outside the calibrated range, a sign that the focus was not on the
#' caterpillar.
#'
#' On the study photographs, with each series left out, the scale differed from
#' the one obtained with the pot by 4.5% on average, and length in millimetres
#' by 6.3%. The interval reported (`cv` of 10%) also covers the uncertainty of the
#' pot itself. A ruler beside the caterpillar is still more accurate.
#'
#' @param images Paths to the original files (JPEG or HEIC).
#' @param phone Result of [calibrate_phone()], or `NULL` for the lenses that
#'   ship with the package.
#' @return A data frame with one row per image: `image`, `lens`,
#'   `focus_position`, `px_per_mm`, `cv`, `source` (`"focus"`, `"typical
#'   distance"` or `"none"`) and `reason`.
#' @seealso [analyze_larvae()], which accepts `calibration = "photo"`.
#' @examples
#' f <- system.file("extdata", "photos", "1_easy.jpg", package = "lepiVisionR")
#' photo_scale(f) # the examples were stripped of camera data
#' @export
photo_scale <- function(images, phone = NULL) {
  if (!is.null(phone) && !inherits(phone, "larva_phone")) stop("`phone` must come from calibrate_phone().", call. = FALSE)
  do.call(rbind, lapply(images, lv_photo_scale, phone = phone))
}

lv_photo_scale <- function(f, phone = NULL, size = NULL) {
  if (!file.exists(f)) stop("Image not found: ", f, call. = FALSE)
  m <- tryCatch(lv_meta(f), error = function(e) NULL); if (is.null(m)) m <- list(lens = NA_character_, focus = NA_real_, zoom = 1, side = c(NA, NA))
  ans <- function(px, cv, source, reason = "") data.frame(image = basename(f), lens = m$lens, focus_position = m$focus, px_per_mm = px, cv = cv, source = source, reason = reason)
  if (is.null(size)) { i <- magick::image_info(magick::image_read(f)[1]); size <- c(i$width, i$height) }
  full <- if (all(is.finite(m$side)) && all(m$side > 0)) m$side else c(4, 3); cropped <- abs(max(size) / min(size) / (max(full) / min(full)) - 1) > 0.02; k <- max(size) / 4032 * m$zoom
  L <- if (!is.null(phone)) unclass(phone) else { i <- vapply(lv_lenses, function(v) identical(v$lens, m$lens), TRUE); if (any(i)) lv_lenses[[which(i)[1]]] }
  typical <- function(reason) if (!is.null(phone) && !cropped && is.finite(L$typical) && (is.na(m$lens) || is.na(L$lens) || identical(L$lens, m$lens))) ans(L$typical * k, L$cv_typical, "typical distance", reason) else ans(NA_real_, NA_real_, "none", reason)
  if (cropped) return(typical("the picture was cropped"))
  if (is.na(m$focus)) return(typical("no focus data in the file"))
  if (is.null(L) || is.na(L$b) || (!is.na(L$lens) && !identical(L$lens, m$lens))) return(typical("lens not calibrated"))
  if (m$focus < L$range[1] || m$focus > L$range[2]) return(typical("focus outside the calibrated range"))
  ans((L$a + L$b * m$focus) * k, L$cv, "focus")
}

#' Learn the scale of a phone from a few photographs with a ruler
#'
#' Photograph a ruler with the same camera, at two or more distances similar to
#' the ones used in the field, and measure its scale with [calibrate_image()].
#' The result gives the scale of later photographs, with no ruler, in
#' [photo_scale()] and [analyze_larvae()].
#'
#' With focus data in the files, scale is taken as proportional to the focus
#' position. Without them, the typical distance is used, which only works if the
#' photographs are always taken in the same way.
#'
#' @param images Paths to the photographs with a ruler.
#' @param px_per_mm Pixels per millimetre in each one, as numbers or as a list of
#'   results of [calibrate_image()].
#' @return An object of class `larva_phone`. Save it with [saveRDS()].
#' @examples
#' \dontrun{
#' ruler <- c("ruler_near.jpg", "ruler_far.jpg", "ruler_mid.jpg")
#' phone <- calibrate_phone(ruler, c(24.1, 14.8, 18.9))
#' analyze_larvae("field_photos/", calibration = phone)
#' }
#' @export
calibrate_phone <- function(images, px_per_mm) {
  s <- vapply(as.list(px_per_mm), function(v) as.numeric(if (inherits(v, "larva_calibration")) v$px_per_mm else v), 0)
  if (length(images) < 2 || length(s) != length(images)) stop("Give at least two photographs and one scale for each.", call. = FALSE)
  if (any(!is.finite(s) | s <= 0)) stop("Scales must be positive.", call. = FALSE)
  m <- lapply(images, function(f) { if (!file.exists(f)) stop("Image not found: ", f, call. = FALSE); q <- tryCatch(lv_meta(f), error = function(e) NULL); i <- magick::image_info(magick::image_read(f)[1]); z <- if (is.null(q)) 1 else q$zoom
    data.frame(lens = if (is.null(q)) NA_character_ else q$lens, focus = if (is.null(q)) NA_real_ else q$focus, k = max(i$width, i$height) / 4032 * z) })
  m <- do.call(rbind, m); if (length(unique(m$lens)) > 1) stop("The photographs come from different lenses: ", paste(unique(m$lens), collapse = "; "), call. = FALSE)
  lv_fit_phone(m$lens[1], m$focus, s / m$k)
}

lv_fit_phone <- function(lens, focus, s) {
  n <- length(s); cvt <- max(0.14, stats::sd(log(s)) * sqrt(1 + 1 / n)); b <- NA_real_; cv <- NA_real_; r <- c(NA_real_, NA_real_)
  if (all(is.finite(focus)) && all(focus > 0)) { b <- stats::median(s / focus); e <- log(s / (b * focus)); cv <- max(0.10, sqrt(sum(e^2) / max(1, n - 1)) * sqrt(1 + 1 / n)); r <- c(0.85 * min(focus), 1.15 * max(focus)) }
  structure(list(lens = lens, a = 0, b = b, range = r, cv = cv, typical = exp(mean(log(s))), cv_typical = cvt, n = n), class = "larva_phone")
}

#' @export
print.larva_phone <- function(x, ...) {
  cat(sprintf("Phone calibration: %s, %d photograph(s)\n", if (is.na(x$lens)) "unknown lens" else x$lens, x$n))
  if (is.na(x$b)) cat(sprintf("No focus data. Typical distance: %.1f px/mm (CV %.0f%%)\n", x$typical, 100 * x$cv_typical)) else cat(sprintf("px/mm = %.4f x focus position, from %.0f to %.0f (CV %.0f%%)\n", x$b, x$range[1], x$range[2], 100 * x$cv))
  invisible(x)
}
