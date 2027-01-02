# Detect, segment, measure and size-classify caterpillars

Finds caterpillars on plant photographs, outlines each one, measures the
body along its curved midline and assigns a size class. Pass several
paths, or a folder, to process a batch. In a batch, an image that cannot
be read does not stop the others: its message is kept in
`images$message`, and
[`reprocess_larvae()`](https://wilhanvalasco.github.io/LepiVisionR/reference/reprocess_larvae.md)
tries it again.

## Usage

``` r
analyze_larvae(
  images,
  calibration = NULL,
  scheme = "grdc",
  threshold = NULL,
  boxes = NULL,
  min_probability = 0.8,
  model = NULL,
  cores = 1,
  quiet = FALSE
)
```

## Arguments

- images:

  Paths to image files, or one folder.

- calibration:

  `NULL` (lengths in pixels only), a number (pixels per millimetre at
  the plane of the caterpillar) or the result of
  [`calibrate_image()`](https://wilhanvalasco.github.io/LepiVisionR/reference/calibrate_image.md).
  One calibration is used for all images; pass a list with one element
  per image when the camera distance changes. For photographs without
  any reference, `"photo"` estimates the scale from the focus of the
  camera, and the result of
  [`calibrate_phone()`](https://wilhanvalasco.github.io/LepiVisionR/reference/calibrate_phone.md)
  does the same for your phone (see
  [`photo_scale()`](https://wilhanvalasco.github.io/LepiVisionR/reference/photo_scale.md)).

- scheme:

  Size classes, see
  [`size_scheme()`](https://wilhanvalasco.github.io/LepiVisionR/reference/size_scheme.md).

- threshold:

  Minimum detection score. `NULL` uses the value stored in the model.

- boxes:

  Optional data frame with columns `image`, `x0`, `y0`, `x1`, `y1`
  (pixels). When given, detection is skipped and these regions are
  measured. This is how manual corrections are applied.

- min_probability:

  Size classes less probable than this are reported as `"undetermined"`.

- model:

  Detection model. `NULL` uses the convolutional network shipped with
  the package; `"forest"` uses the random forest of version 0.2.0, kept
  for comparison.

- cores:

  Processor cores for the network (Linux and macOS). The result does not
  change, only the time.

- quiet:

  Suppress progress messages.

## Value

An object of class `larva_analysis`: a list with `results` (one row per
caterpillar), `images`, `shapes` (contours and midlines), `scheme` and
`settings`.

## Examples

``` r
f <- system.file("extdata", "photos", "1_easy.jpg", package = "LepiVisionR")
res <- analyze_larvae(f, calibration = 10, quiet = TRUE)
res$results[, c("larva_id", "length_mm", "size_class")]
#>     larva_id length_mm size_class
#> 1 1_easy_L01     29.81      large
```
