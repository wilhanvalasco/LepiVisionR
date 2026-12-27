# Detect, segment, measure and size-classify caterpillars

Finds caterpillars on plant photographs, outlines each one, measures the
body along its curved midline and assigns a size class. Pass several
paths, or a folder, to process a batch.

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
  per image when the camera distance changes.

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

  Detection model; `NULL` uses the one shipped with the package.

- quiet:

  Suppress progress messages.

## Value

An object of class `larva_analysis`: a list with `results` (one row per
caterpillar), `images`, `shapes` (contours and midlines), `scheme` and
`settings`.

## Examples

``` r
f <- system.file("extdata", "example_larvae.png", package = "LepiVisionR")
res <- analyze_larvae(f, calibration = 10, quiet = TRUE)
res$results[, c("larva_id", "length_mm", "size_class")]
#>             larva_id length_mm size_class
#> 1 example_larvae_L01     12.95     medium
#> 2 example_larvae_L02     29.85      large
#> 3 example_larvae_L03      6.25      small
```
