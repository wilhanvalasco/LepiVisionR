# Guia em português

## Medir uma fotografia

O pacote traz seis fotografias reais do estudo, de fácil a muito
difícil. Todas as linhas abaixo podem ser executadas.

``` r

library(LepiVisionR)
fotos <- system.file("extdata", "photos", package = "LepiVisionR")
escala <- read.csv(file.path(fotos, "scale.csv"))
res <- analyze_larvae(file.path(fotos, "1_easy.jpg"), calibration = escala$px_per_mm[1], quiet = TRUE)
res
#> 1 caterpillar(s) in 1 image(s)
#>    larva_id score length_px length_mm size_class quality
#>  1_easy_L01 0.973     298.1     33.12      large      ok
#> Size classes: GRDC GrowNotes, Helicoverpa size categories (small up to 7 mm; medium 8-23 mm; large 24 mm or more) 
#> Areas without a detection are not proof of absence.
plot(res)
```

![](guia-em-portugues_files/figure-html/unnamed-chunk-1-1.png)

O comprimento segue a linha central do corpo, e não a reta entre as
pontas. `score` é a probabilidade estimada de a marca ser uma lagarta.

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

### Fotografias sem nenhuma referência

Quando a foto não tem vaso, régua nem objeto conhecido, a própria câmera
serve de referência. O celular grava no arquivo a posição em que a lente
parou ao focar, e ela depende da distância até a folha:

``` r

res <- analyze_larvae("fotos_campo/", calibration = "photo")
photo_scale("fotos_campo/IMG_0001.HEIC")   # escala de uma foto, ou o motivo de não haver
```

A câmera traseira do iPhone 8 já vem calibrada. Para outro celular,
fotografe uma régua em duas ou mais distâncias, uma única vez:

``` r

celular <- calibrate_phone(c("regua_perto.jpg", "regua_longe.jpg"), c(24.1, 14.8))
saveRDS(celular, "meu_celular.rds")
res <- analyze_larvae("fotos_campo/", calibration = celular)
```

Em 52 lagartas do estudo, com cada série fora do ajuste, o comprimento
em milímetros diferiu em 6,3% na média do obtido com o vaso (maior
diferença, 41%). Há três condições. O arquivo precisa ser o original,
pois aplicativos de mensagem apagam os dados da câmera. Ele não pode
estar recortado. E o foco precisa estar na lagarta, por isso toque nela
na tela antes de fotografar. Uma régua ao lado da lagarta continua mais
exata.

## Classes de tamanho

`size_scheme("embrapa")` separa em 15 mm. `size_scheme("grdc")` separa
em pequena, média e grande. `size_scheme(c(10, 20))` usa os seus limites
e registra que são seus. Um comprimento muito próximo do limite aparece
como `undetermined` (indeterminado).

## Muitas fotografias

Informe uma pasta ou uma lista de arquivos. Uma fotografia que não abre
não interrompe as outras.

``` r

f <- file.path(fotos, c("2_intermediate.jpg", "5_brown.jpg", "ausente.jpg"))
lote <- analyze_larvae(f, calibration = 10, quiet = TRUE)
lote$images[, c("image", "n_larvae", "status")]
#>                image n_larvae status
#> 1 2_intermediate.jpg        1     ok
#> 2        5_brown.jpg        1     ok
#> 3        ausente.jpg       NA failed
```

[`reprocess_larvae()`](https://wilhanvalasco.github.io/LepiVisionR/reference/reprocess_larvae.md)
tenta de novo as que falharam, ou as que você indicar:

``` r

lote <- reprocess_larvae(lote)
export_results(lote, "resultados", what = c("xlsx", "images", "report", "pdf"), lang = "pt")
```

## Aplicativo

[`run_app()`](https://wilhanvalasco.github.io/LepiVisionR/reference/run_app.md)
abre a interface em português ou inglês. Em **Analisar**, arraste a
barra vertical para comparar a fotografia original com a processada,
passe o mouse sobre a lagarta para ver as medidas, arraste uma caixa
para incluir a que faltou e exclua as falsas. **Lote** recebe arquivos
ou uma pasta inteira, e as fotografias marcadas podem ser processadas de
novo. **Relatório** e **Exportar** reúnem os resultados.

## Limitações

A rede foi testada só em fotos que nunca viu no treino: 84% das lagartas
encontradas e 88% das marcações corretas em soja em vaso (62 lagartas,
uma câmera, uma manhã), 81% e 97% em 41 imagens de várias culturas, 90%
e 89% em 300 fotos de lavoura de soja de um conjunto público, 83% e 88%
em 219 fotos abertas de 164 pessoas, sobre solo, piso, tecido,
recipiente, mão, madeira e planta. As lagartas muito pequenas e as que
estão sobre solo nu são as que mais passam sem marca. Em fotos sem
lagarta, 47 de 130 tiveram marca falsa, a maioria em mariposas adultas,
lesmas, minhocas e piolhos-de-cobra.

Com a região certa, o comprimento diferiu da referência em 1,8% na média
(54 contornos aceitos pelo pacote). A referência foi traçada na imagem
com assistência de inteligência artificial, sem paquímetro. Em
milímetros, a escala é a maior fonte de erro.

Uma área sem marca não prova que não há lagartas. O pacote não
identifica espécie, não estima ínstar e não recomenda controle.
