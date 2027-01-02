# Open the lepiVisionR application

Local, bilingual (English and Portuguese) interface: upload photographs,
inspect and correct detections, calibrate, classify by size and export.
Images stay on your computer.

## Usage

``` r
run_app(launch.browser = TRUE, port = NULL, max_upload_mb = 300)
```

## Arguments

- launch.browser, port:

  Passed to
  [`shiny::runApp()`](https://rdrr.io/pkg/shiny/man/runApp.html).

- max_upload_mb:

  Maximum upload size, in megabytes.

## Value

Called for its side effect.

## Examples

``` r
if (interactive()) run_app()
```
