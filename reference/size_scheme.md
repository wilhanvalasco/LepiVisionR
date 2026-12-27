# Size-class schemes

Limits are taken from published extension guides. `"embrapa"` splits
larvae at 15 mm, the limit used for soybean scouting in Brazil. `"grdc"`
gives small, medium and large classes defined for *Helicoverpa* and is
offered as an operational scale for other larvae, not as an instar key.

## Usage

``` r
size_scheme(scheme = c("grdc", "embrapa"))
```

## Arguments

- scheme:

  `"grdc"`, `"embrapa"`, or a numeric vector with one or two increasing
  limits in millimetres (user-defined).

## Value

A list with the limits, labels, source and origin.

## Examples

``` r
size_scheme("embrapa")
#> $name
#> [1] "embrapa"
#> 
#> $limits
#> [1] 15
#> 
#> $labels
#> [1] "small" "large"
#> 
#> $origin
#> [1] "literature"
#> 
#> $source
#> [1] "Embrapa Soja, MIP-Soja (small: up to 1.5 cm; large: above 1.5 cm)"
#> 
#> $url
#> [1] "https://www.infoteca.cnptia.embrapa.br/infoteca/bitstream/doc/968318/1/folderhelicoverpabaixa.pdf"
#> 
#> attr(,"class")
#> [1] "larva_scheme"
size_scheme(c(10, 20))$source
#> [1] "User-defined limits, not from the literature"
```
