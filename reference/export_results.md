# Export measurements, images and a report

Export measurements, images and a report

## Usage

``` r
export_results(
  x,
  dir,
  what = c("csv", "images", "report"),
  lang = c("en", "pt"),
  info = list()
)
```

## Arguments

- x:

  A `larva_analysis` object, or a list of them (one per photograph).

- dir:

  Output folder, created if needed.

- what:

  What to write: `"csv"` and `"xlsx"` tables, annotated `"images"`,
  binary `"masks"`, one `"crops"` image per caterpillar, the HTML
  `"report"` and the same report as `"pdf"`. `"xlsx"` needs the zip
  package.

- lang:

  Language of the report, `"en"` or `"pt"`.

- info:

  Optional named list for the report header: `title`, `author`, `site`,
  `notes`.

## Value

Paths of the files written, invisibly.

## Examples

``` r
f <- system.file("extdata", "photos", "1_easy.jpg", package = "LepiVisionR")
res <- analyze_larvae(f, calibration = 10, quiet = TRUE)
export_results(res, file.path(tempdir(), "larvae"), what = c("csv", "report"))
```
