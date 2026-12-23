devtools::load_all()

cities <- c("Berkeley", "Phoenix", "Denver", "Chicago", "New York", "Miami",
            "Seattle", "Las Vegas", "Salt Lake City", "Boston", "Houston", "Minneapolis")

# Look up each city's coordinates from the Open-Meteo Geocoding API
geocode <- function(city) {
  res <- httr2::request("https://geocoding-api.open-meteo.com/v1/search") |>
    httr2::req_url_query(name = city, count = 1, countryCode = "US") |>
    httr2::req_perform() |>
    httr2::resp_body_json(simplifyVector = TRUE)
  res$results[, c("name", "admin1", "latitude", "longitude")]
}

places <- lapply(cities, geocode) |>
  dplyr::bind_rows()

# Get a 7-day forecast for each place
forecasts <- lapply(seq_len(nrow(places)), function(i) {
  f <- get_forecast(places$latitude[i], places$longitude[i], days = 7)
  f$city <- places$name[i]
  f$state <- places$admin1[i]
  f
}) |>
  dplyr::bind_rows()

forecasts$swing <- forecasts$high - forecasts$low

usethis::use_data(forecasts, overwrite = TRUE)