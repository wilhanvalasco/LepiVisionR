library(shiny)
library(lepiVisionR)
ns <- asNamespace("lepiVisionR")

tr <- list(
  tab1 = c("Analyse", "Analisar"), tab2 = c("Batch", "Lote"), tab3 = c("Report", "Relat\u00f3rio"), tab4 = c("Export", "Exportar"),
  upload = c("Photographs", "Fotografias"), browse = c("Choose", "Escolher"), none = c("JPG, PNG, TIFF, HEIC", "JPG, PNG, TIFF, HEIC"),
  example = c("Or open a study photograph, not used in training", "Ou abra uma foto do estudo, que não entrou no treino"), ex1 = c("Easy", "F\u00e1cil"), ex2 = c("Intermediate", "Intermedi\u00e1ria"), ex3 = c("Difficult", "Dif\u00edcil"), exbatch = c("Load a batch from the study", "Carregar um lote do estudo"),
  folder = c("Choose a whole folder", "Escolher uma pasta inteira"), again = c("Process again", "Processar de novo"), again_h = c("Tick photographs to process only those. With none ticked, it takes the ones that failed or are waiting.", "Marque fotografias para processar s\u00f3 essas. Sem nenhuma marcada, entram as que falharam ou est\u00e3o aguardando."), tick = c("Select", "Selecionar"), run = c("Find and measure", "Localizar e medir"), runall = c("Process batch", "Processar lote"),
  scheme = c("Size classes", "Classes de tamanho"), grdc = c("GRDC: 7 and 23 mm", "GRDC: 7 e 23 mm"), embrapa = c("Embrapa: 15 mm", "Embrapa: 15 mm"), custom = c("My own limits", "Meus limites"),
  lim = c("Limits in mm, separated by ;", "Limites em mm, separados por ;"), cal = c("Scale", "Escala"),
  calhelp = c("With the ruler, click the two ends of an object of known size beside the caterpillar.", "Com a r\u00e9gua, clique nas duas pontas de um objeto de tamanho conhecido ao lado da lagarta."),
  ruler = c("Use the ruler", "Usar a r\u00e9gua"), mm = c("Real size (mm)", "Tamanho real (mm)"), apply = c("Apply", "Aplicar"), clear = c("Remove", "Remover"), allim = c("Same scale for all photographs", "Mesma escala em todas as fotos"),
  sens = c("Sensitivity", "Sensibilidade"), count = c("Caterpillars", "Lagartas"), med = c("Median length", "Comprimento mediano"), range = c("Range", "M\u00ednimo e m\u00e1ximo"), rev = c("To review", "Para revisar"), photos = c("Photographs", "Fotografias"), fails = c("Failed", "Com falha"),
  results = c("Measurements", "Medidas"), empty = c("Add a photograph or open the example.", "Adicione uma fotografia ou abra o exemplo."), nocal = c("No scale yet: lengths in pixels.", "Ainda sem escala: comprimentos em pixels."), scaled = c("%s pixels per mm", "%s pixels por mm"),
  s_focus = c("%s pixels per mm, estimated from the focus of the camera. Uncertainty of about %s%%. A ruler is more accurate.", "%s pixels por mm, estimados pelo foco da c\u00e2mera. Incerteza de cerca de %s%%. A r\u00e9gua \u00e9 mais exata."), s_learn = c("Without a ruler in the picture? Apply the ruler in two photographs of this camera and the others get an estimated scale.", "Sem r\u00e9gua na foto? Aplique a r\u00e9gua em duas fotos desta c\u00e2mera e as outras recebem uma escala estimada."),
  absent = c("No detection is not proof of absence.", "Regi\u00e3o sem detec\u00e7\u00e3o n\u00e3o garante aus\u00eancia."), id = c("ID", "ID"), len = c("Length", "Comprimento"), wid = c("Width", "Largura"), cls = c("Size", "Tamanho"), score = c("Score", "Confian\u00e7a"), qual = c("Quality", "Qualidade"),
  det = c("Automatic", "Autom\u00e1tica"), man = c("Manual", "Manual"), source = c("Class limits", "Limites das classes"), working = c("Measuring", "Medindo"), err = c("Could not analyse: ", "N\u00e3o foi poss\u00edvel analisar: "), privacy = c("Your photographs stay on this computer.", "Suas fotos ficam neste computador."),
  v_cmp = c("Compare", "Comparar"), v_proc = c("Processed", "Processada"), v_orig = c("Original", "Original"), lines = c("Midline", "Linha de medida"),
  t_add = c("Add a caterpillar: drag a box", "Incluir lagarta: arraste uma caixa"), t_del = c("Remove the selected caterpillar", "Excluir a lagarta selecionada"), t_rule = c("Ruler: click two points", "R\u00e9gua: clique em dois pontos"), t_fit = c("Fit to window", "Ajustar \u00e0 janela"), t_in = c("Zoom in", "Ampliar"), t_out = c("Zoom out", "Reduzir"), t_full = c("Full screen", "Tela cheia"),
  dist = c("Length distribution", "Distribui\u00e7\u00e3o dos comprimentos"), comp = c("Size classes", "Classes de tamanho"), byimg = c("By photograph", "Por fotografia"),
  b_title = c("Measure many photographs at once", "Me\u00e7a v\u00e1rias fotografias de uma vez"), b_help = c("Choose several files. A photograph that fails does not stop the others, and each one opens for correction.", "Escolha v\u00e1rios arquivos. Uma foto com falha n\u00e3o interrompe as outras, e cada uma pode ser aberta para corre\u00e7\u00e3o."),
  b_scale = c("Pixels per mm for the whole batch (optional)", "Pixels por mm para todo o lote (opcional)"), b_empty = c("Choose the files or a folder, or load a batch from the study.", "Escolha os arquivos ou uma pasta, ou carregue um lote do estudo."), b_ready = c("%d photographs ready", "%d fotografias prontas"), open = c("Open", "Abrir"), ok = c("Measured", "Medida"), review = c("Review", "Revisar"), zero = c("None found", "Nenhuma encontrada"), wait = c("Waiting", "Aguardando"), failed = c("Failed", "Falhou"),
  r_head = c("Report details", "Dados do relat\u00f3rio"), r_title = c("Title", "T\u00edtulo"), r_author = c("Prepared by", "Elaborado por"), r_site = c("Site", "Local"), r_notes = c("Notes", "Observa\u00e7\u00f5es"), r_dl = c("Download HTML", "Baixar HTML"), r_pdf = c("Download PDF", "Baixar PDF"), r_empty = c("The report appears here after the first analysis.", "O relat\u00f3rio aparece aqui depois da primeira an\u00e1lise."), r_lang = c("Report language", "Idioma do relat\u00f3rio"),
  e_title = c("Choose what to extract", "Escolha o que extrair"), e_help = c("Everything goes into one ZIP file.", "Tudo sai em um \u00fanico arquivo ZIP."), e_btn = c("Download ZIP", "Baixar ZIP"), e_empty = c("Analyse a photograph or a batch first.", "Analise uma foto ou um lote primeiro."),
  e_xlsx = c("Excel workbook", "Planilha Excel"), e_xlsx2 = c("Measurements, photographs and settings", "Medidas, fotografias e configura\u00e7\u00f5es"), e_csv = c("CSV tables", "Tabelas CSV"), e_csv2 = c("For R, Python or any statistical software", "Para R, Python ou outro programa estat\u00edstico"), e_images = c("Annotated photographs", "Fotografias anotadas"), e_images2 = c("Red outline, midline and length", "Contorno vermelho, linha de medida e comprimento"),
  e_crops = c("One image per caterpillar", "Uma imagem por lagarta"), e_crops2 = c("Close-up of each measured body", "Recorte ampliado de cada corpo medido"), e_masks = c("Masks", "M\u00e1scaras"), e_masks2 = c("Black and white, original resolution", "Preto e branco, na resolu\u00e7\u00e3o original"), e_report = c("HTML report", "Relat\u00f3rio HTML"), e_report2 = c("With the details filled in the Report tab", "Com os dados preenchidos na aba Relat\u00f3rio"), e_pdf = c("PDF report", "Relat\u00f3rio em PDF"), e_pdf2 = c("Ready to print or attach", "Pronto para imprimir ou anexar"))
T_ <- function(k, l) unname(tr[[k]][if (identical(l, "pt")) 2 else 1])
icon_ <- function(d, s = 18) HTML(sprintf("<svg viewBox='0 0 24 24' width='%d' height='%d' fill='none' stroke='currentColor' stroke-width='1.6' stroke-linecap='round' stroke-linejoin='round' aria-hidden='true'>%s</svg>", s, s, d))
ic <- list(add = "<rect x='4' y='4' width='16' height='16' rx='2' stroke-dasharray='3 3'/><path d='M12 9v6M9 12h6'/>", del = "<path d='M5 7h14M10 7V5h4v2M7 7l1 12h8l1-12'/>", rule = "<rect x='2.5' y='8.5' width='19' height='7' rx='1'/><path d='M7 8.5v3M11 8.5v4M15 8.5v3M19 8.5v3'/>",
  fit = "<circle cx='12' cy='12' r='3'/><path d='M12 3v3M12 18v3M3 12h3M18 12h3'/>", zin = "<path d='M12 6v12M6 12h12'/>", zout = "<path d='M6 12h12'/>", full = "<path d='M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5'/>")
logo <- HTML("<svg viewBox='0 0 28 28' width='28' height='28' aria-hidden='true'><path d='M4 21C3 9 12 4 25 4c0 13-8 20-21 17z' fill='#0B5D44'/><path d='M8 18c3-6 6 0 9-4s4-3 5-2.500' fill='none' stroke='#fff' stroke-width='4.200' stroke-linecap='round'/><path d='M8 18c3-6 6 0 9-4s4-3 5-2.500' fill='none' stroke='#E11D2E' stroke-width='1.200' stroke-linecap='round'/></svg>")

ui <- function(req) {
  l <- if (identical(parseQueryString(req$QUERY_STRING)$lang, "pt")) "pt" else "en"; t <- function(k) T_(k, l)
  btn <- function(id, k, d) tags$button(id = id, type = "button", class = "tool", title = t(k), `aria-label` = t(k), icon_(d))
  up <- function(id, multi) fileInput(id, t("upload"), multiple = multi, accept = c("image/*", ".heic", ".tif", ".tiff"), buttonLabel = t("browse"), placeholder = t("none"))
  tabs <- c("analyse", "batch", "report", "export")
  pick <- function(k, on) tags$label(class = "choice", tags$input(type = "checkbox", name = "what", value = k, checked = if (on) NA), span(tags$b(t(paste0("e_", k))), tags$small(t(paste0("e_", k, "2")))))
  tags$html(lang = l, tags$head(tags$meta(name = "viewport", content = "width=device-width, initial-scale=1"), tags$title("lepiVisionR"), tags$link(rel = "icon", href = "data:,"), tags$link(rel = "stylesheet", href = "app.css")),
    tags$body(`data-lang` = l, bootstrapLib(),
      tags$header(class = "top", div(class = "brand", logo, "lepiVisionR"), tags$nav(role = "tablist", lapply(1:4, function(i) tags$button(type = "button", role = "tab", class = if (i == 1) "tab on" else "tab", `data-tab` = tabs[i], `aria-selected` = if (i == 1) "true" else "false", t(paste0("tab", i))))),
        div(class = "lang", tags$a(href = "?lang=en", class = if (l == "en") "on", "EN"), tags$a(href = "?lang=pt", class = if (l == "pt") "on", "PT"))),
      tags$main(id = "p_analyse", class = "pane split",
        tags$aside(up("files", TRUE), div(class = "examples", span(t("example")), lapply(1:3, function(i) actionButton(paste0("ex", i), t(paste0("ex", i))))), selectInput("scheme", t("scheme"), stats::setNames(c("grdc", "embrapa", "custom"), c(t("grdc"), t("embrapa"), t("custom"))), selectize = FALSE), conditionalPanel("input.scheme=='custom'", textInput("limits", t("lim"), "10; 20")),
          sliderInput("sens", t("sens"), 0, 100, 50, ticks = FALSE), actionButton("run", t("run"), class = "primary"),
          tags$section(tags$h2(t("cal")), p(class = "help", t("calhelp")), tags$button(type = "button", class = "btn wide", id = "rule2", icon_(ic$rule, 16), t("ruler")), div(class = "row2", numericInput("ref_mm", t("mm"), NA, min = .1), actionButton("cal_apply", t("apply")), actionButton("cal_clear", t("clear"))), checkboxInput("cal_all", t("allim"), FALSE), uiOutput("cal_state")), p(class = "help", t("privacy"))),
        div(class = "work", uiOutput("kpi"),
          div(class = "stage", div(class = "bar", div(class = "seg", role = "group", lapply(c("cmp", "proc", "orig"), function(k) tags$button(type = "button", `data-view` = k, class = if (k == "cmp") "on", t(paste0("v_", k))))), uiOutput("pick", inline = TRUE),
              div(class = "tools", btn("t_rule", "t_rule", ic$rule), btn("t_add", "t_add", ic$add), btn("t_del", "t_del", ic$del), tags$i(), btn("t_out", "t_out", ic$zout), btn("t_in", "t_in", ic$zin), btn("t_fit", "t_fit", ic$fit), btn("t_full", "t_full", ic$full))),
            div(id = "viewer", tabindex = "0", tags$canvas(id = "cv"), span(class = "tag left", t("v_orig")), span(class = "tag right", t("v_proc")), div(id = "tip"), div(id = "blank", t("empty")))),
          p(class = "help foot", t("absent")), uiOutput("lower"))),
      tags$main(id = "p_batch", class = "pane split", hidden = NA,
        tags$aside(tags$h1(t("b_title")), p(class = "help", t("b_help")), up("bfiles", TRUE), tags$label(class = "check", tags$input(type = "checkbox", id = "asfolder"), t("folder")), actionLink("exbatch", t("exbatch")), numericInput("bscale", t("b_scale"), NA, min = .01), sliderInput("bsens", t("sens"), 0, 100, 50, ticks = FALSE), actionButton("brun", t("runall"), class = "primary"), actionButton("bagain", t("again")), p(class = "help", t("again_h"))),
        div(class = "work", uiOutput("bkpi"), uiOutput("cards"), uiOutput("bcharts"))),
      tags$main(id = "p_report", class = "pane split", hidden = NA,
        tags$aside(tags$h1(t("r_head")), textInput("r_title", t("r_title"), ""), textInput("r_author", t("r_author"), ""), textInput("r_site", t("r_site"), ""), textAreaInput("r_notes", t("r_notes"), "", rows = 4), selectInput("r_lang", t("r_lang"), c("Portugu\u00eas" = "pt", English = "en"), selected = l, selectize = FALSE), downloadButton("r_dl", t("r_dl"), icon = NULL, class = "primary"), downloadButton("r_pdf", t("r_pdf"), icon = NULL, class = "btn wide")),
        div(class = "paper", uiOutput("report"))),
      tags$main(id = "p_export", class = "pane", hidden = NA, div(class = "extract", tags$h1(t("e_title")), p(class = "help", t("e_help")), div(class = "choices", id = "what", pick("xlsx", TRUE), pick("csv", TRUE), pick("images", TRUE), pick("crops", FALSE), pick("masks", FALSE), pick("report", TRUE), pick("pdf", TRUE)), uiOutput("e_state"), downloadButton("zip", t("e_btn"), icon = NULL, class = "primary"))),
      tags$script(src = "app.js")))
}

server <- function(input, output, session) {
  lang <- isolate(if (identical(parseQueryString(session$clientData$url_search)$lang, "pt")) "pt" else "en"); t <- function(k) T_(k, lang); num <- function(v, d = 1) ns$lv_num(v, lang, d); word <- function(k) unname(ns$lv_words[[lang]][k])
  qual <- function(s) if (lang == "pt") unname(ns$lv_quality_pt[s]) else s; dot <- function(k) tags$i(class = "dot", style = paste0("background:", ns$lv_pal$class[[k]]))
  S <- reactiveValues(meta = list(), learn = NULL, files = NULL, res = list(), bad = list(), cal = list(), cur = NULL, pts = NULL)
  # names of the open files: basename() stops on NULL, which is the state before any file is chosen
  fn <- function() if (length(S$files)) basename(S$files) else character()
  dir <- tempfile("lepi"); dir.create(dir); session$onSessionEnded(function() unlink(dir, recursive = TRUE)); pre <- paste0("img", session$token); addResourcePath(pre, dir)
  safe <- function(expr) tryCatch(expr, error = function(e) { showNotification(paste0(t("err"), conditionMessage(e)), type = "error", duration = 8); NULL })
  put <- function(from, names) { p <- file.path(dir, make.unique(gsub("[^[:alnum:]._-]", "_", names))); file.copy(from, p, overwrite = TRUE); S$files <- p; S$res <- list(); S$bad <- list(); S$cal <- list(); S$pts <- NULL; S$cur <- basename(p[1]); auto(p); p }
  # scale from the camera, when the file keeps its data; photographs with a ruler teach the scale of an unknown phone
  taught <- function(lens) { d <- S$learn; d <- d[!is.na(d$lens) & d$lens %in% lens & is.finite(d$focus), , drop = FALSE]; if (is.null(d) || nrow(d) < 2) NULL else ns$lv_fit_phone(lens, d$focus, d$s) }
  auto <- function(p) for (f in p) { k <- basename(f); m <- tryCatch(ns$lv_meta(f), error = function(e) NULL); S$meta[[k]] <- m; if (is.null(m)) next; z <- ns$lv_auto(f, taught(m$lens)); if (is.finite(z$px_per_mm)) S$cal[[k]] <- z }
  learn <- function(k, px) { m <- S$meta[[k]]; if (is.null(m) || is.na(m$lens) || !is.finite(m$focus)) return(); i <- magick::image_info(magick::image_read(S$files[fn() == k])[1]); d <- S$learn; if (!is.null(d)) d <- d[d$key != k, , drop = FALSE]
    S$learn <- rbind(d, data.frame(key = k, lens = m$lens, focus = m$focus, s = px / (max(i$width, i$height) / 4032 * m$zoom))); o <- S$files[vapply(fn(), function(n) { q <- S$cal[[n]]; n != k && (is.null(q) || (is.list(q) && !is.null(q$source))) && identical(S$meta[[n]]$lens, m$lens) }, TRUE)]; if (length(o)) { auto(o); recal(basename(o)) } }
  scheme <- function() if (input$scheme != "custom") size_scheme(input$scheme) else size_scheme(suppressWarnings(as.numeric(gsub(",", ".", strsplit(input$limits, ";")[[1]], fixed = TRUE))))
  thr <- function(v = input$sens) { m <- ns$lv_model()$threshold; s <- v / 100; if (s >= .5) m * (1 - s) * 2 + .02 * (s - .5) * 2 else m + (.98 - m) * (.5 - s) * 2 }
  measure <- function(f, boxes = NULL, th = thr()) analyze_larvae(f, calibration = list(S$cal[[basename(f)]]), scheme = scheme(), threshold = th, boxes = boxes, quiet = TRUE)
  process <- function(files, th = thr()) { n <- length(files); withProgress(message = t("working"), value = 0, for (i in seq_len(n)) { k <- basename(files[i]); incProgress(0, detail = sprintf("%d / %d  %s", i, n, k)); S$bad[[k]] <- NULL
      r <- tryCatch(measure(files[i], th = th), error = function(e) conditionMessage(e)); if (is.character(r)) { S$bad[[k]] <- r; S$res[[k]] <- NULL } else S$res[[k]] <- r; incProgress(1 / n) })
    if (length(S$bad) && n == 1) showNotification(paste0(t("err"), S$bad[[1]]), type = "error", duration = 8) }
  observeEvent(input$files, put(input$files$datapath, input$files$name)); observeEvent(input$bfiles, { k <- grepl("\\.(jpe?g|png|tiff?|heic|webp)$", input$bfiles$name, ignore.case = TRUE); req(any(k)); put(input$bfiles$datapath[k], input$bfiles$name[k]) })
  photos <- function() list.files(system.file("extdata", "photos", package = "lepiVisionR"), "jpg$", full.names = TRUE)
  known <- utils::read.csv(system.file("extdata", "photos", "scale.csv", package = "lepiVisionR"))
  scales <- function(k) for (i in intersect(k, known$image)) { j <- known$image == i; S$cal[[i]] <- structure(list(px_per_mm = known$px_per_mm[j], cv = known$cv[j]), class = "larva_calibration") }
  lapply(1:3, function(i) observeEvent(input[[paste0("ex", i)]], { f <- photos()[grepl(c("^1_", "^2_", "^3_")[i], basename(photos()))][1]; p <- put(f, basename(f)); scales(basename(p)); process(p) }))
  observeEvent(input$exbatch, { p <- put(photos(), basename(photos())); scales(basename(p)) })
  observeEvent(input$run, { req(S$files, S$cur); process(S$files[fn() == S$cur]) })
  observeEvent(input$brun, { req(S$files); if (isTRUE(input$bscale > 0)) for (k in fn()) S$cal[[k]] <- input$bscale; process(S$files, thr(input$bsens)) })
  # only the ticked photographs, or the ones that failed or were not processed yet
  observeEvent(input$bagain, { req(S$files); k <- fn(); w <- intersect(unlist(input$ticked), k); if (!length(w)) w <- setdiff(k, names(S$res)); req(length(w)); if (isTRUE(input$bscale > 0)) for (i in w) S$cal[[i]] <- input$bscale; process(S$files[k %in% w], thr(input$bsens)); session$sendCustomMessage("untick", list()) })
  all <- reactive({ k <- intersect(fn(), names(S$res)); if (!length(k)) NULL else ns$lv_merge(S$res[k]) })

  # corrections: measure one photograph again from its boxes
  redo <- function(k, b) { f <- S$files[fn() == k]; old <- S$res[[k]]$results; r <- safe(measure(f, b)); if (is.null(r)) return(); q <- c("x0", "y0", "x1", "y1")
    m <- if (is.null(old)) rep(NA, nrow(r$results)) else match(do.call(paste, r$results[q]), do.call(paste, old[q])); if (!is.null(old)) { r$results$score <- old$score[m]; r$results$source <- ifelse(is.na(m), "manual", old$source[m]) }; S$res[[k]] <- r }
  bx <- function(k) { r <- S$res[[k]]$results; data.frame(image = rep(k, nrow(r)), r[, c("x0", "y0", "x1", "y1")]) }
  observeEvent(input$add_box, { req(S$files, S$cur); b <- as.numeric(unlist(input$add_box[c("x0", "y0", "x1", "y1")])); n <- data.frame(image = S$cur, x0 = b[1], y0 = b[2], x1 = b[3], y1 = b[4]); redo(S$cur, if (is.null(S$res[[S$cur]])) n else rbind(bx(S$cur), n)) })
  observeEvent(input$del_id, { req(S$res[[S$cur]]); redo(S$cur, bx(S$cur)[S$res[[S$cur]]$results$larva_id != input$del_id$id, , drop = FALSE]) })
  observeEvent(input$ruler, S$pts <- as.numeric(unlist(input$ruler[c("x0", "y0", "x1", "y1")])))
  recal <- function(k = names(S$res)) for (n in intersect(k, names(S$res))) redo(n, bx(n))
  observeEvent(input$cal_apply, { req(S$pts, isTRUE(input$ref_mm > 0)); k <- safe(calibrate_image(S$pts, input$ref_mm, input$ref_mm * .01)); req(k); to <- if (isTRUE(input$cal_all)) fn() else S$cur; for (n in to) S$cal[[n]] <- k; recal(to); learn(S$cur, k$px_per_mm) })
  observeEvent(input$cal_clear, { S$cal <- list(); S$pts <- NULL; recal() }); observeEvent(input$scheme, recal(), ignoreInit = TRUE); observeEvent(input$limits, if (input$scheme == "custom") recal(), ignoreInit = TRUE)

  output$pick <- renderUI({ req(length(S$files) > 1); selectInput("img", NULL, fn(), selected = S$cur, selectize = FALSE) })
  observeEvent(input$img, S$cur <- input$img); observeEvent(input$open, { req(input$open$k %in% fn()); S$cur <- input$open$k })
  observe({ req(S$files, S$cur); f <- S$files[fn() == S$cur]; im <- safe(magick::image_orient(magick::image_read(f)[1])); if (is.null(im)) return(); i <- magick::image_info(im); v <- paste0("view_", tools::file_path_sans_ext(S$cur), ".jpg")
    magick::image_write(magick::image_resize(im, "2400x2400>"), file.path(dir, v), format = "jpeg", quality = 90); session$sendCustomMessage("image", list(url = paste0(pre, "/", utils::URLencode(v), "?", as.integer(Sys.time())), w = i$width, h = i$height, key = S$cur)) })
  observe({ req(S$cur); r <- S$res[[S$cur]]; if (is.null(r)) { session$sendCustomMessage("shapes", list(key = S$cur, items = list())); return() }
    d <- r$results; u <- function(px, mm) if (is.na(px)) "-" else if (is.na(mm)) paste(round(px), "px") else paste(num(mm), "mm")
    it <- lapply(seq_len(nrow(d)), function(i) { s <- r$shapes[[d$larva_id[i]]]; list(id = d$larva_id[i], box = as.numeric(d[i, c("x0", "y0", "x1", "y1")]), ok = d$quality[i] == "ok", label = u(d$length_px[i], d$length_mm[i]), contour = if (is.null(s)) list() else unname(round(s$contour, 1)), midline = if (is.null(s)) list() else unname(round(s$midline, 1)),
      rows = list(c(t("cls"), paste0(word(d$size_class[i]), if (!is.na(d$class_probability[i])) sprintf(" (%.0f%%)", 100 * d$class_probability[i]))), c(t("wid"), u(d$width_px[i], d$width_mm[i])), c(t("score"), if (is.na(d$score[i])) t("man") else sprintf("%s, %.0f%%", t("det"), 100 * d$score[i])), c(t("qual"), qual(d$quality[i])))) })
    session$sendCustomMessage("shapes", list(key = S$cur, items = it)) })

  kpis <- function(d, extra = NULL) { z <- ns$lv_lengths(d); un <- paste0(" ", z$unit); box <- function(k, v) div(span(t(k)), tags$b(v)); f <- function(v) num(v, if (z$mm) 1 else 0)
    div(class = "kpi", extra, box("count", nrow(d)), if (length(z$v)) tagList(box("med", paste0(f(stats::median(z$v)), un)), box("range", paste0(f(min(z$v)), if (lang == "pt") " a " else " to ", f(max(z$v)), un))), box("rev", sum(d$quality != "ok"))) }
  charts <- function(x) { d <- x$results; s <- ns$lv_svg_sizes(d, x$scheme, lang); if (!nzchar(s)) return(NULL); div(class = "charts", div(tags$h2(t("dist")), HTML(s)), div(tags$h2(t("comp")), HTML(ns$lv_html_classes(d, x$scheme, lang)))) }
  output$kpi <- renderUI({ req(S$cur, S$res[[S$cur]]); kpis(S$res[[S$cur]]$results) })
  output$lower <- renderUI({ req(S$cur, S$res[[S$cur]]); x <- S$res[[S$cur]]; d <- x$results; if (!nrow(d)) return(NULL); q <- function(px, mm) ifelse(is.na(px), "-", ifelse(is.na(mm), paste(round(px), "px"), paste(num(mm), "mm")))
    tagList(tags$h2(t("results")), div(class = "scroll", tags$table(tags$thead(tags$tr(lapply(c("id", "len", "wid", "cls", "score", "qual"), function(k) tags$th(t(k))))), tags$tbody(lapply(seq_len(nrow(d)), function(i) tags$tr(`data-id` = d$larva_id[i], tabindex = "0", tags$td(d$larva_id[i]), tags$td(tags$b(q(d$length_px[i], d$length_mm[i]))), tags$td(q(d$width_px[i], d$width_mm[i])), tags$td(dot(d$size_class[i]), word(d$size_class[i])), tags$td(if (is.na(d$score[i])) t("man") else sprintf("%.0f%%", 100 * d$score[i])), tags$td(qual(d$quality[i]))))))), charts(x),
      p(class = "help", paste0(t("source"), ": "), if (is.na(x$scheme$url)) x$scheme$source else tags$a(href = x$scheme$url, target = "_blank", rel = "noopener", x$scheme$source))) })
  output$cal_state <- renderUI({ k <- if (!is.null(S$cur)) S$cal[[S$cur]]; v <- if (is.null(k)) NA else if (is.numeric(k)) k else k$px_per_mm; m <- if (!is.null(S$cur)) S$meta[[S$cur]]
    p(class = "help", if (is.na(v)) paste(t("nocal"), if (!is.null(m) && is.finite(m$focus)) t("s_learn") else "") else if (is.list(k) && !is.null(k$source)) sprintf(t("s_focus"), num(v, 2), round(196 * k$cv)) else sprintf(t("scaled"), num(v, 2))) })

  plain <- function(f) { i <- magick::image_resize(magick::image_orient(magick::image_read(f)[1]), "640x640>"); p <- paste0("th_", tools::file_path_sans_ext(basename(f)), ".jpg"); magick::image_write(i, file.path(dir, p), format = "jpeg", quality = 80); paste0(pre, "/", utils::URLencode(p)) }
  output$bkpi <- renderUI({ x <- all(); req(x, length(S$files) > 1); kpis(x$results, tagList(div(span(t("photos")), tags$b(nrow(x$images))), if (length(S$bad)) div(span(t("fails")), tags$b(length(S$bad))))) })
  output$cards <- renderUI({ if (is.null(S$files)) return(div(class = "blank", t("b_empty")))
    tagList(if (!length(S$res)) p(class = "ready", sprintf(t("b_ready"), length(S$files))), div(class = "cards", lapply(S$files, function(f) { k <- basename(f); r <- S$res[[k]]; bad <- S$bad[[k]]; z <- if (!is.null(r)) ns$lv_lengths(r$results)
      src <- if (!is.null(r)) ns$lv_thumb(r, 1, 640) else tryCatch(plain(f), error = function(e) NULL); st <- if (!is.null(bad)) "failed" else if (is.null(r)) "wait" else if (!nrow(r$results)) "zero" else if (any(r$results$quality != "ok")) "review" else "ok"
      div(class = "cell", tags$label(class = "tick", title = t("tick"), tags$input(type = "checkbox", `data-tick` = k, `aria-label` = paste(t("tick"), k))), tags$button(type = "button", class = paste("card", st), `data-open` = k, div(class = "ph", if (!is.null(src)) tags$img(src = src, alt = "")), div(class = "cap", tags$b(k), span(class = "st", t(st)), span(if (!is.null(bad)) bad else if (length(z$v)) paste0(nrow(r$results), " \u00b7 ", num(stats::median(z$v), if (z$mm) 1 else 0), " ", z$unit) else "")))) }))) })
  output$bcharts <- renderUI({ x <- all(); req(x, length(S$files) > 1, nrow(x$results) > 0); tagList(charts(x), tags$h2(t("byimg")), div(class = "wide", HTML(ns$lv_svg_images(x, lang)))) })

  info <- reactive(list(title = input$r_title, author = input$r_author, site = input$r_site, notes = input$r_notes)); info_d <- debounce(info, 700)
  output$report <- renderUI({ x <- all(); if (is.null(x)) return(div(class = "blank", t("r_empty"))); tags$iframe(id = "doc", title = t("tab3"), srcdoc = ns$lv_report(x, input$r_lang, info_d())) })
  output$r_dl <- downloadHandler(function() if (input$r_lang == "pt") "relatorio_lagartas.html" else "caterpillar_report.html", function(file) { x <- all(); req(x); writeLines(enc2utf8(ns$lv_report(x, input$r_lang, info())), file, useBytes = TRUE) })
  output$r_pdf <- downloadHandler(function() if (input$r_lang == "pt") "relatorio_lagartas.pdf" else "caterpillar_report.pdf", function(file) { x <- all(); req(x); ns$lv_pdf(x, file, input$r_lang, info()) }, "application/pdf")
  output$e_state <- renderUI({ x <- all(); if (is.null(x)) p(class = "help", t("e_empty")) else p(class = "ready", sprintf("%d %s, %d %s", nrow(x$images), tolower(t("photos")), nrow(x$results), tolower(t("count")))) })
  output$zip <- downloadHandler("lepivisionr.zip", function(file) { x <- all(); req(x); w <- if (is.null(input$what)) c("xlsx", "csv", "images", "report", "pdf") else input$what; req(length(w)); o <- tempfile("out"); on.exit(unlink(o, recursive = TRUE)); export_results(x, o, w, input$r_lang, info()); zip::zip(file, list.files(o), root = o) })
  outputOptions(output, "cards", suspendWhenHidden = TRUE); for (k in c("r_dl", "r_pdf", "zip")) outputOptions(output, k, suspendWhenHidden = FALSE)
}
shinyApp(ui, server)
