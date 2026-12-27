capsule <- function(len, r, n = 260) { x <- row(matrix(0, n, n)); y <- col(x); cx <- pmin(pmax(x, 40 + r), 40 + len - r); sqrt((x - cx)^2 + (y - n / 2)^2) <= r }
arc <- function(R, r, a, n = 320) { x <- row(matrix(0, n, n)) - n / 2; y <- col(matrix(0, n, n)) - n / 2; th <- atan2(y, x)
  e <- cbind(R * cos(c(-a, a)), R * sin(c(-a, a))); d <- pmin(sqrt((x - e[1, 1])^2 + (y - e[1, 2])^2), sqrt((x - e[2, 1])^2 + (y - e[2, 2])^2))
  ifelse(abs(th) <= a, abs(sqrt(x^2 + y^2) - R), d) <= r }

test_that("midline recovers the length of straight bodies", {
  for (L in c(60, 120, 180)) { m <- LepiVisionR:::lv_midline(capsule(L, 9)); expect_lt(abs(m$length - L) / L, 0.05); expect_lt(abs(m$width - 18), 3) }
})
test_that("midline follows curvature where the chord does not", {
  R <- 80; a <- 1.6; r <- 9; m <- LepiVisionR:::lv_midline(arc(R, r, a)); true <- 2 * a * R + 2 * r
  expect_lt(abs(m$length - true) / true, 0.06); expect_lt(m$chord, 0.75 * true)
})
test_that("size schemes keep their origin", {
  expect_equal(size_scheme("embrapa")$limits, 15); expect_equal(size_scheme("grdc")$labels, c("small", "medium", "large"))
  expect_equal(size_scheme(c(5, 9))$origin, "user"); expect_error(size_scheme(c(9, 5))); expect_error(size_scheme(-1))
})
test_that("classes near a limit are undetermined", {
  k <- LepiVisionR:::lv_classify(c(5, 15.1, 30, NA), rep(1, 4), size_scheme("embrapa"))
  expect_equal(k$size_class, c("small", "undetermined", "large", "not calibrated"))
})
test_that("calibration propagates height and uncertainty", {
  a <- calibrate_image(c(0, 0, 100, 0), 10); expect_equal(a$px_per_mm, 10)
  b <- calibrate_image(c(0, 0, 2000, 0), 200, 7, height_mm = 100, height_sd_mm = 20, focal_px = 3270)
  expect_equal(b$px_per_mm, 3270 / (3270 / 10 - 100)); expect_gt(b$cv, 0.08)
  expect_error(calibrate_image(c(0, 0, 100, 0), 10, height_mm = 50)); expect_error(calibrate_image(c(1, 2, 3), 10))
})
test_that("the full workflow runs on the example image", {
  f <- system.file("extdata", "example_larvae.png", package = "LepiVisionR"); r <- analyze_larvae(f, calibration = 10, quiet = TRUE)
  tr <- utils::read.csv(system.file("extdata", "example_truth.csv", package = "LepiVisionR"))
  expect_equal(nrow(r$results), nrow(tr)); o <- order(r$results$x0); e <- r$results$length_mm[o] / tr$length_mm[order(tr$x0)] - 1
  expect_lt(max(abs(e)), 0.1); expect_true(all(r$results$length_mm_low < r$results$length_mm))
  p <- analyze_larvae(f, quiet = TRUE); expect_true(all(is.na(p$results$length_mm))); expect_true(all(p$results$size_class == "not calibrated"))
  b <- data.frame(image = basename(f), r$results[1, c("x0", "y0", "x1", "y1")]); m <- analyze_larvae(f, 10, boxes = b, quiet = TRUE)
  expect_equal(nrow(m$results), 1); expect_equal(m$results$source, "manual"); expect_equal(m$results$length_px, r$results$length_px[1])
  d <- file.path(tempdir(), "out"); fs <- export_results(r, d); expect_true(all(file.exists(fs))); unlink(d, recursive = TRUE)
})
test_that("empty scenes and bad input are handled", {
  g <- tempfile(fileext = ".png"); a <- array(rep(c(.35, .55, .2), each = 200 * 150), c(150, 200, 3)); grDevices::png(g, 200, 150); graphics::par(mar = c(0, 0, 0, 0)); graphics::plot.new(); graphics::rasterImage(a, -1, -1, 2, 2); grDevices::dev.off()
  r <- analyze_larvae(g, quiet = TRUE); expect_equal(nrow(r$results), 0); expect_output(print(r), "not proof"); expect_error(analyze_larvae("nope.jpg", quiet = TRUE), "not found")
  expect_error(analyze_larvae(g, calibration = -2, quiet = TRUE))
})
