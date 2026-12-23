# weathersings
Shyon Ganguly

## Overview

`weathersings` gets daily temperature forecasts from the free
[Open-Meteo](https://open-meteo.com/) Forecast API as tidy data frames
and plots them. It answers: which US cities have the biggest daily
temperature swing (high minus low) over a week?

## Installation

``` r
remotes::install_github("shyon123/weathersings")
```

Open-Meteo needs no API key.

## Usage

`get_forecast()` returns one row per day, with `date`, `high`, and `low`
(degrees Celsius):

``` r
get_forecast(37.87, -122.27, days = 3)
```

      date        high   low
      <date>     <dbl> <dbl>
    1 2026-11-16  13.7   8.5
    2 2026-11-17  13.6   7.7
    3 2026-11-18  14.2  10  

`plot_forecast()` plots the `high` or `low` column over time:

``` r
plot_forecast(subset(forecasts, city == "Berkeley"), "high")
```

![Forecast daily highs for
Berkeley.](man/figures/README-unnamed-chunk-3-1.png)

The package includes `forecasts`, 7-day forecasts for 12 US cities:

``` r
head(forecasts)
```

    # A tibble: 6 × 6
      date        high   low city     state      swing
      <date>     <dbl> <dbl> <chr>    <chr>      <dbl>
    1 2026-11-15  15.5  11.2 Berkeley California   4.3
    2 2026-11-16  13.2   8.5 Berkeley California   4.7
    3 2026-11-17  14.7   7.2 Berkeley California   7.5
    4 2026-11-18  11.9   9.5 Berkeley California   2.4
    5 2026-11-19  11.3   8.9 Berkeley California   2.4
    6 2026-11-20  14.7   8.7 Berkeley California   6  

## Analysis

**Question:** Which US cities have the biggest daily temperature swing
(high minus low) over a week?

``` r
ggplot(forecasts, aes(x = reorder(city, swing, median), y = swing)) +
  geom_boxplot() +
  coord_flip() +
  labs(x = NULL, y = "Daily swing (degrees C)")
```

![Daily temperature swing by city over 7
days.](man/figures/README-unnamed-chunk-5-1.png)

``` r
swing_table <- forecasts |>
  dplyr::group_by(city) |>
  dplyr::summarise(median_swing = median(swing), min_swing = min(swing)) |>
  dplyr::arrange(dplyr::desc(median_swing))
swing_table
```

    # A tibble: 12 × 3
       city           median_swing min_swing
       <chr>                 <dbl>     <dbl>
     1 Denver                  8.8       5.3
     2 Minneapolis             8.6       5.5
     3 Houston                 8.2       5.8
     4 Boston                  8         4.4
     5 New York                7.7       4.9
     6 Chicago                 7.1       6  
     7 Las Vegas               6.4       3.9
     8 Salt Lake City          6.3       2.5
     9 Seattle                 5.7       4.5
    10 Phoenix                 5.3       2.9
    11 Miami                   4.9       1.5
    12 Berkeley                4.3       2.4

``` r
plot_forecast(subset(forecasts, city == "Phoenix"), "low")
```

![Forecast daily lows for
Phoenix.](man/figures/README-unnamed-chunk-7-1.png)

**What surprised me:** I expected desert cities like Phoenix to have the
largest swings, but Phoenix had one of the smallest median swings (5.3
°C). The plot of its daily lows shows why: its daily lows rose from
about 11.6 °C on November 16 to about 17 °C on November 19, and warmer
nights reduce the swing.

``` r
subset(forecasts, city %in% c("Phoenix", "Las Vegas", "Houston"))
```

    # A tibble: 21 × 6
       date        high   low city      state   swing
       <date>     <dbl> <dbl> <chr>     <chr>   <dbl>
     1 2026-11-15  24.4  13.4 Phoenix   Arizona  11  
     2 2026-11-16  26.5  11.6 Phoenix   Arizona  14.9
     3 2026-11-17  20.2  15.7 Phoenix   Arizona   4.5
     4 2026-11-18  21.1  16.3 Phoenix   Arizona   4.8
     5 2026-11-19  24    17.1 Phoenix   Arizona   6.9
     6 2026-11-20  19.5  16.6 Phoenix   Arizona   2.9
     7 2026-11-21  20.4  15.1 Phoenix   Arizona   5.3
     8 2026-11-15  19.8   9.2 Las Vegas Nevada   10.6
     9 2026-11-16  18.2   9.6 Las Vegas Nevada    8.6
    10 2026-11-17  15.7   9.3 Las Vegas Nevada    6.4
    # ℹ 11 more rows

**Answer:** Denver (median swing 8.8 °C), Minneapolis (8.6 °C), and
Houston (8.2 °C) had the biggest daily temperature swings, and Berkeley
(4.3 °C) and Miami (4.9 °C) had the smallest.

**Limitation:** This is one week of November forecasts, not observed
temperatures, so the ranking may differ in other seasons.

## Testing

Tests are in `tests/testthat/test-weather.R`.

**Typical inputs**

- Test that `get_forecast()` returns `date`, `high`, `low`, in order, as
  Date, double, double.
- Test that it returns one row per requested day, with consecutive
  dates.
- Test that the daily high is never below the daily low.
- Test that `plot_forecast()` returns a ggplot using every row.

**Edge cases**

- Test that `days = 1` returns a single row.
- Test that `plot_forecast()` works on one row.

**Errors**

- Test that `get_forecast()` errors clearly when `latitude` or
  `longitude` isn’t a single number.
- Test that `plot_forecast()` errors on a column that doesn’t exist.

**Bug found:** `days = 17` or `days = 0` sent a bad request and the API
returned a vague `HTTP 400` error. I wrote a failing test expecting a
clear “between 1 and 16” message, then added a check to `get_forecast()`
so it passes.

``` r
devtools::test()
```

    ℹ Testing weathersings
    ✔ | F W  S  OK | Context
    ✔ |         18 | weather                                                                               

    ══ Results ════════════════════════════════════════════════════════════════════════════════════════════
    [ FAIL 0 | WARN 0 | SKIP 0 | PASS 18 ]

``` r
devtools::check()
```

    Duration: 13.7s

    0 errors ✔ | 0 warnings ✔ | 0 notes ✔
