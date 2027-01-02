# Scale estimated from the camera, without a reference in the photograph

Phones write in the file the position of the lens when it focused. The
closer the leaf, the farther the lens moves, so this position gives the
distance and, with it, the number of pixels per millimetre. The relation
is particular to each lens. The package ships the one of the rear camera
of the iPhone 8, measured in the study. For another phone, use
[`calibrate_phone()`](https://wilhanvalasco.github.io/LepiVisionR/reference/calibrate_phone.md)
once.

## Usage

``` r
photo_scale(images, phone = NULL)
```

## Arguments

- images:

  Paths to the original files (JPEG or HEIC).

- phone:

  Result of
  [`calibrate_phone()`](https://wilhanvalasco.github.io/LepiVisionR/reference/calibrate_phone.md),
  or `NULL` for the lenses that ship with the package.

## Value

A data frame with one row per image: `image`, `lens`, `focus_position`,
`px_per_mm`, `cv`, `source` (`"focus"`, `"typical distance"` or
`"none"`) and `reason`.

## Details

The estimate fails, and `NA` is returned with the reason, when the
picture lost its camera data (as happens in messaging apps), was
cropped, or was focused outside the calibrated range, a sign that the
focus was not on the caterpillar.

On the study photographs, with each series left out, the scale differed
from the one obtained with the pot by 4.5% on average, and length in
millimetres by 6.3%. The interval reported (`cv` of 10%) also covers the
uncertainty of the pot itself. A ruler beside the caterpillar is still
more accurate.

## See also

[`analyze_larvae()`](https://wilhanvalasco.github.io/LepiVisionR/reference/analyze_larvae.md),
which accepts `calibration = "photo"`.

## Examples

``` r
f <- system.file("extdata", "photos", "1_easy.jpg", package = "lepiVisionR")
photo_scale(f) # the examples were stripped of camera data
#>        image lens focus_position px_per_mm cv source                    reason
#> 1 1_easy.jpg <NA>             NA        NA NA   none no focus data in the file
```
