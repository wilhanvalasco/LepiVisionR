# Learn the scale of a phone from a few photographs with a ruler

Photograph a ruler with the same camera, at two or more distances
similar to the ones used in the field, and measure its scale with
[`calibrate_image()`](https://wilhanvalasco.github.io/LepiVisionR/reference/calibrate_image.md).
The result gives the scale of later photographs, with no ruler, in
[`photo_scale()`](https://wilhanvalasco.github.io/LepiVisionR/reference/photo_scale.md)
and
[`analyze_larvae()`](https://wilhanvalasco.github.io/LepiVisionR/reference/analyze_larvae.md).

## Usage

``` r
calibrate_phone(images, px_per_mm)
```

## Arguments

- images:

  Paths to the photographs with a ruler.

- px_per_mm:

  Pixels per millimetre in each one, as numbers or as a list of results
  of
  [`calibrate_image()`](https://wilhanvalasco.github.io/LepiVisionR/reference/calibrate_image.md).

## Value

An object of class `larva_phone`. Save it with
[`saveRDS()`](https://rdrr.io/r/base/readRDS.html).

## Details

With focus data in the files, scale is taken as proportional to the
focus position. Without them, the typical distance is used, which only
works if the photographs are always taken in the same way.

## Examples

``` r
if (FALSE) { # \dontrun{
ruler <- c("ruler_near.jpg", "ruler_far.jpg", "ruler_mid.jpg")
phone <- calibrate_phone(ruler, c(24.1, 14.8, 18.9))
analyze_larvae("field_photos/", calibration = phone)
} # }
```
