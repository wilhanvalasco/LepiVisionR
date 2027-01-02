photo <- function(k) list.files(system.file("extdata", "photos", package = "lepiVisionR"), paste0("^", k, "_.*jpg$"), full.names = TRUE)
ns <- asNamespace("lepiVisionR")

test_that("the network layers do what they should", {
  o <- list(w = matrix(c(1, 0, 0, 2), 2), b = c(1, -1)); r <- ns$lv_pw(list(x = matrix(1:6, 2), w = 3L, h = 1L), o)$x
  expect_equal(r, matrix(c(2, 3, 4, 7, 6, 11), 2)); expect_equal(ns$lv_relu6(c(-1, 0, 3, 6, 9)), c(0, 0, 3, 6, 6))
  u <- ns$lv_up(list(x = matrix(1:4, 1), w = 2L, h = 2L)); expect_equal(u$w, 4L); expect_equal(as.vector(u$x), c(1, 1, 2, 2, 1, 1, 2, 2, 3, 3, 4, 4, 3, 3, 4, 4))
  m <- ns$lv_model(); expect_equal(m$type, "network"); p <- ns$lv_probability(m$net, array(120, c(64, 96, 3))); expect_equal(dim(p), c(32L, 48L)); expect_true(all(p >= 0 & p <= 1))
})
test_that("the network finds and measures the caterpillar of a small image", {
  r <- analyze_larvae(system.file("extdata", "leaf.jpg", package = "lepiVisionR"), calibration = 2.09, quiet = TRUE); expect_equal(nrow(r$results), 1)
  # the same caterpillar measures 33.1 mm in the full photograph
  expect_equal(r$results$quality, "ok"); expect_lt(abs(r$results$length_mm / 33.1 - 1), 0.05)
})
test_that("the network finds and measures the caterpillar of the easy photograph", {
  skip_on_cran()
  f <- photo(1); r <- analyze_larvae(f, calibration = 9, quiet = TRUE); expect_gte(nrow(r$results), 1)
  # reference traced on the enlarged photograph: 307 px
  b <- r$results[which.max(r$results$score), ]; expect_equal(b$quality, "ok"); expect_lt(abs(b$length_px / 307 - 1), 0.08); expect_true(b$score > 0.5 && b$score <= 1)
  s <- r$shapes[[b$larva_id]]; expect_true(all(c("contour", "midline") %in% names(s))); expect_true(min(s$contour[, 1]) >= b$x0 - 40, max(s$contour[, 1]) <= b$x1 + 40)
  # the forest of version 0.2.0 stays available for comparison
  expect_equal(ns$lv_model("forest")$type, "forest"); expect_error(ns$lv_model(list(a = 1)), "Invalid")
})
test_that("a failed photograph does not stop the batch and can be processed again", {
  d <- file.path(tempdir(), "mix"); unlink(d, recursive = TRUE); dir.create(d); s <- test_path("synthetic", "batch", c("plant_01.jpg", "plant_02.jpg"))
  file.copy(s, d); writeLines("not a picture", file.path(d, "bad.jpg")); expect_message(r <- analyze_larvae(d, calibration = 10, model = "forest"), "not analysed")
  expect_equal(r$images$image, c("bad.jpg", "plant_01.jpg", "plant_02.jpg")); expect_equal(r$images$status, c("failed", "ok", "ok")); expect_true(nzchar(r$images$message[1]))
  file.copy(s[1], file.path(d, "bad.jpg"), overwrite = TRUE); z <- reprocess_larvae(r, calibration = 10, model = "forest", quiet = TRUE); expect_equal(z$images$status, rep("ok", 3)); expect_equal(z$images$image, r$images$image)
  expect_equal(z$results$length_px[z$results$image == "bad.jpg"], z$results$length_px[z$results$image == "plant_01.jpg"]); expect_equal(sum(z$results$image != "bad.jpg"), nrow(r$results)); expect_true(all(z$results$larva_id %in% names(z$shapes)))
  expect_error(reprocess_larvae(r, "other.jpg"), "not in this analysis"); expect_error(reprocess_larvae(1)); expect_identical(reprocess_larvae(z), z)
  fs <- export_results(r, file.path(d, "out"), c("csv", "images", "pdf", "report"), "pt"); expect_true(all(file.exists(fs))); expect_equal(rawToChar(readBin(file.path(d, "out", "report.pdf"), "raw", 4)), "%PDF"); unlink(d, recursive = TRUE)
})
