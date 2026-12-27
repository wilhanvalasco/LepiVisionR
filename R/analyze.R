lv_model <- function(model = NULL) {
  if (is.null(model)) return(lv_default_model)
  if (is.character(model)) model <- readRDS(model)
  if (!is.list(model) || !all(c("trees", "threshold", "side") %in% names(model)))
    stop("Invalid detection model.", call. = FALSE)
  model
}

#' Detect, segment, measure and size-classify caterpillars
#'
#' Finds caterpillars on plant photographs, outlines each one, measures the
#' body along its curved midline and assigns a size class. Pass several paths,
#' or a folder, to process a batch.
#'
#' @param images Paths to image files, or one folder.
#' @param calibration `NULL` (lengths in pixels only), a number (pixels per
#'   millimetre at the plane of the caterpillar) or the result of
#'   [calibrate_image()]. One calibration is used for all images; pass a list
#'   with one element per image when the camera distance changes.
#' @param scheme Size classes, see [size_scheme()].
#' @param threshold Minimum detection score. `NULL` uses the value stored in
#'   the model.
#' @param boxes Optional data frame with columns `image`, `x0`, `y0`, `x1`,
#'   `y1` (pixels). When given, detection is skipped and these regions are
#'   measured. This is how manual corrections are applied.
#' @param min_probability Size classes less probable than this are reported as
#'   `"undetermined"`.
#' @param model Detection model; `NULL` uses the one shipped with the package.
#' @param quiet Suppress progress messages.
#' @return An object of class `larva_analysis`: a list with `results` (one row
#'   per caterpillar), `images`, `shapes` (contours and midlines), `scheme` and
#'   `settings`.
#' @examples
#' f <- system.file("extdata", "example_larvae.jpg", package = "LepiVisionR")
#' res <- analyze_larvae(f, calibration = 10, quiet = TRUE)
#' res$results[, c("larva_id", "length_mm", "size_class")]
#' @export
analyze_larvae <- function(images, calibration = NULL, scheme = "grdc", threshold = NULL, boxes = NULL,
                           min_probability = 0.8, model = NULL, quiet = FALSE) {
  if (length(images) == 1 && dir.exists(images))
    images <- list.files(images, "\\.(jpe?g|png|tiff?|heic|webp)$", full.names = TRUE, ignore.case = TRUE)
  if (!length(images)) stop("No images found.", call. = FALSE)
  model <- lv_model(model); if (is.null(threshold)) threshold <- model$threshold
  if (!inherits(scheme, "larva_scheme")) scheme <- size_scheme(scheme)
  cal <- lv_calibrations(calibration, length(images))
  res <- list(); shapes <- list(); info <- list()
  for (i in seq_along(images)) {
    f <- images[i]; if (!quiet) message(sprintf("[%d/%d] %s", i, length(images), basename(f)))
    t0 <- proc.time()[[3]]; x <- lv_read(f); W <- dim(x)[1]; H <- dim(x)[2]
    if (is.null(boxes)) {
      s <- min(1, model$side / max(W, H)); d <- lv_detect(lv_resize(x, s), model, threshold)
      if (nrow(d)) { d[, 1:4] <- d[, 1:4] / s; d$x0 <- d$x0 - .5 / s; d$y0 <- d$y0 - .5 / s; d$x1 <- d$x1 + .5 / s; d$y1 <- d$y1 + .5 / s }
      src <- "automatic"
    } else {
      b <- boxes[basename(as.character(boxes$image)) == basename(f), , drop = FALSE]
      d <- data.frame(x0 = b$x0, y0 = b$y0, x1 = b$x1, y1 = b$y1, score = rep(NA_real_, nrow(b))); src <- "manual"
    }
    info[[i]] <- data.frame(image = basename(f), path = f, width = W, height = H, n_larvae = nrow(d),
                            px_per_mm = cal[[i]]$px_per_mm, seconds = NA_real_)
    for (j in seq_len(nrow(d))) {
      bx <- c(max(1, floor(d$x0[j])), max(1, floor(d$y0[j])), min(W, ceiling(d$x1[j])), min(H, ceiling(d$y1[j])))
      id <- sprintf("%s_L%02d", tools::file_path_sans_ext(basename(f)), j)
      sg <- lv_segment(x, bx); ml <- if (!is.null(sg)) lv_midline(sg$mask)
      row <- data.frame(larva_id = id, image = basename(f), source = src, score = round(d$score[j], 3),
                        x0 = bx[1], y0 = bx[2], x1 = bx[3], y1 = bx[4], length_px = NA_real_, width_px = NA_real_,
                        chord_px = NA_real_, area_px = NA_real_, quality = "not measured", stringsAsFactors = FALSE)
      if (!is.null(ml)) {
        z <- sg$scale; row$length_px <- ml$length / z; row$width_px <- ml$width / z; row$chord_px <- ml$chord / z
        row$area_px <- sum(sg$mask) / z^2; row$quality <- lv_quality(row, sg, ml)
        g <- function(q) cbind(x = (q[, 1] - .5) / z + sg$origin[1] - .5, y = (q[, 2] - .5) / z + sg$origin[2] - .5)
        shapes[[id]] <- list(contour = g(lv_contour(sg$mask)), midline = g(ml$line[seq(1, 200, 5), ]))
      }
      row$px_per_mm <- cal[[i]]$px_per_mm; row$scale_cv <- cal[[i]]$cv; res[[length(res) + 1]] <- row
    }
    info[[i]]$seconds <- round(proc.time()[[3]] - t0, 2)
  }
  out <- if (length(res)) do.call(rbind, res) else lv_empty()
  out <- lv_finish(out, scheme, min_probability)
  structure(list(results = out, images = do.call(rbind, info), shapes = shapes, scheme = scheme,
                 settings = list(threshold = threshold, min_probability = min_probability, model = model$version,
                                 package = as.character(utils::packageVersion("LepiVisionR")), date = format(Sys.time(), "%Y-%m-%d %H:%M:%S"))),
            class = "larva_analysis")
}

lv_detect <- function(x, model, threshold) {
  cd <- lv_candidates(x); e <- data.frame(x0 = numeric(), y0 = numeric(), x1 = numeric(), y1 = numeric(), score = numeric())
  if (is.null(cd)) return(e)
  p <- lv_predict(model, cd$features); k <- which(p >= threshold); if (!length(k)) return(e)
  k <- k[lv_nms(cd$box[k, , drop = FALSE], p[k])]
  data.frame(cd$box[k, , drop = FALSE], score = p[k], row.names = NULL)
}

lv_empty <- function() data.frame(larva_id = character(), image = character(), source = character(), score = numeric(),
  x0 = numeric(), y0 = numeric(), x1 = numeric(), y1 = numeric(), length_px = numeric(), width_px = numeric(),
  chord_px = numeric(), area_px = numeric(), quality = character(), px_per_mm = numeric(), scale_cv = numeric(), stringsAsFactors = FALSE)

# a ribbon of length l and width w has area close to l * w; large departures flag bad outlines or touching bodies
lv_quality <- function(row, sg, ml) {
  r <- row$area_px / (row$length_px * row$width_px)
  if (sg$touches) "check: outline reaches the box"
  else if (row$length_px / row$width_px < 2.2) "check: body curled on itself or poor outline"
  else if (r > 1.35 || r < 0.6) "check: irregular outline"
  else if (row$width_px < 6) "check: too few pixels"
  else "ok"
}

lv_finish <- function(d, scheme, min_probability) {
  n <- nrow(d); mm <- d$length_px / d$px_per_mm; ok <- d$quality == "ok"
  # measurement error: 3% of length plus 2 px at the body ends
  cv <- ifelse(is.na(d$scale_cv), 0, d$scale_cv); se <- mm * sqrt(cv^2 + (0.03 + 2 / pmax(d$length_px, 1))^2)
  d$length_mm <- round(mm, 2); d$length_mm_low <- round(pmax(0, mm - 1.96 * se), 2); d$length_mm_high <- round(mm + 1.96 * se, 2)
  d$width_mm <- round(d$width_px / d$px_per_mm, 2)
  cl <- if (n) lv_classify(mm, se, scheme, min_probability) else data.frame(size_class = character(), class_probability = numeric())
  cl$size_class[!ok] <- "check outline"; cl$size_class[ok & is.na(mm)] <- "not calibrated"; cl$class_probability[!ok] <- NA
  for (v in c("length_px", "width_px", "chord_px", "area_px")) d[[v]] <- round(d[[v]], 1)
  cbind(d, cl, class_source = rep(scheme$source, n))
}

lv_calibrations <- function(cal, n) {
  one <- function(k) {
    if (is.null(k) || (length(k) == 1 && is.atomic(k) && is.na(k))) return(list(px_per_mm = NA_real_, cv = NA_real_))
    if (inherits(k, "larva_calibration")) return(list(px_per_mm = k$px_per_mm, cv = k$cv))
    if (is.numeric(k) && length(k) == 1 && k > 0) return(list(px_per_mm = k, cv = 0))
    stop("`calibration` must be a positive number (px per mm) or come from calibrate_image().", call. = FALSE)
  }
  if (is.list(cal) && !inherits(cal, "larva_calibration")) {
    if (length(cal) != n) stop("Give one calibration per image.", call. = FALSE)
    return(lapply(cal, one))
  }
  rep(list(one(cal)), n)
}

#' Metric calibration from a reference of known size
#'
#' @param points Two points on the reference: a 2 x 2 matrix (or vector
#'   `x1, y1, x2, y2`) in image pixels. Repeat measurements can be given as a
#'   list; their spread enters the uncertainty.
#' @param length_mm Real distance between the points, in millimetres.
#' @param length_sd_mm Uncertainty of that distance.
#' @param height_mm Height of the caterpillar above the reference (positive
#'   when it is closer to the camera). Objects closer to the camera look
#'   larger, so ignoring this overestimates length.
#' @param height_sd_mm Uncertainty of the height.
#' @param focal_px Focal length in pixels, needed when `height_mm` is not zero.
#' @return An object of class `larva_calibration` with `px_per_mm` and its
#'   coefficient of variation `cv`.
#' @examples
#' calibrate_image(c(100, 100, 600, 100), length_mm = 50)
#' # pot rim 200 mm wide, leaf 90 mm above it, phone camera
#' calibrate_image(c(0, 0, 2000, 0), 200, 7, height_mm = 90, height_sd_mm = 20, focal_px = 3270)
#' @export
calibrate_image <- function(points, length_mm, length_sd_mm = 0, height_mm = 0, height_sd_mm = 0, focal_px = NULL) {
  if (!is.list(points)) points <- list(points)
  px <- vapply(points, function(p) { p <- as.numeric(if (is.matrix(p)) t(p) else p)
    if (length(p) != 4 || anyNA(p)) stop("Each reference needs two points (x1, y1, x2, y2).", call. = FALSE)
    sqrt((p[1] - p[3])^2 + (p[2] - p[4])^2) }, 0)
  if (any(px <= 0) || !is.numeric(length_mm) || length_mm <= 0) stop("Reference length must be positive.", call. = FALSE)
  s <- mean(px) / length_mm; v <- (length_sd_mm / length_mm)^2 + if (length(px) > 1) (stats::sd(px) / mean(px))^2 else (2 / mean(px))^2
  if (height_mm != 0 || height_sd_mm != 0) {
    if (is.null(focal_px)) stop("`focal_px` is needed to correct for height.", call. = FALSE)
    z <- focal_px / s; if (height_mm >= z) stop("`height_mm` puts the caterpillar behind the camera.", call. = FALSE)
    v <- v * (z / (z - height_mm))^2 + (height_sd_mm / (z - height_mm))^2; s <- focal_px / (z - height_mm)
  }
  structure(list(px_per_mm = s, cv = sqrt(v), length_mm = length_mm, height_mm = height_mm), class = "larva_calibration")
}

#' @export
print.larva_calibration <- function(x, ...) {
  cat(sprintf("Calibration: %.2f px/mm (CV %.1f%%)\n", x$px_per_mm, 100 * x$cv)); invisible(x)
}
#' @export
print.larva_analysis <- function(x, ...) {
  r <- x$results; cat(sprintf("%d caterpillar(s) in %d image(s)\n", nrow(r), nrow(x$images)))
  if (nrow(r)) { v <- c("larva_id", "score", "length_px", "length_mm", "size_class", "quality"); print(utils::head(r[, v], 12), row.names = FALSE)
    cat("Size classes:", x$scheme$source, "\n") }
  cat("Areas without a detection are not proof of absence.\n"); invisible(x)
}
#' @export
as.data.frame.larva_analysis <- function(x, ...) x$results
