# lepiVisionR

[![R-CMD-check](https://github.com/wilhanvalasco/lepiVisionR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/wilhanvalasco/lepiVisionR/actions/workflows/R-CMD-check.yaml)

Detection and size measurement of caterpillars from photographs.
*[Português abaixo](#portugu%C3%AAs)*

``` r

# after acceptance on CRAN: install.packages("lepiVisionR")
install.packages(c("remotes", "shiny", "zip"))
remotes::install_github("wilhanvalasco/lepiVisionR")
lepiVisionR::run_app()
```

``` r

library(lepiVisionR)
res <- analyze_larvae("photo.jpg", calibration = 12)   # 12 pixels per mm
plot(res)
export_results(res, "results")

# no pot or ruler in the photograph: scale from the focus of the camera
res <- analyze_larvae("field_photos/", calibration = "photo")
```

![Original and processed photograph in the
application](reference/figures/app-compare.jpg)

Original and processed photograph in the application

The application has four areas: **Analyse** (original and processed
photograph under a sliding bar, three real examples, correction by
hand), **Batch** (files or a whole folder, with failures listed and
ticked photographs processed again), **Report** and **Export**.

**Try it in the browser, no installation:
<https://wilhanvalasco.github.io/LepiVisionR/>**

[Illustrated
manual](https://wilhanvalasco.github.io/LepiVisionR/manual.html) and
[function
reference](https://wilhanvalasco.github.io/LepiVisionR/reference/index.html)

| Function | Use |
|----|----|
| [`analyze_larvae()`](https://wilhanvalasco.github.io/LepiVisionR/reference/analyze_larvae.md) | detect, outline, measure and classify by size |
| [`reprocess_larvae()`](https://wilhanvalasco.github.io/LepiVisionR/reference/reprocess_larvae.md) | run again the photographs that failed, or the ones you name |
| [`calibrate_image()`](https://wilhanvalasco.github.io/LepiVisionR/reference/calibrate_image.md) | pixels to millimetres, with uncertainty |
| [`photo_scale()`](https://wilhanvalasco.github.io/LepiVisionR/reference/photo_scale.md) | scale from the focus of the camera, for photographs without a reference |
| [`calibrate_phone()`](https://wilhanvalasco.github.io/LepiVisionR/reference/calibrate_phone.md) | teach the scale of your phone with two or more photographs of a ruler |
| [`size_scheme()`](https://wilhanvalasco.github.io/LepiVisionR/reference/size_scheme.md) | published or personal size limits |
| [`plot()`](https://rdrr.io/r/graphics/plot.default.html) | outlined photograph or distribution of lengths |
| [`export_results()`](https://wilhanvalasco.github.io/LepiVisionR/reference/export_results.md) | Excel, CSV, annotated images, masks, crops, HTML and PDF report |
| [`run_app()`](https://wilhanvalasco.github.io/LepiVisionR/reference/run_app.md) | bilingual application |

## Validation

Results on photographs kept out of training. A mark is correct when its
intersection over union with the reference box reaches 0.30. In the two
public sets (last rows), whose boxes can be larger than the body, a mark
with at least 70% of its area inside the box also counts.

| Photographs | Caterpillars | Found | Marks correct |
|----|----|----|----|
| Potted soybean (60) | 62 | 84% (95% CI 70 to 95%) | 88% (80 to 96%) |
| Several crops (41) | 42 | 81% (69 to 93%) | 97% (91 to 100%) |
| Soybean field, public set (300) | 106 | 90% (83 to 96%) | 89% (82 to 95%) |
| Open photographs by 164 people: soil, pavement, cloth, containers, hands, wood, plants (219) | 219 | 83% (78 to 88%) | 88% (82 to 92%) |

These are results of the network shipped in the package, which saw none
of these photographs in training. Soil is the hardest background (7 of
14 found). In 130 open photographs without caterpillars, 47 had at least
one false mark, mostly adult moths, slugs, earthworms and millipedes.

The random forest of version 0.2.0 found 56% on potted soybean and 16%
in the field. It is still available with `model = "forest"`.

Given the right region, length differed from the reference by 1.7% on
average, with a bias of -0.5% (54 outlines). That reference was traced
on the image with artificial intelligence assistance, not with
callipers. **Review every image.**

Without a reference in the photograph, scale from the focus of the
camera gave lengths in millimetres that differed by 6.3% on average (95%
CI 4.4 to 8.3%) from those obtained with the pot, in 52 caterpillars
with each series left out. It needs the original file, not cropped,
focused on the caterpillar. The iPhone 8 rear camera is built in, and
other phones need
[`calibrate_phone()`](https://wilhanvalasco.github.io/LepiVisionR/reference/calibrate_phone.md)
once. Both scales rest on an assumed pot diameter of 200 mm.

The package does not identify species, estimate instars or recommend
control.

The network was trained with the public sets of [Tetila et
al. (2024)](https://doi.org/10.1016/j.atech.2024.100405) and [Obasekore
et al. (2023)](https://doi.org/10.3390/s23063147). It also used 256 open
photographs from iNaturalist (CC0 and CC BY), listed with author and
licence in `data-raw/network/open_photographs.csv`. The third-party
photographs are not redistributed.

## Português

Localiza lagartas em fotografias, contorna o corpo, mede pela linha
central e classifica por tamanho. Use
[`lepiVisionR::run_app()`](https://wilhanvalasco.github.io/LepiVisionR/reference/run_app.md)
e escolha PT. O aplicativo tem as abas Analisar, Lote, Relatório e
Exportar, com fotografias reais de exemplo. Em fotos fora do treino,
encontrou 84% das lagartas em soja em vaso (88% das marcações corretas),
90% em lavoura (89% corretas) e 83% em 219 fotos abertas sobre solo,
piso, tecido, mão e planta (88% corretas). Em fotos sem lagarta, 47 de
130 tiveram marca falsa, a maioria em mariposas adultas, lesmas e
minhocas. Para fotos sem vaso nem régua, `calibration = "photo"` estima
a escala pelo foco da câmera (iPhone 8 já calibrado, outros celulares
com
[`calibrate_phone()`](https://wilhanvalasco.github.io/LepiVisionR/reference/calibrate_phone.md)),
com diferença média de 6,3% em relação ao vaso. O arquivo precisa ser o
original, sem recorte. Revise cada imagem no aplicativo. Guia completo
em
[`vignette("guia-em-portugues")`](https://wilhanvalasco.github.io/LepiVisionR/articles/guia-em-portugues.md)
e no [manual
ilustrado](https://wilhanvalasco.github.io/LepiVisionR/manual.html).

## Author

![Wilhan Valasco dos Santos](reference/figures/author.png)

**Wilhan Valasco dos Santos**, developer and maintainer. Agronomist,
M.Sc. in Plant Protection, PhD candidate in Biotechnology and
Biodiversity.

[LinkedIn](https://www.linkedin.com/in/wilhan-valasco/) ·
[GitHub](https://github.com/wilhanvalasco) ·
[ORCID](https://orcid.org/0000-0002-6533-2407) ·
[Email](mailto:wilhanvalasco@hotmail.com)
