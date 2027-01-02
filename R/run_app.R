#' Open the lepiVisionR application
#'
#' Local, bilingual (English and Portuguese) interface: upload photographs,
#' inspect and correct detections, calibrate, classify by size and export.
#' Images stay on your computer.
#'
#' @param launch.browser,port Passed to [shiny::runApp()].
#' @param max_upload_mb Maximum upload size, in megabytes.
#' @return Called for its side effect.
#' @examples
#' if (interactive()) run_app()
#' @export
run_app <- function(launch.browser = TRUE, port = NULL, max_upload_mb = 300) {
  need <- c("shiny", "zip"); need <- need[!vapply(need, requireNamespace, logical(1), quietly = TRUE)]
  if (length(need)) stop("The application needs: install.packages(c(", paste0("\"", need, "\"", collapse = ", "), "))", call. = FALSE)
  old <- options(shiny.maxRequestSize = max_upload_mb * 1024^2); on.exit(options(old), add = TRUE)
  a <- list(appDir = system.file("shiny", "app", package = "lepiVisionR"), launch.browser = launch.browser)
  if (!is.null(port)) a$port <- port
  do.call(shiny::runApp, a)
}
