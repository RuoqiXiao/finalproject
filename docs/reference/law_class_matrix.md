# State by law-class matrix of net restrictiveness

For a single year, cross-tabulates the provisions in effect by state and
`Law.Class`, scoring each restrictive provision +1 and each permissive
provision -1. The result is suitable for principal component analysis of
state legislative profiles.

## Usage

``` r
law_class_matrix(laws, year)
```

## Arguments

- laws:

  a data.frame with the structure of `gunleg`.

- year:

  a single calendar year.

## Value

a numeric matrix with one row per state (named by postal abbreviation)
and one column per law class.

## Examples

``` r
data("gunleg", package = "finalproject")
m <- law_class_matrix(gunleg, 2024)
dim(m)
#> [1] 51 20
```
