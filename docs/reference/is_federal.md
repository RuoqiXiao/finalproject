# Identify rows that record federal provisions

Identify rows that record federal provisions

## Usage

``` r
is_federal(laws)
```

## Arguments

- laws:

  a data.frame with the structure of `gunleg`.

## Value

a logical vector, `TRUE` where `Law.Class.Subtype` mentions "federal".

## Examples

``` r
data("gunleg", package = "finalproject")
sum(is_federal(gunleg))
#> [1] 400
```
