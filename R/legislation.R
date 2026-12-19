#' Laws in effect in a given year
#'
#' Selects the rows of the RAND State Firearm Law Database (`gunleg`) that
#' describe a provision in force in a given calendar year. A provision is in
#' effect in year `year` when its effective year is on or before `year` and it
#' has not been superseded by then (`Supersession.Date.Year` is `NA` or later
#' than `year`). Rows that record a repeal describe the absence of a law, so
#' they are dropped unless `include_repeals = TRUE`. RAND also records
#' federal provisions (for example the 1994 Brady Act and the 1994-2004
#' federal assault weapons ban) as a row in every state; these are identified
#' by the word "federal" in `Law.Class.Subtype` and are dropped unless
#' `include_federal = TRUE`, so that by default only state legislation is
#' counted.
#'
#' @param laws a data.frame with the structure of `gunleg`.
#' @param year a single calendar year.
#' @param include_repeals logical; keep rows whose `Type.of.Change` is
#'   `"Repeal"`. Defaults to `FALSE`.
#' @param include_federal logical; keep rows that record federal provisions.
#'   Defaults to `FALSE`.
#' @return the subset of `laws` in effect in `year`, with an added `year`
#'   column.
#' @examples
#' data("gunleg", package = "finalproject")
#' in2024 <- laws_in_effect(gunleg, 2024)
#' table(in2024$Effect)
#' @export
laws_in_effect <- function(laws, year, include_repeals = FALSE,
                           include_federal = FALSE) {
  stopifnot(is.data.frame(laws), length(year) == 1, is.numeric(year))
  eff <- laws$Effective.Date.Year
  sup <- laws$Supersession.Date.Year
  keep <- !is.na(eff) & eff <= year & (is.na(sup) | sup > year)
  if (!include_repeals) keep <- keep & laws$Type.of.Change != "Repeal"
  if (!include_federal) keep <- keep & !is_federal(laws)
  out <- laws[keep, , drop = FALSE]
  out$year <- rep(year, nrow(out))
  out
}

#' State-year panel of firearm-law restrictiveness
#'
#' For every state (including the District of Columbia) and every year in
#' `years`, counts the restrictive and permissive provisions in effect and
#' forms a net restrictiveness index (restrictive minus permissive), using
#' the direction recorded by RAND in the `Effect` column.
#'
#' @param laws a data.frame with the structure of `gunleg`.
#' @param years an integer vector of calendar years.
#' @param classes optional character vector of `Law.Class` values; when given,
#'   only provisions in these classes are counted.
#' @param include_federal logical, passed to [laws_in_effect()].
#' @return a data.frame with one row per state-year and columns `state`,
#'   `abb` (postal abbreviation), `year`, `n_restrictive`, `n_permissive` and
#'   `net_index`.
#' @examples
#' data("gunleg", package = "finalproject")
#' p <- restrictiveness_panel(gunleg, 2020:2024)
#' head(p)
#' @export
restrictiveness_panel <- function(laws, years, classes = NULL,
                                  include_federal = FALSE) {
  if (!is.null(classes)) laws <- laws[laws$Law.Class %in% classes, , drop = FALSE]
  states <- unique(laws[, c("State", "State.Postal.Abbreviation")])
  states <- states[order(states$State), ]
  pieces <- lapply(years, function(y) {
    inforce <- laws_in_effect(laws, y, include_federal = include_federal)
    n_r <- tapply(inforce$Effect == "Restrictive", inforce$State, sum)
    n_p <- tapply(inforce$Effect == "Permissive", inforce$State, sum)
    data.frame(
      state = states$State,
      abb = states$State.Postal.Abbreviation,
      year = y,
      n_restrictive = as.integer(ifelse(is.na(n_r[states$State]), 0, n_r[states$State])),
      n_permissive = as.integer(ifelse(is.na(n_p[states$State]), 0, n_p[states$State]))
    )
  })
  out <- do.call(rbind, pieces)
  out$net_index <- out$n_restrictive - out$n_permissive
  rownames(out) <- NULL
  out
}

#' Identify rows that record federal provisions
#'
#' @param laws a data.frame with the structure of `gunleg`.
#' @return a logical vector, `TRUE` where `Law.Class.Subtype` mentions
#'   "federal".
#' @examples
#' data("gunleg", package = "finalproject")
#' sum(is_federal(gunleg))
#' @export
is_federal <- function(laws) {
  grepl("federal", laws$Law.Class.Subtype, ignore.case = TRUE)
}

#' State by law-class matrix of net restrictiveness
#'
#' For a single year, cross-tabulates the provisions in effect by state and
#' `Law.Class`, scoring each restrictive provision +1 and each permissive
#' provision -1. The result is suitable for principal component analysis of
#' state legislative profiles.
#'
#' @param laws a data.frame with the structure of `gunleg`.
#' @param year a single calendar year.
#' @return a numeric matrix with one row per state (named by postal
#'   abbreviation) and one column per law class.
#' @examples
#' data("gunleg", package = "finalproject")
#' m <- law_class_matrix(gunleg, 2024)
#' dim(m)
#' @export
law_class_matrix <- function(laws, year) {
  inforce <- laws_in_effect(laws, year)
  score <- ifelse(inforce$Effect == "Restrictive", 1, -1)
  states <- sort(unique(laws$State.Postal.Abbreviation))
  classes <- sort(unique(laws$Law.Class))
  m <- tapply(score,
              list(factor(inforce$State.Postal.Abbreviation, levels = states),
                   factor(inforce$Law.Class, levels = classes)),
              sum)
  m[is.na(m)] <- 0
  unclass(m)
}

#' Census region for US states and the District of Columbia
#'
#' Wraps [datasets::state.region] and adds the District of Columbia, which
#' the Census Bureau places in the South region.
#'
#' @param abb character vector of postal abbreviations.
#' @return a factor of census regions.
#' @examples
#' state_region(c("MA", "TX", "DC"))
#' @export
state_region <- function(abb) {
  reg <- as.character(datasets::state.region)[match(abb, datasets::state.abb)]
  reg[abb == "DC"] <- "South"
  factor(reg, levels = levels(datasets::state.region))
}
