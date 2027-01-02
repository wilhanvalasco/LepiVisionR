# Gera manual.html (português e inglês) a partir deste texto. Rode depois de qualquer mudança.
import re,html,json,os
V={'version':'0.6.0'}
def b(pt,en):return f'<i lang="pt">{pt}</i><i lang="en">{en}</i>'
def p(pt,en):return f'<p>{b(pt,en)}</p>'
def h3(pt,en):return f'<h3>{b(pt,en)}</h3>'
def code(s,out=None):
    e=html.escape(s.strip('\n'));e=re.sub(r'(&quot;.*?&quot;)',r'<span class="s">\1</span>',e);e=re.sub(r'(^|\n)(#[^\n]*)',r'\1<span class="c">\2</span>',e)
    return '<div class="code"><pre>'+e+'</pre>'+(f'<pre>{html.escape(out)}</pre>' if out else '')+f'<button type="button" class="cp">{b("Copiar","Copy")}</button></div>'
def wh(f):
    from PIL import Image
    return 'width="%d" height="%d"'%Image.open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'assets',f)).size
def fig(f,pt,en,two=False):
    im=f'<img lang="pt" loading="lazy" {wh(f+"-pt.jpg")} src="assets/{f}-pt.jpg" alt="{html.escape(pt)}"><img lang="en" loading="lazy" {wh(f+"-en.jpg")} src="assets/{f}-en.jpg" alt="{html.escape(en)}">' if two else f'<img loading="lazy" {wh(f)} src="assets/{f}" alt="{html.escape(en)}">'
    return f'<figure>{im}<figcaption>{b(pt,en)}</figcaption></figure>'
def table(hp,he,rows):
    return '<div class="tb"><table><thead><tr>'+''.join(f'<th>{b(x,y)}</th>' for x,y in zip(hp,he))+'</tr></thead><tbody>'+''.join('<tr>'+''.join(f'<td>{b(*c) if isinstance(c,tuple) else c}</td>' for c in r)+'</tr>' for r in rows)+'</tbody></table></div>'
def ul(*q):return '<ul>'+''.join(f'<li>{b(*x)}</li>' for x in q)+'</ul>'
V['method']=(h3('Como funciona','How it works')
 +ul(('<b>Localizar.</b> Uma rede neural de 1,85 milhão de parâmetros (codificador MobileNetV2 e decodificador em pirâmide) lê a foto em três tamanhos e dá a cada pixel a probabilidade de ser lagarta. Cada região suspeita é ampliada e lida outra vez.','<b>Locate.</b> A neural network with 1.85 million parameters (MobileNetV2 encoder and pyramid decoder) reads the photo at three sizes and gives each pixel the probability of being caterpillar. Each suspected region is enlarged and read again.'),
     ('<b>Contornar.</b> O contorno da rede é combinado com o do limiar de cor, mais fino na borda.','<b>Outline.</b> The outline of the network is combined with that of the colour threshold, which is finer at the edge.'),
     ('<b>Medir.</b> O comprimento segue a linha central do corpo, de ponta a ponta, mesmo quando ele está curvado.','<b>Measure.</b> Length follows the midline of the body from end to end, even when it is bent.'),
     ('<b>Classificar.</b> A classe considera a incerteza da medida. Perto de um limite, a lagarta fica como indeterminada.','<b>Classify.</b> The class takes the uncertainty of the measurement into account. Close to a limit, the caterpillar is left as undetermined.'))
 +h3('Como foi validado','How it was validated')
 +p('A rede da versão 0.5.0 não viu nenhuma das fotos da tabela no treino. Nas fotos de lavoura, a divisão foi por blocos de fotos seguidas. Nas fotos abertas, as pessoas do teste não são as do treino. Uma marca é correta quando a sobreposição com a caixa de referência chega a 0,30.','The network of version 0.5.0 saw none of the photos in the table during training. In the field photos, the split was by blocks of consecutive photos. In the open photos, the people in the test are not those in training. A mark is correct when its overlap with the reference box reaches 0.30.')
 +fig('man-fig2','Acertos fora do treino no estudo que escolheu o método. A linha vermelha é a rede da versão 0.4.0, e a verde, o método da 0.2.0.','Results out of training in the study that chose the method. The red line is the network of version 0.4.0, and the green one the method of 0.2.0.',True)
 +table(['Conjunto','Encontradas','Marcas corretas','F1'],['Set','Found','Correct marks','F1'],[
  [('Soja em vaso, 60 fotos, 62 lagartas','Potted soybean, 60 photos, 62 caterpillars'),('84% (70 a 95%)','84% (70 to 95%)'),('88% (80 a 96%)','88% (80 to 96%)'),('0,86','0.86')],
  [('Várias culturas, 41 imagens, 42 lagartas','Several crops, 41 images, 42 caterpillars'),('81% (69 a 93%)','81% (69 to 93%)'),('97% (91 a 100%)','97% (91 to 100%)'),('0,88','0.88')],
  [('Lavoura de soja, 300 fotos, 106 lagartas','Soybean field, 300 photos, 106 caterpillars'),('90% (83 a 96%)','90% (83 to 96%)'),('89% (82 a 95%)','89% (82 to 95%)'),('0,89','0.89')],
  [('Fotos abertas em solo, piso, tecido, mão e planta, 219 fotos, 219 lagartas','Open photos on soil, pavement, cloth, hands and plants, 219 photos, 219 caterpillars'),('83% (78 a 88%)','83% (78 to 88%)'),('88% (82 a 92%)','88% (82 to 92%)'),('0,85','0.85')]])
 +p('Entre parênteses, intervalos de 95% por reamostragem de grupos de fotos. O teste em lavoura não foi totalmente cego: os erros de uma versão anterior orientaram o treino.','In parentheses, 95% intervals from resampling groups of photos. The field test was not fully blind: the errors of an earlier version guided training.')
 +h3('Onde falha','Where it fails')
 +fig('man-fig3','Lagartas encontradas e perdidas, por tamanho e contraste de cor.','Caterpillars found and missed, by size and colour contrast.',True)
 +p('No vaso, lagartas menores que 100 pixels foram encontradas em 7 de 15 casos, e as maiores que 200 em todos. Sobre solo nu, foram 7 de 14. Em 130 fotos sem lagarta, 47 tiveram marca falsa, a maioria em mariposas adultas, lesmas, minhocas e piolhos-de-cobra. Chegue mais perto ou use maior resolução quando procurar lagartas pequenas.','On the pot, caterpillars shorter than 100 pixels were found in 7 of 15 cases, and those longer than 200 in all. On bare soil, 7 of 14. In 130 photos without caterpillars, 47 had a false mark, mostly on adult moths, slugs, earthworms and millipedes. Move closer or use a higher resolution when looking for small caterpillars.')
 +h3('Exatidão do comprimento','Accuracy of length')
 +fig('man-fig4','Comprimento medido e de referência, em pixels, em 54 lagartas.','Measured and reference length, in pixels, for 54 caterpillars.',True)
 +p('O erro médio foi de 1,7%, com viés de −0,5%. A referência foi traçada na imagem com assistência de inteligência artificial, e não com paquímetro. Em milímetros, o erro da escala se soma a esse e costuma ser maior. Sem referência na foto, a escala pelo foco da câmera deu comprimentos que diferiram em 6,3% na média (IC 95%: 4,4 a 8,3%; máximo de 41%) dos obtidos com o vaso, em 52 lagartas com cada série fora do ajuste. As duas escalas supõem um vaso de 200 mm de diâmetro.','Mean error was 1.7%, with a bias of −0.5%. The reference was traced on the image with artificial intelligence assistance, not with callipers. In millimetres, the error of the scale adds to this one and is usually larger. Without a reference in the photo, scale from the focus of the camera gave lengths that differed by 6.3% on average (95% CI 4.4 to 8.3%; maximum 41%) from those obtained with the pot, in 52 caterpillars with each series left out. Both scales assume a pot 200 mm in diameter.')
 +h3('Dados de treino','Training data')
 +p('Fotos do autor, 41 imagens de várias culturas e dois conjuntos públicos: <a href="https://doi.org/10.1016/j.atech.2024.100405">Tetila et al. (2024)</a> e <a href="https://doi.org/10.3390/s23063147">Obasekore et al. (2023)</a>. As fotos de terceiros não são distribuídas com o pacote.','Photos by the author, 41 images from several crops and two public sets: <a href="https://doi.org/10.1016/j.atech.2024.100405">Tetila et al. (2024)</a> and <a href="https://doi.org/10.3390/s23063147">Obasekore et al. (2023)</a>. Third-party photos are not distributed with the package.')
 +p('O programa não identifica espécie, não estima ínstar, não mede resistência e não recomenda controle.','The program does not identify species, estimate instar, measure resistance or recommend control.'))
V['news']=(h3('0.6.0','0.6.0')+ul(('O pacote passa a se chamar lepiVisionR, com a primeira letra minúscula.','The package is now called lepiVisionR, with a lowercase first letter.'),('Corrigido o aviso que aparecia no aplicativo antes de escolher uma foto, no R 4.4 e anteriores.','Fixed the warning shown by the application before a photograph was chosen, in R 4.4 and earlier.'),('Pacote menor, preparado para o CRAN.','Smaller package, prepared for CRAN.'))+h3('0.5.0','0.5.0')+ul(('Rede treinada de novo com 256 fotos abertas em solo, piso, tecido, recipiente, mão, madeira e planta.','Network trained again with 256 open photos on soil, pavement, cloth, containers, hands, wood and plants.'),('Em 219 fotos abertas fora do treino, encontrou 182 lagartas. A versão 0.4.0 encontrava 100.','In 219 open photos out of training, it found 182 caterpillars. Version 0.4.0 found 100.'),('A probabilidade foi recalibrada e não se compara com a de versões anteriores.','The probability was calibrated again and is not comparable with that of earlier versions.'))+h3('0.4.0','0.4.0')+ul(('Escala em milímetros para fotos sem vaso nem régua, pelo foco da câmera.','Scale in millimetres for photos without a pot or ruler, from the focus of the camera.'),('Calibração de outros celulares com duas ou mais fotos de uma régua.','Calibration of other phones with two or more photos of a ruler.'),('Origem e incerteza da escala gravadas no resultado.','Origin and uncertainty of the scale recorded in the result.'))+h3('0.3.0','0.3.0')+ul(('Detector novo, uma rede neural que roda no próprio R.','New detector, a neural network that runs in R itself.'),('Contorno que combina rede e cor.','Outline that combines network and colour.'),('Lote com pasta inteira, falhas listadas e reprocessamento seletivo.','Batch with whole folders, listed failures and selective reprocessing.'),('Relatório em PDF.','PDF report.'),('Exemplos com fotos reais.','Examples with real photos.')))
S=[]
S.append(('instalacao','Instalação','Installation',
 p('O lepiVisionR funciona em Windows, macOS e Linux, com R 4.1 ou mais recente. Não precisa de Python nem de placa de vídeo.','lepiVisionR runs on Windows, macOS and Linux with R 4.1 or later. It needs neither Python nor a graphics card.')
 +code('install.packages("remotes")\nremotes::install_github("wilhanvalasco/lepiVisionR", dependencies = TRUE)')
 +p('<code>dependencies = TRUE</code> traz também os pacotes do aplicativo e da planilha Excel. Para conferir a instalação:','<code>dependencies = TRUE</code> also brings the packages used by the application and the Excel workbook. To check the installation:')
 +code('library(lepiVisionR)\nrun_app()')))
S.append(('primeiros-passos','Primeiros passos','Getting started',
 p('O pacote traz fotografias reais do estudo, com três níveis de dificuldade. O comprimento sai em pixels até que você informe a escala.','The package ships real photographs from the study, at three levels of difficulty. Length is given in pixels until you provide the scale.')
 +code('''library(lepiVisionR)
photos <- list.files(system.file("extdata", "photos", package = "lepiVisionR"), full.names = TRUE)
res <- analyze_larvae(photos[1])
res$results[, c("larva_id", "length_px", "quality", "score")]
plot(res)''')
 +fig('man-plot.jpg','Resultado de plot(res) em uma fotografia do estudo.','Output of plot(res) on a photograph from the study.')
 +p('Cada linha de <code>results</code> é uma lagarta. A coluna <code>quality</code> diz se o contorno foi aceito ou precisa ser conferido, e <code>score</code> é a probabilidade estimada de a marca ser mesmo uma lagarta.','Each row of <code>results</code> is one caterpillar. The <code>quality</code> column tells whether the outline was accepted or needs checking, and <code>score</code> is the estimated probability that the mark is a caterpillar.')))
S.append(('guia','Guia de uso','User guide',
 h3('Informar a escala','Set the scale')
 +p('Coloque uma régua ou outro objeto de tamanho conhecido ao lado da lagarta, na mesma altura. Marque dois pontos nele e informe a distância real.','Place a ruler or another object of known size beside the caterpillar, at the same height. Mark two points on it and give the real distance.')
 +code('cal <- calibrate_image(c(100, 100, 600, 100), length_mm = 50)\nres <- analyze_larvae("photo.jpg", calibration = cal)')
 +p('Um objeto abaixo da folha faz a lagarta parecer maior do que é. Informe a diferença de altura e a distância focal em pixels para corrigir.','An object below the leaf makes the caterpillar look larger than it is. Give the height difference and the focal length in pixels to correct it.')
 +code('calibrate_image(c(0, 0, 2000, 0), length_mm = 200, length_sd_mm = 7,\n                height_mm = 90, height_sd_mm = 20, focal_px = 3270)')
 +h3('Fotos sem vaso nem régua','Photos without a pot or ruler')
 +p('O celular grava no arquivo a posição em que a lente parou ao focar, que depende da distância até a folha. O pacote usa esse valor para estimar a escala. A câmera traseira do iPhone 8 já vem calibrada.','The phone writes in the file where the lens stopped to focus, which depends on the distance to the leaf. The package uses this value to estimate the scale. The rear camera of the iPhone 8 is built in.')
 +code('res <- analyze_larvae("field_photos/", calibration = "photo")\nphoto_scale("field_photos/IMG_0001.HEIC")   # the scale, or the reason for having none')
 +p('Para outro celular, fotografe uma régua em duas ou mais distâncias, uma única vez.','For another phone, photograph a ruler at two or more distances, once.')
 +code('phone <- calibrate_phone(c("ruler_near.jpg", "ruler_far.jpg"), c(24.1, 14.8))\nres <- analyze_larvae("field_photos/", calibration = phone)')
 +ul(('<b>Use o arquivo original.</b> Aplicativos de mensagem apagam os dados da câmera.','<b>Use the original file.</b> Messaging apps remove the camera data.'),('<b>Não recorte a foto.</b> O recorte muda a relação entre pixels e distância.','<b>Do not crop the photo.</b> Cropping changes the relation between pixels and distance.'),('<b>Toque na lagarta na tela antes de fotografar.</b> O foco precisa estar nela, e não no fundo.','<b>Touch the caterpillar on the screen before taking the photo.</b> The focus must be on it, not on the background.'))
 +h3('Escolher as classes de tamanho','Choose the size classes')
 +p('Os limites vêm de guias publicados ou são definidos por você, e a origem fica registrada no resultado. Perto de um limite, a classe sai como indeterminada.','Limits come from published guides or are set by you, and their origin is recorded in the result. Close to a limit, the class is reported as undetermined.')
 +code('size_scheme("embrapa")   # 15 mm\nsize_scheme("grdc")      # 7.5 and 23.5 mm, defined for Helicoverpa\nsize_scheme(c(10, 20))   # your own limits')
 +h3('Corrigir marcas','Correct the marks')
 +p('Passe caixas próprias para medir só as regiões que você escolheu. No aplicativo, faça o mesmo com o mouse.','Pass your own boxes to measure only the regions you chose. In the application, do the same with the mouse.')
 +code('boxes <- data.frame(image = "photo.jpg", x0 = 820, y0 = 610, x1 = 1040, y1 = 720)\nanalyze_larvae("photo.jpg", boxes = boxes)')
 +h3('Exportar','Export')
 +code('export_results(res, "results", what = c("xlsx", "csv", "images", "crops", "masks", "report", "pdf"), lang = "en")')))
S.append(('aplicativo','Aplicativo Shiny','Shiny app',
 code('lepiVisionR::run_app()')
 +fig('man-app','Aba Analisar: a barra compara a fotografia com o resultado, e o cartão mostra as medidas da lagarta sob o cursor.','Analyse tab: the bar compares the photograph with the result, and the card shows the measurements of the caterpillar under the cursor.',True)
 +ul(('<b>Comparar.</b> Arraste a barra vertical. Use a roda do mouse para ampliar.','<b>Compare.</b> Drag the vertical bar. Use the mouse wheel to zoom.'),
     ('<b>Consultar.</b> Passe o mouse sobre uma lagarta para ver comprimento, largura, classe, probabilidade e qualidade do contorno. Clique para selecionar.','<b>Inspect.</b> Move the mouse over a caterpillar to see length, width, class, probability and outline quality. Click to select.'),
     ('<b>Corrigir.</b> Arraste uma caixa para incluir uma lagarta que faltou. Selecione e apague uma marca errada. As medidas são refeitas.','<b>Correct.</b> Drag a box to add a missed caterpillar. Select and delete a wrong mark. Measurements are redone.'),
     ('<b>Escala.</b> Com a régua, clique nas duas pontas de um objeto conhecido e digite o tamanho em milímetros.','<b>Scale.</b> With the ruler, click both ends of a known object and type its size in millimetres.'),
     ('<b>Relatório.</b> Preencha título, autor e local e baixe em PDF ou HTML.','<b>Report.</b> Fill in title, author and site and download as PDF or HTML.'))))
S.append(('lote','Processamento em lote','Batch processing',
 p('Informe uma pasta ou uma lista de arquivos. Uma fotografia com falha não interrompe as outras: a mensagem fica em <code>images$message</code>.','Give a folder or a list of files. A photograph that fails does not stop the others: its message is kept in <code>images$message</code>.')
 +code('''batch <- analyze_larvae("field_photos/", calibration = 12.4)
batch$images[, c("image", "n_larvae", "status", "message")]

# only the ones that failed
batch <- reprocess_larvae(batch)

# chosen photographs, with a lower threshold
batch <- reprocess_larvae(batch, c("IMG_01.jpg", "IMG_07.jpg"), threshold = 0.4)

export_results(batch, "results", what = c("xlsx", "report", "pdf"))''')
 +fig('man-batch','Aba Lote: cada fotografia abre para conferência, e as marcadas podem ser processadas de novo.','Batch tab: each photograph opens for checking, and ticked ones can be processed again.',True)))
S.append(('metodologia','Metodologia científica','Scientific methodology',V['method']))
S.append(('funcoes','Referência das funções','Function reference',
 table(['Função','Para que serve'],['Function','What it does'],[
  ['<a href="reference/analyze_larvae.html"><code>analyze_larvae()</code></a>',('Localiza, contorna, mede e classifica','Locates, outlines, measures and classifies')],
  ['<a href="reference/reprocess_larvae.html"><code>reprocess_larvae()</code></a>',('Refaz fotografias escolhidas de um lote','Redoes chosen photographs of a batch')],
  ['<a href="reference/calibrate_image.html"><code>calibrate_image()</code></a>',('Converte pixels em milímetros, com incerteza','Converts pixels to millimetres, with uncertainty')],
  ['<a href="reference/photo_scale.html"><code>photo_scale()</code></a>',('Estima a escala pelo foco da câmera','Estimates the scale from the focus of the camera')],
  ['<a href="reference/calibrate_phone.html"><code>calibrate_phone()</code></a>',('Aprende a escala do seu celular com fotos de uma régua','Learns the scale of your phone from photos of a ruler')],
  ['<a href="reference/size_scheme.html"><code>size_scheme()</code></a>',('Define as classes de tamanho e a sua origem','Sets the size classes and their origin')],
  ['<a href="reference/plot.larva_analysis.html"><code>plot()</code></a>',('Desenha os contornos ou a distribuição dos tamanhos','Draws the outlines or the distribution of sizes')],
  ['<a href="reference/export_results.html"><code>export_results()</code></a>',('Grava Excel, CSV, imagens, máscaras, HTML e PDF','Writes Excel, CSV, images, masks, HTML and PDF')],
  ['<a href="reference/run_app.html"><code>run_app()</code></a>',('Abre o aplicativo','Opens the application')]])
 +p('A documentação de cada função traz argumentos, valores e exemplos.','The page of each function gives arguments, values and examples.')))
S.append(('citacao','Citação','Citation',
 f'<p class="cite">Valasco dos Santos, W. (2026). <em>lepiVisionR: Detection and size measurement of caterpillars from photographs</em> (R package version {V["version"]}). https://github.com/wilhanvalasco/LepiVisionR</p>'+code('citation("lepiVisionR")')))
S.append(('novidades','Novidades','Changelog',V['news']+'<p><a href="news/index.html">'+b('Histórico completo','Full history')+'</a></p>'))
nav=''.join(f'<a href="#{i}">{b(a,c)}</a>' for i,a,c,_ in S);sec=''.join(f'<section id="{i}"><h2>{b(a,c)}</h2>{t}</section>' for i,a,c,t in S)
idx=open(os.path.join(os.path.dirname(__file__),'index.html')).read();mark=re.search(r'<a class="mark".*?</a>',idx,re.S).group(0).replace('href="#inicio"','href="index.html"');boot=re.search(r'<script>try\{.*?</script>',idx,re.S).group(0)
open(os.path.join(os.path.dirname(__file__),'manual.html'),'w').write(f'''<!doctype html>
<html lang="pt-BR" data-l="pt"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>lepiVisionR: manual</title>
<meta name="description" content="Manual do lepiVisionR em português e inglês: instalação, uso, aplicativo, lote e metodologia."><link rel="icon" type="image/svg+xml" href="assets/mark.svg">{boot}<link rel="stylesheet" href="assets/site.css"><link rel="stylesheet" href="assets/manual.css"></head>
<body class="man"><header class="on">{mark}<nav aria-label="Principal"><a href="index.html">{b("Início","Home")}</a><a href="index.html#testar">{b("Testar","Try it")}</a><a href="https://github.com/wilhanvalasco/LepiVisionR">GitHub</a></nav>
<div class="lang" role="group" aria-label="Idioma / Language"><button type="button" data-set="pt" aria-label="Português">PT</button><button type="button" data-set="en" aria-label="English">EN</button></div></header>
<div class="book"><aside><details open><summary>{b("Conteúdo","Contents")}</summary><div class="toc">{nav}</div></details></aside><main>{sec}</main></div>
<script src="assets/manual.js" defer></script></body></html>''')
print('manual ok')
