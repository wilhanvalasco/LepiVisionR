#' Size-class schemes
#'
#' Limits are taken from published extension guides. `"embrapa"` splits larvae
#' at 15 mm, the limit used for soybean scouting in Brazil. `"grdc"` gives
#' small, medium and large classes defined for *Helicoverpa* and is offered as
#' an operational scale for other larvae, not as an instar key.
#'
#' @param scheme `"grdc"`, `"embrapa"`, or a numeric vector with one or two
#'   increasing limits in millimetres (user-defined).
#' @return A list with the limits, labels, source and origin.
#' @examples
#' size_scheme("embrapa")
#' size_scheme(c(10, 20))$source
#' @export
size_scheme <- function(scheme = c("grdc", "embrapa")) {
  if (is.numeric(scheme)) {
    if (!length(scheme) %in% 1:2 || anyNA(scheme) || any(scheme <= 0) || is.unsorted(scheme, strictly = TRUE))
      stop("Custom limits must be one or two increasing positive numbers (mm).", call. = FALSE)
    return(structure(list(name = "custom", limits = scheme, origin = "user",
      labels = if (length(scheme) == 1) c("small", "large") else c("small", "medium", "large"),
      source = "User-defined limits, not from the literature", url = NA_character_), class = "larva_scheme"))
  }
  scheme <- match.arg(scheme)
  s <- if (scheme == "embrapa") list(name = "embrapa", limits = 15, labels = c("small", "large"), origin = "literature",
      source = "Embrapa Soja, MIP-Soja (small: up to 1.5 cm; large: above 1.5 cm)",
      url = "https://www.infoteca.cnptia.embrapa.br/infoteca/bitstream/doc/968318/1/folderhelicoverpabaixa.pdf")
    else list(name = "grdc", limits = c(7.5, 23.5), labels = c("small", "medium", "large"), origin = "literature",
      source = "GRDC GrowNotes, Helicoverpa size categories (small up to 7 mm; medium 8-23 mm; large 24 mm or more)",
      url = "https://grdc.com.au/__data/assets/pdf_file/0031/369526/GrowNote-Faba-Bean-North-7-Insect-control.pdf")
  structure(s, class = "larva_scheme")
}

#' Class and class probabilities given a length and its standard error (mm)
#' @noRd
lv_classify <- function(mm, se, scheme, min_prob = 0.8) {
  lim <- c(0, scheme$limits, Inf); n <- length(mm)
  P <- vapply(seq_along(scheme$labels), function(k)
    ifelse(is.na(mm), NA_real_, stats::pnorm(lim[k + 1], mm, pmax(se, 1e-6)) -
             (if (k == 1) 0 else stats::pnorm(lim[k], mm, pmax(se, 1e-6)))), numeric(n))
  P <- matrix(P, n); b <- max.col(replace(P, is.na(P), 0), ties.method = "first"); p <- P[cbind(seq_len(n), b)]
  cl <- scheme$labels[b]; cl[is.na(p)] <- "not calibrated"; cl[!is.na(p) & p < min_prob] <- "undetermined"
  data.frame(size_class = cl, class_probability = round(p, 3), stringsAsFactors = FALSE)
}
