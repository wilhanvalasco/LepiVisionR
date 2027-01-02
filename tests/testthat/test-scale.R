meta <- test_path("synthetic", "meta1695.jpg")

test_that("focus position gives the scale of a calibrated lens", {
  z <- photo_scale(meta)
  expect_equal(z$focus_position, 77); expect_equal(z$source, "focus")
  expect_equal(z$px_per_mm, (2.034 + 0.2043 * 77) * 403 / 4032, tolerance = 1e-6)
})

test_that("missing data, cropping and unusual focus give no scale", {
  plain <- file.path(tempdir(), "plain.jpg"); magick::image_write(magick::image_strip(magick::image_read(meta)), plain, format = "jpeg")
  z <- photo_scale(plain); expect_true(is.na(z$px_per_mm)); expect_match(z$reason, "no focus data")
  z <- photo_scale(test_path("synthetic", "crop1695.jpg")); expect_true(is.na(z$px_per_mm)); expect_match(z$reason, "cropped")
  expect_error(photo_scale("nothing.jpg"), "not found"); expect_error(photo_scale(meta, phone = 3), "calibrate_phone")
})

test_that("a phone is learned from photographs with a ruler", {
  p <- calibrate_phone(c(meta, meta), c(1.8, 1.8)); expect_s3_class(p, "larva_phone")
  expect_equal(photo_scale(meta, p)$px_per_mm, 1.8, tolerance = 1e-6); expect_output(print(p), "focus position")
  expect_error(calibrate_phone(meta, 1.8), "at least two"); expect_error(calibrate_phone(c(meta, meta), c(1, -1)), "positive")
  q <- lepiVisionR:::lv_fit_phone("other lens", c(60, 80), c(14, 18)); expect_true(is.na(photo_scale(meta, q)$px_per_mm))
  r <- lepiVisionR:::lv_fit_phone("iPhone 8 back camera 3.99mm f/1.8", c(100, 110), c(20, 22)); z <- photo_scale(meta, r); expect_equal(z$source, "typical distance"); expect_gte(z$cv, 0.14)
})

test_that("analysis uses the photo scale and records where it came from", {
  b <- data.frame(image = "meta1695.jpg", x0 = 50, y0 = 50, x1 = 150, y1 = 100)
  r <- analyze_larvae(meta, calibration = "photo", boxes = b, quiet = TRUE)
  expect_equal(r$images$scale_source, "focus"); expect_equal(r$images$scale_cv, 0.1)
  r2 <- reprocess_larvae(r, "meta1695.jpg", quiet = TRUE); expect_equal(r2$images$px_per_mm, r$images$px_per_mm); expect_equal(r2$images$scale_cv, 0.1)
  expect_equal(analyze_larvae(meta, boxes = b, quiet = TRUE)$images$scale_source, "none")
  expect_error(analyze_larvae(meta, calibration = "auto", boxes = b, quiet = TRUE), "calibrate_phone")
})
