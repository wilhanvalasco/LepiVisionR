# LepiVisionR <img src="man/figures/logo.png" align="right" height="150" alt="LepiVisionR logo" />

[![R-CMD-check](https://github.com/wilhanvalasco/LepiVisionR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/wilhanvalasco/LepiVisionR/actions/workflows/R-CMD-check.yaml)

Detection and size measurement of caterpillars from photographs. *[Português abaixo](#português)*

```r
install.packages(c("remotes", "shiny", "zip"))
remotes::install_github("wilhanvalasco/LepiVisionR")
LepiVisionR::run_app()
```

```r
library(LepiVisionR)
res <- analyze_larvae("photo.jpg", calibration = 12)   # 12 pixels per mm
plot(res)
export_results(res, "results")

# no pot or ruler in the photograph: scale from the focus of the camera
res <- analyze_larvae("field_photos/", calibration = "photo")
```

![Original and processed photograph in the application](man/figures/app-compare.png)

The application has four areas: **Analyse** (original and processed photograph under a sliding bar, three real examples, correction by hand), **Batch** (files or a whole folder, with failures listed and ticked photographs processed again), **Report** and **Export**.

**Try it in the browser, no installation: <https://wilhanvalasco.github.io/LepiVisionR/>**

[Illustrated manual](https://wilhanvalasco.github.io/LepiVisionR/manual.html) and [function reference](https://wilhanvalasco.github.io/LepiVisionR/reference/index.html)

| Function | Use |
|---|---|
| `analyze_larvae()` | detect, outline, measure and classify by size |
| `reprocess_larvae()` | run again the photographs that failed, or the ones you name |
| `calibrate_image()` | pixels to millimetres, with uncertainty |
| `photo_scale()` | scale from the focus of the camera, for photographs without a reference |
| `calibrate_phone()` | teach the scale of your phone with two or more photographs of a ruler |
| `size_scheme()` | published or personal size limits |
| `plot()` | outlined photograph or distribution of lengths |
| `export_results()` | Excel, CSV, annotated images, masks, crops, HTML and PDF report |
| `run_app()` | bilingual application |

## Validation

Results on photographs kept out of training. A mark is correct when it overlaps the reference box by at least 0.30.

| Photographs | Caterpillars | Found | Marks correct |
|---|---|---|---|
| Potted soybean, each series left out (60) | 62 | 84% (95% CI 70 to 95%) | 90% (83 to 96%) |
| Several crops, six groups (41) | 42 | 67% (51 to 81%) | 100% |
| Soybean field, public set (300) | 106 | 88% (78 to 96%) | 86% (77 to 93%) |

The random forest of version 0.2.0 found 56% on potted soybean and 16% in the field. It is still available with `model = "forest"`.

Given the right region, length differed from the reference by 1.8% on average, with a bias of -0.1% (54 outlines). That reference was traced on the image with artificial intelligence assistance, not with callipers. **Review every image.**

Without a reference in the photograph, scale from the focus of the camera gave lengths in millimetres that differed by 6.3% on average (95% CI 4.4 to 8.3%) from those obtained with the pot, in 52 caterpillars with each series left out. It needs the original file, not cropped, focused on the caterpillar. The iPhone 8 rear camera is built in, and other phones need `calibrate_phone()` once. Both scales rest on an assumed pot diameter of 200 mm.

The package does not identify species, estimate instars or recommend control.

The network was trained with 60 photographs by the author, 41 images from several crops, and the public sets of [Tetila et al. (2024)](https://doi.org/10.1016/j.atech.2024.100405) and [Obasekore et al. (2023)](https://doi.org/10.3390/s23063147). The third-party photographs are not redistributed.

## Português

Localiza lagartas em fotografias, contorna o corpo, mede pela linha central e classifica por tamanho. Use `LepiVisionR::run_app()` e escolha PT. O aplicativo tem as abas Analisar, Lote, Relatório e Exportar, com fotografias reais de exemplo. Em fotos fora do treino, encontrou 84% das lagartas em soja em vaso (90% das marcações corretas) e 88% em lavoura (86% corretas). Para fotos sem vaso nem régua, `calibration = "photo"` estima a escala pelo foco da câmera (iPhone 8 já calibrado, outros celulares com `calibrate_phone()`), com diferença média de 6,3% em relação ao vaso. O arquivo precisa ser o original, sem recorte. Revise cada imagem no aplicativo. Guia completo em `vignette("guia-em-portugues")` e no [manual ilustrado](https://wilhanvalasco.github.io/LepiVisionR/manual.html).

## Author

<img src="man/figures/author.png" alt="Wilhan Valasco dos Santos" width="220" />

**Wilhan Valasco dos Santos**, developer and maintainer. Agronomist, M.Sc. in Plant Protection, PhD candidate in Biotechnology and Biodiversity.

[LinkedIn](https://www.linkedin.com/in/wilhan-valasco/) · [GitHub](https://github.com/wilhanvalasco) · [ORCID](https://orcid.org/0000-0002-6533-2407) · [Email](mailto:wilhanvalasco@hotmail.com)
