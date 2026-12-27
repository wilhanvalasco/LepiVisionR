# Save results, annotated images and a report

Save results, annotated images and a report

## Usage

``` r
export_results(x, dir, images = TRUE, report = TRUE)
```

## Arguments

- x:

  A `larva_analysis` object.

- dir:

  Output folder, created if needed.

- images:

  Also save the annotated images (PNG).

- report:

  Also write a self-contained HTML report.

## Value

Paths of the files written, invisibly.

## Examples

``` r
f <- system.file("extdata", "example_larvae.png", package = "LepiVisionR")
export_results(analyze_larvae(f, quiet = TRUE), file.path(tempdir(), "larvae"), images = FALSE)
```
