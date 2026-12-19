# Laws in effect in a given year

Selects the rows of the RAND State Firearm Law Database (`gunleg`) that
describe a provision in force in a given calendar year. A provision is
in effect in year `year` when its effective year is on or before `year`
and it has not been superseded by then (`Supersession.Date.Year` is `NA`
or later than `year`). Rows that record a repeal describe the absence of
a law, so they are dropped unless `include_repeals = TRUE`. RAND also
records federal provisions (for example the 1994 Brady Act and the
1994-2004 federal assault weapons ban) as a row in every state; these
are identified by the word "federal" in `Law.Class.Subtype` and are
dropped unless `include_federal = TRUE`, so that by default only state
legislation is counted.

## Usage

``` r
laws_in_effect(laws, year, include_repeals = FALSE, include_federal = FALSE)
```

## Arguments

- laws:

  a data.frame with the structure of `gunleg`.

- year:

  a single calendar year.

- include_repeals:

  logical; keep rows whose `Type.of.Change` is `"Repeal"`. Defaults to
  `FALSE`.

- include_federal:

  logical; keep rows that record federal provisions. Defaults to
  `FALSE`.

## Value

the subset of `laws` in effect in `year`, with an added `year` column.

## Examples

``` r
data("gunleg", package = "finalproject")
in2024 <- laws_in_effect(gunleg, 2024)
table(in2024$Effect)
#> 
#>  Permissive Restrictive 
#>         225         837 
```
