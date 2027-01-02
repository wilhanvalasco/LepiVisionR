app_in <- function() {
  e <- new.env(parent = globalenv()); d <- system.file("shiny", "app", package = "lepiVisionR"); old <- setwd(d); on.exit(setwd(old))
  # before R 4.5 basename(NULL) was an error; the same rule is used here in every version
  e$basename <- function(path) { if (!is.character(path)) stop("a character vector argument expected"); base::basename(path) }
  source("app.R", local = e, encoding = "UTF-8")$value
}
test_that("the application opens with no photograph and measures an example", {
  skip_if_not_installed("shiny"); skip_if_not_installed("zip"); app <- app_in()
  shiny::testServer(app, {
    session$setInputs(scheme = "grdc", sens = 50, bsens = 50, r_lang = "en", r_title = "", r_author = "", r_site = "", r_notes = "")
    expect_match(output$e_state$html, "first"); expect_match(output$report$html, "first analysis"); expect_match(output$cards$html, "Choose the files")
    expect_error(output$bkpi, class = "shiny.silent.error")
    skip_on_cran()
    session$setInputs(ex1 = 1); expect_match(output$kpi$html, "kpi"); expect_match(output$e_state$html, "1 photo")
  })
})
