library(shiny)
library(LepiVisionR)

tr <- list(
  tagline = c("Caterpillar size from photographs", "Tamanho de lagartas por fotografia"),
  upload = c("Photographs", "Fotografias"), browse = c("Choose files", "Escolher arquivos"), none = c("JPG, PNG, TIFF or HEIC", "JPG, PNG, TIFF ou HEIC"),
  example = c("Use the example", "Usar o exemplo"), run = c("Analyse", "Analisar"), scheme = c("Size classes", "Classes de tamanho"),
  grdc = c("Small, medium, large (7 / 23 mm)", "Pequena, média, grande (7 / 23 mm)"), embrapa = c("Small, large (15 mm, Embrapa)", "Pequena, grande (15 mm, Embrapa)"),
  custom = c("My own limits", "Meus limites"), lim = c("Limits in mm, separated by a comma", "Limites em mm, separados por vírgula"),
  cal = c("Scale", "Escala"), calhelp = c("Press the ruler button on the image, click the two ends of an object of known size next to the caterpillar, then enter its size.",
    "Aperte o botão da régua na imagem, clique nas duas pontas de um objeto de tamanho conhecido ao lado da lagarta e informe o tamanho."),
  mm = c("Real size (mm)", "Tamanho real (mm)"), apply = c("Apply scale", "Aplicar escala"), clear = c("Remove scale", "Remover escala"),
  allim = c("Use for all images", "Usar em todas as imagens"), sens = c("Detection sensitivity", "Sensibilidade da detecção"),
  count = c("Caterpillars", "Lagartas"), mean = c("Mean length", "Comprimento médio"), range = c("Range", "Mínimo e máximo"), rev = c("To review", "Para revisar"),
  image = c("Image", "Imagem"), results = c("Measurements", "Medidas"), export = c("Export", "Exportar"), dl = c("Download results (ZIP)", "Baixar resultados (ZIP)"),
  empty = c("Add photographs to start.", "Adicione fotografias para começar."), nocal = c("No scale: lengths in pixels.", "Sem escala: comprimentos em pixels."),
  scaled = c("Scale: %.2f px/mm", "Escala: %.2f px/mm"), absent = c("No detection here is not proof that there is no caterpillar.", "Região sem detecção não garante ausência de lagarta."),
  id = c("ID", "ID"), len = c("Length", "Comprimento"), wid = c("Width", "Largura"), cls = c("Size", "Tamanho"), score = c("Score", "Confiança"), qual = c("Quality", "Qualidade"),
  det = c("Automatic", "Automática"), man = c("Manual", "Manual"), source = c("Source of the limits", "Fonte dos limites"), working = c("Analysing", "Analisando"),
  err = c("Could not analyse: ", "Não foi possível analisar: "), privacy = c("Images stay on this computer.", "As imagens ficam neste computador."),
  masks = c("Outlines", "Contornos"), lines = c("Midlines", "Linhas de medida"), fill = c("Fill", "Preenchimento"),
  t_add = c("Add a caterpillar: drag a box", "Incluir lagarta: arraste uma caixa"), t_del = c("Remove the selected caterpillar", "Excluir a lagarta selecionada"),
  t_rule = c("Ruler: click two points", "Régua: clique em dois pontos"), t_fit = c("Fit to window", "Ajustar à janela"), t_in = c("Zoom in", "Ampliar"), t_out = c("Zoom out", "Reduzir"),
  t_orig = c("Hold to see the original", "Segure para ver a original"), hist = c("Length distribution", "Distribuição dos comprimentos"))
cls_pt <- c(small = "pequena", medium = "média", large = "grande", undetermined = "indeterminada", "not calibrated" = "sem escala", "check outline" = "revisar contorno")
qual_pt <- c(ok = "ok", "check: outline reaches the box" = "revisar: contorno toca a caixa", "check: body curled on itself or poor outline" = "revisar: corpo enrolado ou contorno ruim",
  "check: irregular outline" = "revisar: contorno irregular", "check: too few pixels" = "revisar: poucos pixels", "not measured" = "não medida")
T_ <- function(k, l) unname(tr[[k]][if (identical(l, "pt")) 2 else 1])
cl_ <- function(v, l) if (identical(l, "pt")) unname(cls_pt[v]) else v
ql_ <- function(v, l) if (identical(l, "pt")) unname(qual_pt[v]) else v
icon_ <- function(d) HTML(sprintf("<svg viewBox='0 0 24 24' width='18' height='18' fill='none' stroke='currentColor' stroke-width='1.6' stroke-linecap='round' stroke-linejoin='round'>%s</svg>", d))
ic <- list(add = "<rect x='4' y='4' width='16' height='16' rx='2' stroke-dasharray='3 3'/><path d='M12 9v6M9 12h6'/>", del = "<path d='M5 7h14M10 7V5h4v2M7 7l1 12h8l1-12'/>",
  rule = "<rect x='2.5' y='8.5' width='19' height='7' rx='1'/><path d='M7 8.5v3M11 8.5v4M15 8.5v3M19 8.5v3'/>", fit = "<path d='M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5'/>",
  zin = "<path d='M12 6v12M6 12h12'/>", zout = "<path d='M6 12h12'/>", eye = "<path d='M2.5 12S6 5.5 12 5.5 21.5 12 21.5 12 18 18.5 12 18.5 2.5 12 2.5 12z'/><circle cx='12' cy='12' r='2.6'/>")

ui <- function(req) {
  l <- if (identical(parseQueryString(req$QUERY_STRING)$lang, "pt")) "pt" else "en"; t <- function(k) T_(k, l)
  btn <- function(id, k, d) tags$button(id = id, type = "button", class = "tool", title = t(k), `aria-label` = t(k), icon_(d))
  tags$html(lang = l, tags$head(tags$meta(name = "viewport", content = "width=device-width, initial-scale=1"), tags$title("LepiVisionR"),
      tags$link(rel = "stylesheet", href = "app.css")),
    tags$body(`data-lang` = l, bootstrapLib(),
      tags$header(div(class = "brand", tags$b("LepiVisionR"), span(t("tagline"))),
        tags$nav(tags$a(href = "?lang=en", class = if (l == "en") "on", "EN"), tags$a(href = "?lang=pt", class = if (l == "pt") "on", "PT"))),
      tags$main(
        tags$aside(
          fileInput("files", t("upload"), multiple = TRUE, accept = c("image/*", ".heic", ".tif", ".tiff"), buttonLabel = t("browse"), placeholder = t("none")),
          actionLink("example", t("example")),
          selectInput("scheme", t("scheme"), stats::setNames(c("grdc", "embrapa", "custom"), c(t("grdc"), t("embrapa"), t("custom"))), selectize = FALSE),
          conditionalPanel("input.scheme=='custom'", textInput("limits", t("lim"), "10, 20")),
          sliderInput("sens", t("sens"), 0, 100, 50, ticks = FALSE), actionButton("run", t("run"), class = "primary"),
          tags$section(tags$h2(t("cal")), p(class = "help", t("calhelp")), numericInput("ref_mm", t("mm"), NA, min = .1),
            checkboxInput("cal_all", t("allim"), FALSE), div(class = "row2", actionButton("cal_apply", t("apply")), actionButton("cal_clear", t("clear"))), uiOutput("cal_state")),
          tags$section(tags$h2(t("export")), downloadButton("zip", t("dl"), icon = NULL)), p(class = "help", t("privacy"))),
        div(class = "work", uiOutput("kpi"),
          div(class = "bar", uiOutput("pick", inline = TRUE), div(class = "tools", btn("t_in", "t_in", ic$zin), btn("t_out", "t_out", ic$zout), btn("t_fit", "t_fit", ic$fit),
              btn("t_orig", "t_orig", ic$eye), btn("t_rule", "t_rule", ic$rule), btn("t_add", "t_add", ic$add), btn("t_del", "t_del", ic$del))),
          div(id = "viewer", tabindex = "0", tags$canvas(id = "cv"), div(id = "tip"), div(id = "blank", t("empty"))),
          div(class = "layers", tags$label(tags$input(type = "checkbox", id = "l_mask", checked = NA), t("masks")), tags$label(tags$input(type = "checkbox", id = "l_line", checked = NA), t("lines")),
            tags$label(t("fill"), tags$input(type = "range", id = "l_fill", min = 0, max = 100, value = 25)), span(class = "help", t("absent"))),
          div(class = "lower", div(tags$h2(t("results")), uiOutput("table"), uiOutput("src")), div(tags$h2(t("hist")), plotOutput("hist", height = 210))))),
      tags$script(src = "app.js")))
}

server <- function(input, output, session) {
  lang <- isolate(if (identical(parseQueryString(session$clientData$url_search)$lang, "pt")) "pt" else "en"); t <- function(k) T_(k, lang)
  S <- reactiveValues(files = NULL, res = NULL, cal = list(), cur = NULL, pts = NULL)
  dir <- tempfile("lepi"); dir.create(dir); session$onSessionEnded(function() unlink(dir, recursive = TRUE)); addResourcePath(paste0("img", session$token), dir)
  observeEvent(input$files, { nm <- make.unique(gsub("[^[:alnum:]._-]", "_", input$files$name)); p <- file.path(dir, nm); file.copy(input$files$datapath, p, overwrite = TRUE); load_files(p) })
  observeEvent(input$example, { f <- system.file("extdata", "example_larvae.png", package = "LepiVisionR"); p <- file.path(dir, basename(f)); file.copy(f, p, overwrite = TRUE)
    load_files(p); S$cal[[basename(p)]] <- 10; analyse() })
  load_files <- function(p) { S$files <- p; S$res <- NULL; S$cal <- list(); S$cur <- basename(p[1]) }
  scheme <- function() { if (input$scheme != "custom") return(size_scheme(input$scheme))
    size_scheme(as.numeric(strsplit(input$limits, "[,;]")[[1]])) }
  thr <- function() { m <- LepiVisionR:::lv_default_model$threshold; s <- input$sens / 100; if (s >= .5) m * (1 - s) * 2 + .02 * (s - .5) * 2 else m + (.98 - m) * (.5 - s) * 2 }
  safe <- function(expr) tryCatch(expr, error = function(e) { showNotification(paste0(t("err"), conditionMessage(e)), type = "error", duration = 8); NULL })
  measure <- function(files, boxes = NULL) analyze_larvae(files, calibration = lapply(files, function(f) S$cal[[basename(f)]]), scheme = scheme(), threshold = thr(), boxes = boxes, quiet = TRUE)
  analyse <- function() { req(S$files); withProgress(message = t("working"), { R <- list()
      for (i in seq_along(S$files)) { r <- safe(measure(S$files[i])); if (!is.null(r)) R[[basename(S$files[i])]] <- r; incProgress(1 / length(S$files), detail = basename(S$files[i])) } }); S$res <- R }
  observeEvent(input$run, analyse())
  cur <- reactive({ req(S$res, S$cur); S$res[[S$cur]] })
  all_rows <- reactive({ if (!length(S$res)) return(NULL); do.call(rbind, lapply(S$res, function(r) r$results)) })
  # corrections: redo the measurement of one image from its boxes
  redo <- function(b) { f <- S$files[basename(S$files) == S$cur]; old <- S$res[[S$cur]]$results
    r <- safe(measure(f, b)); if (is.null(r)) return(); k <- match(paste(r$results$x0, r$results$y0, r$results$x1, r$results$y1), paste(old$x0, old$y0, old$x1, old$y1))
    r$results$score <- old$score[k]; r$results$source <- ifelse(is.na(k), "manual", old$source[k]); S$res[[S$cur]] <- r }
  bx <- function() { r <- S$res[[S$cur]]$results; data.frame(image = rep(S$cur, nrow(r)), r[, c("x0", "y0", "x1", "y1")]) }
  observeEvent(input$add_box, { req(S$files, S$cur); if (is.null(S$res)) S$res <- list(); b <- as.numeric(unlist(input$add_box[c("x0", "y0", "x1", "y1")]))
    n <- data.frame(image = S$cur, x0 = b[1], y0 = b[2], x1 = b[3], y1 = b[4]); redo(if (is.null(S$res[[S$cur]])) n else rbind(bx(), n)) })
  observeEvent(input$del_id, { req(S$res[[S$cur]]); b <- bx(); redo(b[S$res[[S$cur]]$results$larva_id != input$del_id$id, , drop = FALSE]) })
  observeEvent(input$ruler, S$pts <- as.numeric(unlist(input$ruler[c("x0", "y0", "x1", "y1")])))
  recal <- function() for (n in names(S$res)) { keep <- S$cur; S$cur <- n; redo(bx()); S$cur <- keep }
  observeEvent(input$cal_apply, { req(S$pts, input$ref_mm > 0); k <- safe(calibrate_image(S$pts, input$ref_mm, input$ref_mm * .01)); req(k)
    for (n in if (isTRUE(input$cal_all)) basename(S$files) else S$cur) S$cal[[n]] <- k; recal() })
  observeEvent(input$cal_clear, { S$cal <- list(); S$pts <- NULL; recal() })
  observeEvent(input$scheme, if (length(S$res)) recal(), ignoreInit = TRUE); observeEvent(input$limits, if (length(S$res) && input$scheme == "custom") safe(recal()), ignoreInit = TRUE)
  output$pick <- renderUI({ req(S$files); selectInput("img", NULL, basename(S$files), selected = isolate(S$cur), selectize = FALSE) })
  observeEvent(input$img, S$cur <- input$img)
  observe({ req(S$files, S$cur); f <- S$files[basename(S$files) == S$cur]; v <- file.path(dir, paste0("view_", tools::file_path_sans_ext(S$cur), ".jpg"))
    im <- safe(magick::image_orient(magick::image_read(f)[1])); req(im); i <- magick::image_info(im)
    if (!file.exists(v)) magick::image_write(magick::image_resize(im, "2400x2400>"), v, format = "jpeg", quality = 90)
    session$sendCustomMessage("image", list(url = paste0("img", session$token, "/", utils::URLencode(basename(v))), w = i$width, h = i$height, key = S$cur)) })
  observe({ req(S$cur); r <- S$res[[S$cur]]; if (is.null(r)) { session$sendCustomMessage("shapes", list(key = S$cur, items = list())); return() }
    d <- r$results; u <- function(px, mm) if (is.na(px)) "-" else if (is.na(mm)) paste(round(px), "px") else paste(format(round(mm, 1), nsmall = 1), "mm")
    it <- lapply(seq_len(nrow(d)), function(i) { s <- r$shapes[[d$larva_id[i]]]; list(id = d$larva_id[i], box = as.numeric(d[i, c("x0", "y0", "x1", "y1")]), ok = d$quality[i] == "ok",
      contour = if (is.null(s)) list() else unname(round(s$contour, 1)), midline = if (is.null(s)) list() else unname(round(s$midline, 1)),
      rows = list(c(t("score"), if (is.na(d$score[i])) t("man") else sprintf("%s %.0f%%", t("det"), 100 * d$score[i])), c(t("len"), u(d$length_px[i], d$length_mm[i])), c(t("wid"), u(d$width_px[i], d$width_mm[i])),
        c(t("cls"), paste0(cl_(d$size_class[i], lang), if (!is.na(d$class_probability[i])) sprintf(" (%.0f%%)", 100 * d$class_probability[i]))), c(t("qual"), ql_(d$quality[i], lang)), c(t("source"), r$scheme$source))) })
    session$sendCustomMessage("shapes", list(key = S$cur, items = it)) })
  output$table <- renderUI({ d <- all_rows(); if (is.null(d) || !nrow(d)) return(p(class = "help", if (is.null(d)) t("empty") else t("absent")))
    q <- function(px, mm) ifelse(is.na(px), "-", ifelse(is.na(mm), paste(round(px), "px"), paste(format(round(mm, 1), nsmall = 1, trim = TRUE), "mm")))
    div(class = "scroll", tags$table(tags$thead(tags$tr(lapply(c("id", "len", "wid", "cls", "score", "qual"), function(k) tags$th(t(k))))),
      tags$tbody(lapply(seq_len(nrow(d)), function(i) tags$tr(`data-id` = d$larva_id[i], `data-img` = d$image[i], tabindex = "0", tags$td(d$larva_id[i]), tags$td(q(d$length_px[i], d$length_mm[i])), tags$td(q(d$width_px[i], d$width_mm[i])),
        tags$td(cl_(d$size_class[i], lang)), tags$td(if (is.na(d$score[i])) t("man") else sprintf("%.0f%%", 100 * d$score[i])), tags$td(ql_(d$quality[i], lang))))))) })
  output$src <- renderUI({ req(length(S$res), S$res[[1]]); s <- S$res[[1]]$scheme; req(s, length(s$url)); p(class = "help", t("source"), ": ", if (is.na(s$url)) s$source else tags$a(href = s$url, target = "_blank", rel = "noopener", s$source)) })
  output$cal_state <- renderUI({ k <- if (!is.null(S$cur)) S$cal[[S$cur]]; p(class = "help", if (is.null(k)) t("nocal") else sprintf(t("scaled"), if (is.numeric(k)) k else k$px_per_mm)) })
  output$kpi <- renderUI({ d <- all_rows(); if (is.null(d)) return(NULL); ok <- d[d$quality == "ok", ]; mm <- nrow(ok) && !anyNA(ok$length_mm); v <- if (mm) ok$length_mm else ok$length_px; un <- if (mm) " mm" else " px"
    f <- function(z) if (mm) format(round(z, 1), nsmall = 1) else round(z); box <- function(k, z) div(span(t(k)), tags$b(z))
    div(class = "kpi", box("count", nrow(d)), box("mean", if (nrow(ok)) paste0(f(mean(v)), un) else "-"), box("range", if (nrow(ok)) paste0(f(min(v)), " - ", f(max(v)), un) else "-"), box("rev", sum(d$quality != "ok"))) })
  output$hist <- renderPlot({ d <- all_rows(); req(d); d <- d[d$quality == "ok", ]; req(nrow(d)); mm <- !anyNA(d$length_mm); v <- sort(if (mm) d$length_mm else d$length_px); lim <- if (mm) S$res[[1]]$scheme$limits
    par(mar = c(3.4, 0.6, 0.6, 0.6), mgp = c(2, .5, 0), fg = "#94A3B8", col.axis = "#475569", col.lab = "#334155", bg = "transparent"); b <- pretty(c(0, v), 12); n <- cut(v, b, labels = FALSE); y <- ave(v, n, FUN = seq_along)
    plot(v, y, xlim = range(b), ylim = c(.3, max(4, y) + .6), pch = 21, cex = 1.5, col = "#FFFFFF", bg = "#2563EB", yaxt = "n", ylab = "", xlab = if (mm) "mm" else "px", bty = "n", tcl = -.2)
    abline(v = lim, col = "#059669", lty = 3) }, bg = "transparent", res = 96)
  output$zip <- downloadHandler("lepivisionr_results.zip", function(file) { req(length(S$res)); o <- tempfile(); dir.create(o); utils::write.csv(all_rows(), file.path(o, "larvae.csv"), row.names = FALSE)
    for (n in names(S$res)) export_results(S$res[[n]], file.path(o, tools::file_path_sans_ext(n))); old <- setwd(o); on.exit(setwd(old)); zip::zipr(file, list.files(".", full.names = TRUE)) })
}
shinyApp(ui, server)
