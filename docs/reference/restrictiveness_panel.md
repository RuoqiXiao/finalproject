# State-year panel of firearm-law restrictiveness

For every state (including the District of Columbia) and every year in
`years`, counts the restrictive and permissive provisions in effect and
forms a net restrictiveness index (restrictive minus permissive), using
the direction recorded by RAND in the `Effect` column.

## Usage

``` r
restrictiveness_panel(laws, years, classes = NULL, include_federal = FALSE)
```

## Arguments

- laws:

  a data.frame with the structure of `gunleg`.

- years:

  an integer vector of calendar years.

- classes:

  optional character vector of `Law.Class` values; when given, only
  provisions in these classes are counted.

- include_federal:

  logical, passed to
  [`laws_in_effect()`](https://ruoqixiao.github.io/finalproject/reference/laws_in_effect.md).

## Value

a data.frame with one row per state-year and columns `state`, `abb`
(postal abbreviation), `year`, `n_restrictive`, `n_permissive` and
`net_index`.

## Examples

``` r
data("gunleg", package = "finalproject")
p <- restrictiveness_panel(gunleg, 2020:2024)
head(p)
#>        state abb year n_restrictive n_permissive net_index
#> 1    Alabama  AL 2020             7            3         4
#> 2     Alaska  AK 2020             7            3         4
#> 3    Arizona  AZ 2020            12            4         8
#> 4   Arkansas  AR 2020             6            4         2
#> 5 California  CA 2020            44            4        40
#> 6   Colorado  CO 2020            16            4        12
```
