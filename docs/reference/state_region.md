# Census region for US states and the District of Columbia

Wraps [datasets::state.region](https://rdrr.io/r/datasets/state.html)
and adds the District of Columbia, which the Census Bureau places in the
South region.

## Usage

``` r
state_region(abb)
```

## Arguments

- abb:

  character vector of postal abbreviations.

## Value

a factor of census regions.

## Examples

``` r
state_region(c("MA", "TX", "DC"))
#> [1] Northeast South     South    
#> Levels: Northeast South North Central West
```
