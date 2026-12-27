# LepiVisionR

[![R-CMD-check](https://github.com/wilhanvalasco/LepiVisionR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/wilhanvalasco/LepiVisionR/actions/workflows/R-CMD-check.yaml)

Detection and size measurement of caterpillars from photographs.
*[Português abaixo](#portugu%C3%AAs)*

``` r

install.packages(c("remotes", "shiny", "zip"))
remotes::install_github("wilhanvalasco/LepiVisionR")
LepiVisionR::run_app()
```

``` r

library(LepiVisionR)
res <- analyze_larvae("photo.jpg", calibration = 12)   # 12 pixels per mm
plot(res)
export_results(res, "results")
```

Manual: <https://wilhanvalasco.github.io/LepiVisionR/>

| Function | Use |
|----|----|
| [`analyze_larvae()`](https://wilhanvalasco.github.io/LepiVisionR/reference/analyze_larvae.md) | detect, outline, measure and classify by size |
| [`calibrate_image()`](https://wilhanvalasco.github.io/LepiVisionR/reference/calibrate_image.md) | pixels to millimetres, with uncertainty |
| [`size_scheme()`](https://wilhanvalasco.github.io/LepiVisionR/reference/size_scheme.md) | published or personal size limits |
| [`export_results()`](https://wilhanvalasco.github.io/LepiVisionR/reference/export_results.md) | CSV, annotated images, HTML report |
| [`run_app()`](https://wilhanvalasco.github.io/LepiVisionR/reference/run_app.md) | bilingual application |

## Status

Development version. Tested on 60 photographs of potted soybean (one
camera, one morning), leaving out one whole series at a time: 53% of the
caterpillars found, 70% of the marks correct. **Review every image.**
Given the right region, length agrees with the reviewed reference within
about 6% (95% limits, n = 49 outlines accepted by the package). That
reference was drawn with computer assistance, not with callipers.

The package does not identify species, estimate instars or recommend
control.

## Português

Localiza lagartas em fotografias, contorna o corpo, mede pela linha
central e classifica por tamanho. Use
[`LepiVisionR::run_app()`](https://wilhanvalasco.github.io/LepiVisionR/reference/run_app.md)
e escolha PT. A detecção automática encontra cerca de metade das
lagartas em séries novas, portanto revise cada imagem no aplicativo.
Guia completo em
[`vignette("guia-em-portugues")`](https://wilhanvalasco.github.io/LepiVisionR/articles/guia-em-portugues.md).

## Author

![Wilhan Valasco dos Santos](reference/figures/author.png)

**Wilhan Valasco dos Santos**, developer and maintainer. Agronomist,
M.Sc. in Plant Protection, PhD candidate in Biotechnology and
Biodiversity.

[GitHub](https://github.com/wilhanvalasco) ·
[ORCID](https://orcid.org/0000-0002-6533-2407) ·
[Email](mailto:wilhanvalasco@hotmail.com)
