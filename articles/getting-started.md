# Getting started

## Measure a photograph

The package ships a synthetic image with bodies of known size, so every
line below can be run as it is.

``` r

library(LepiVisionR)
photo <- system.file("extdata", "example_larvae.jpg", package = "LepiVisionR")
res <- analyze_larvae(photo, calibration = 10, quiet = TRUE)
res
#> 3 caterpillar(s) in 1 image(s)
#>            larva_id score length_px length_mm size_class quality
#>  example_larvae_L01 0.705     299.1     29.91      large      ok
#>  example_larvae_L02 0.582      62.2      6.22      small      ok
#>  example_larvae_L03 0.418     129.7     12.97     medium      ok
#> Size classes: GRDC GrowNotes, Helicoverpa size categories (small up to 7 mm; medium 8-23 mm; large 24 mm or more) 
#> Areas without a detection are not proof of absence.
plot(res)
```

![](getting-started_files/figure-html/unnamed-chunk-1-1.png)

Length follows the curved midline of the body, not the straight distance
between its ends.

## Set the scale

Without a scale, lengths stay in pixels. Mark two points on an object of
known size placed **beside the caterpillar**, at the same height:

``` r

calibrate_image(c(100, 100, 600, 100), length_mm = 50)
#> Calibration: 10.00 px/mm (CV 0.4%)
```

An object below the leaf, such as the pot rim, makes the caterpillar
look too big. Give the height difference to correct it:

``` r

calibrate_image(c(0, 0, 2000, 0), length_mm = 200, length_sd_mm = 7,
                height_mm = 90, height_sd_mm = 20, focal_px = 3270)
#> Calibration: 13.80 px/mm (CV 9.7%)
```

## Choose the size classes

``` r

size_scheme("embrapa")$source
#> [1] "Embrapa Soja, MIP-Soja (small: up to 1.5 cm; large: above 1.5 cm)"
size_scheme("grdc")$source
#> [1] "GRDC GrowNotes, Helicoverpa size categories (small up to 7 mm; medium 8-23 mm; large 24 mm or more)"
size_scheme(c(10, 20))$source
#> [1] "User-defined limits, not from the literature"
```

A length too close to a limit is reported as `undetermined`.

## Correct the result

Pass your own boxes to measure regions that were missed, or leave out
false ones. In the application
([`run_app()`](https://wilhanvalasco.github.io/LepiVisionR/reference/run_app.md))
you do this with the mouse.

``` r

b <- data.frame(image = basename(photo), res$results[1, c("x0", "y0", "x1", "y1")])
analyze_larvae(photo, calibration = 10, boxes = b, quiet = TRUE)$results$length_mm
#> [1] 29.91
```

## Many photographs

``` r

res <- analyze_larvae("my_photos/", calibration = 10)
export_results(res, "results/")
```

The package ships six synthetic photographs. Two of them are used here:

``` r

f <- system.file("extdata", "batch", c("plant_02.jpg", "plant_04.jpg"), package = "LepiVisionR")
batch <- analyze_larvae(f, calibration = 10, quiet = TRUE)
plot(batch, "sizes")
```

![](getting-started_files/figure-html/unnamed-chunk-6-1.png)

## Limits

- Automatic detection was developed on 60 photographs of potted soybean,
  one camera and one morning. Review every image.
- A region without a detection is not proof that there is no
  caterpillar.
- Size is not an instar estimate, a species identification or a control
  recommendation.
