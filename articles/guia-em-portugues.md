# Guia em português

## Medir uma fotografia

O pacote traz uma imagem sintética com corpos de tamanho conhecido.
Todas as linhas abaixo podem ser executadas.

``` r

library(LepiVisionR)
foto <- system.file("extdata", "example_larvae.jpg", package = "LepiVisionR")
res <- analyze_larvae(foto, calibration = 10, quiet = TRUE)
res
#> 3 caterpillar(s) in 1 image(s)
#>            larva_id score length_px length_mm size_class quality
#>  example_larvae_L01 0.705     299.1     29.91      large      ok
#>  example_larvae_L02 0.582      62.2      6.22      small      ok
#>  example_larvae_L03 0.418     129.7     12.97     medium      ok
#> Size classes: GRDC GrowNotes, Helicoverpa size categories (small up to 7 mm; medium 8-23 mm; large 24 mm or more) 
#> Areas without a detection are not proof of absence.
plot(res)
```

![](guia-em-portugues_files/figure-html/unnamed-chunk-1-1.png)

O comprimento segue a linha central do corpo, e não a reta entre as
pontas.

## Definir a escala

Sem escala, o resultado fica em pixels. Marque dois pontos em um objeto
de tamanho conhecido **ao lado da lagarta**, na mesma altura:

``` r

calibrate_image(c(100, 100, 600, 100), length_mm = 50)
#> Calibration: 10.00 px/mm (CV 0.4%)
```

Um objeto abaixo da folha, como a borda do vaso, faz a lagarta parecer
maior do que é. Informe a diferença de altura para corrigir:

``` r

calibrate_image(c(0, 0, 2000, 0), length_mm = 200, length_sd_mm = 7,
                height_mm = 90, height_sd_mm = 20, focal_px = 3270)
#> Calibration: 13.80 px/mm (CV 9.7%)
```

## Classes de tamanho

`size_scheme("embrapa")` separa em 15 mm. `size_scheme("grdc")` separa
em pequena, média e grande. `size_scheme(c(10, 20))` usa os seus limites
e registra que são seus. Um comprimento muito próximo do limite aparece
como `undetermined` (indeterminado).

## Muitas fotografias

``` r

f <- system.file("extdata", "batch", c("plant_02.jpg", "plant_04.jpg"), package = "LepiVisionR")
lote <- analyze_larvae(f, calibration = 10, quiet = TRUE)
plot(lote, "sizes", lang = "pt")
```

![](guia-em-portugues_files/figure-html/unnamed-chunk-4-1.png)

`export_results(lote, "resultados", lang = "pt")` grava planilha Excel,
CSV, fotografias anotadas e relatório.

## Aplicativo

[`run_app()`](https://wilhanvalasco.github.io/LepiVisionR/reference/run_app.md)
abre a interface. Escolha PT no topo. Em **Analisar**, arraste a barra
vertical para comparar a fotografia original com a processada. Em
**Lote**, processe várias fotos de uma vez ou carregue o lote de
exemplo. **Relatório** e **Exportar** reúnem os resultados. Passe o
mouse sobre a lagarta para ver as medidas, arraste uma caixa para
incluir uma lagarta que faltou e exclua as falsas.

## Limitações

- A detecção automática foi desenvolvida com 60 fotografias de soja em
  vaso, uma câmera e uma manhã. Revise todas as imagens.
- Região sem detecção não garante ausência de lagarta.
- Tamanho não é ínstar, nem espécie, nem recomendação de controle.
