#' Get a daily temperature forecast
#'
#' @param latitude Latitude in decimal degrees.
#' @param longitude Longitude in decimal degrees.
#' @param days Number of forecast days (1 to 16).
#' @returns A data frame with columns `date` (Date), `high`, and `low` (numeric).
#' @examples
#' \dontrun{
#' get_forecast(37.87, -122.27)
#' }
#' @export
get_forecast <- function(latitude, longitude, days = 7) {
  if (!is.numeric(latitude) || length(latitude) != 1) {
    stop("`latitude` must be a single number.", call. = FALSE)
  }
  if (!is.numeric(longitude) || length(longitude) != 1) {
    stop("`longitude` must be a single number.", call. = FALSE)
  }
  if (!is.numeric(days) || length(days) != 1 || days < 1 || days > 16) {
    stop("`days` must be a single number between 1 and 16.", call. = FALSE)
  }
  body <- httr2::request("https://api.open-meteo.com/v1/forecast") |>
    httr2::req_url_query(
      latitude = latitude,
      longitude = longitude,
      daily = "temperature_2m_max,temperature_2m_min",
      timezone = "auto",
      forecast_days = days
    ) |>
    httr2::req_perform() |>
    httr2::resp_body_json(simplifyVector = TRUE)

  tibble::tibble(
    date = as.Date(body$daily$time),
    high = body$daily$temperature_2m_max,
    low = body$daily$temperature_2m_min
  )
}

#' Plot a forecast
#'
#' @param data Output of `get_forecast()`.
#' @param column Which column to plot: "high" or "low".
#' @returns A ggplot object.
#' @examples
#' \dontrun{
#' plot_forecast(get_forecast(37.87, -122.27), "high")
#' }
#' @export
#' @importFrom ggplot2 .data
plot_forecast <- function(data, column = "high") {
  if (!is.character(column) || length(column) != 1 || !column %in% names(data)) {
    stop("`column` must be the name of one column in `data`.", call. = FALSE)
  }
  ggplot2::ggplot(data, ggplot2::aes(x = .data$date, y = .data[[column]])) +
    ggplot2::geom_line()
}
