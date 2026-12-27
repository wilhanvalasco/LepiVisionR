# Metric calibration from a reference of known size

Metric calibration from a reference of known size

## Usage

``` r
calibrate_image(
  points,
  length_mm,
  length_sd_mm = 0,
  height_mm = 0,
  height_sd_mm = 0,
  focal_px = NULL
)
```

## Arguments

- points:

  Two points on the reference: a 2 x 2 matrix (or vector
  `x1, y1, x2, y2`) in image pixels. Repeat measurements can be given as
  a list; their spread enters the uncertainty.

- length_mm:

  Real distance between the points, in millimetres.

- length_sd_mm:

  Uncertainty of that distance.

- height_mm:

  Height of the caterpillar above the reference (positive when it is
  closer to the camera). Objects closer to the camera look larger, so
  ignoring this overestimates length.

- height_sd_mm:

  Uncertainty of the height.

- focal_px:

  Focal length in pixels, needed when `height_mm` is not zero.

## Value

An object of class `larva_calibration` with `px_per_mm` and its
coefficient of variation `cv`.

## Examples

``` r
calibrate_image(c(100, 100, 600, 100), length_mm = 50)
#> Calibration: 10.00 px/mm (CV 0.4%)
# pot rim 200 mm wide, leaf 90 mm above it, phone camera
calibrate_image(c(0, 0, 2000, 0), 200, 7, height_mm = 90, height_sd_mm = 20, focal_px = 3270)
#> Calibration: 13.80 px/mm (CV 9.7%)
```
