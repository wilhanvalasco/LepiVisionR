# Draw outlines and midlines over the photograph

Draw outlines and midlines over the photograph

## Usage

``` r
# S3 method for class 'larva_analysis'
plot(x, image = 1, zoom = NULL, labels = TRUE, ...)
```

## Arguments

- x:

  A `larva_analysis` object.

- image:

  Image name or index.

- zoom:

  `NULL` for the whole image or a `larva_id` to zoom on.

- labels:

  Write the measurements beside each caterpillar.

- ...:

  Not used.

## Value

`x`, invisibly.

## Examples

``` r
f <- system.file("extdata", "example_larvae.png", package = "LepiVisionR")
plot(analyze_larvae(f, quiet = TRUE))
```
