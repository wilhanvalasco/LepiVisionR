# Plot an analysis

`type = "image"` draws outlines and midlines over the photograph.
`type = "sizes"` shows the distribution of body lengths against the size
classes.

## Usage

``` r
# S3 method for class 'larva_analysis'
plot(
  x,
  type = c("image", "sizes"),
  image = 1,
  zoom = NULL,
  labels = TRUE,
  lang = c("en", "pt"),
  ...
)
```

## Arguments

- x:

  A `larva_analysis` object.

- type:

  `"image"` or `"sizes"`.

- image:

  Image name or index.

- zoom:

  `NULL` for the whole image or a `larva_id` to zoom on.

- labels:

  Write the measurements beside each caterpillar.

- lang:

  `"en"` or `"pt"`, language of the text in `type = "sizes"`.

- ...:

  Not used.

## Value

`x`, invisibly.

## Examples

``` r
f <- system.file("extdata", "photos", "1_easy.jpg", package = "LepiVisionR")
res <- analyze_larvae(f, calibration = 10, quiet = TRUE)
plot(res)

plot(res, type = "sizes")
```
