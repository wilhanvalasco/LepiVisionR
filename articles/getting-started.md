# Getting started

## Measure one photograph

The package ships six real photographs from the study, from easy to very
difficult. Every line below can be run.

``` r

library(LepiVisionR)
photos <- system.file("extdata", "photos", package = "LepiVisionR")
scale <- read.csv(file.path(photos, "scale.csv"))
res <- analyze_larvae(file.path(photos, "1_easy.jpg"), calibration = scale$px_per_mm[1], quiet = TRUE)
res
#> 1 caterpillar(s) in 1 image(s)
#>    larva_id score length_px length_mm size_class quality
#>  1_easy_L01 0.973     298.1     33.12      large      ok
#> Size classes: GRDC GrowNotes, Helicoverpa size categories (small up to 7 mm; medium 8-23 mm; large 24 mm or more) 
#> Areas without a detection are not proof of absence.
plot(res)
```

![](getting-started_files/figure-html/unnamed-chunk-1-1.png)

Length follows the midline of the body, not the straight line between
its ends. `score` is the estimated probability that the mark is a
caterpillar.

## Set the scale

Without a scale the result is in pixels. Mark two points on an object of
known size **beside the caterpillar**, at the same height:

``` r

calibrate_image(c(100, 100, 600, 100), length_mm = 50)
#> Calibration: 10.00 px/mm (CV 0.4%)
```

An object below the leaf, such as the pot rim, makes the caterpillar
look larger than it is. Give the height difference to correct it:

``` r

calibrate_image(c(0, 0, 2000, 0), length_mm = 200, length_sd_mm = 7,
                height_mm = 90, height_sd_mm = 20, focal_px = 3270)
#> Calibration: 13.80 px/mm (CV 9.7%)
```

### Photographs without any reference

When the photograph has no pot, ruler or known object, use the camera
itself. The phone writes in the file where the lens stopped to focus,
which depends on the distance to the leaf:

``` r

res <- analyze_larvae("field_photos/", calibration = "photo")
photo_scale("field_photos/IMG_0001.HEIC")   # scale of one photograph, or the reason for having none
```

The rear camera of the iPhone 8 is built in. For another phone,
photograph a ruler at two or more distances, once:

``` r

phone <- calibrate_phone(c("ruler_near.jpg", "ruler_far.jpg"), c(24.1, 14.8))
saveRDS(phone, "my_phone.rds")
res <- analyze_larvae("field_photos/", calibration = phone)
```

In 52 caterpillars of the study, with each series left out, length in
millimetres differed by 6.3% on average from the one obtained with the
pot (largest difference, 41%). Three conditions apply. The file must be
the original one, since messaging apps remove the camera data. It cannot
be cropped. And the focus must be on the caterpillar, so touch it on the
screen before taking the photograph. A ruler beside the caterpillar is
still more accurate.

## Size classes

`size_scheme("embrapa")` splits at 15 mm. `size_scheme("grdc")` gives
small, medium and large. `size_scheme(c(10, 20))` uses your own limits
and records that they are yours. A length very close to a limit is
reported as `undetermined`.

## Many photographs

Give a folder or a list of files. A photograph that cannot be read does
not stop the others.

``` r

f <- file.path(photos, c("2_intermediate.jpg", "5_brown.jpg", "missing.jpg"))
batch <- analyze_larvae(f, calibration = 10, quiet = TRUE)
batch$images[, c("image", "n_larvae", "status")]
#>                image n_larvae status
#> 1 2_intermediate.jpg        1     ok
#> 2        5_brown.jpg        1     ok
#> 3        missing.jpg       NA failed
```

[`reprocess_larvae()`](https://wilhanvalasco.github.io/LepiVisionR/reference/reprocess_larvae.md)
tries the failed ones again, or the ones you name:

``` r

batch <- reprocess_larvae(batch)
export_results(batch, "results", what = c("xlsx", "images", "report", "pdf"), lang = "en")
```

## Application

[`run_app()`](https://wilhanvalasco.github.io/LepiVisionR/reference/run_app.md)
opens the interface in English or Portuguese. In **Analyse**, drag the
vertical bar to compare the original with the processed photograph, move
the mouse over a caterpillar to see its measurements, drag a box to add
one that was missed and delete the false ones. **Batch** handles files
or a whole folder, and ticked photographs can be processed again.
**Report** and **Export** gather the results.

## Limits

The network was tested only on photographs it never saw in training: 84%
of the caterpillars found and 88% of the marks correct on potted soybean
(62 caterpillars, one camera, one morning), 81% and 97% on 41 images
from several crops, 90% and 89% on 300 field photographs of soybean from
a public set, 83% and 88% on 219 open photographs by 164 people, on
soil, pavement, cloth, containers, hands, wood and plants. Very small
caterpillars and those on bare soil are the ones most often missed. In
photographs without caterpillars, 47 of 130 had a false mark, mostly
adult moths, slugs, earthworms and millipedes.

Given the right region, length differed from the reference by 1.8% on
average (54 outlines accepted by the package). The reference was traced
on the image with artificial intelligence assistance, not with
callipers. In millimetres, the scale is the largest source of error.

An area without a mark is not proof that there are no caterpillars. The
package does not identify species, estimate instars or recommend
control.
