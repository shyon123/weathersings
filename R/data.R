#' Daily temperature forecasts for 12 US cities
#'
#' @format A data frame with 84 rows and 6 columns:
#' \describe{
#'   \item{date}{Forecast date (Date).}
#'   \item{high}{Daily high temperature (degrees Celsius).}
#'   \item{low}{Daily low temperature (degrees Celsius).}
#'   \item{city}{City name.}
#'   \item{state}{US state.}
#'   \item{swing}{High minus low (degrees Celsius).}
#' }
#' @source Open-Meteo Geocoding and Forecast APIs, <https://open-meteo.com/>, retrieved 2026-11-15.
"forecasts"