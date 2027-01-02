# Analyse some photographs of a batch again

Runs
[`analyze_larvae()`](https://wilhanvalasco.github.io/LepiVisionR/reference/analyze_larvae.md)
on chosen photographs of an existing analysis and puts the new results
in place of the old ones. The other photographs are not touched.

## Usage

``` r
reprocess_larvae(x, images = NULL, ...)
```

## Arguments

- x:

  A `larva_analysis` object.

- images:

  Names of the photographs to analyse again. `NULL` takes the ones that
  failed.

- ...:

  Arguments of
  [`analyze_larvae()`](https://wilhanvalasco.github.io/LepiVisionR/reference/analyze_larvae.md),
  such as `threshold`, `calibration` or `boxes`.

## Value

The updated `larva_analysis` object.

## Examples

``` r
f <- list.files(system.file("extdata", "photos", package = "lepiVisionR"),
                "jpg$", full.names = TRUE)
# \donttest{
res <- analyze_larvae(f[1:2], quiet = TRUE)
res <- reprocess_larvae(res, basename(f[1]), threshold = 0.4, quiet = TRUE)
# }
```
