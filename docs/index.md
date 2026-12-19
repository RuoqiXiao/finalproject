# finalproject

**State firearm legislation and firearm mortality in the United States**

*Ruoqi Xiao · BST260 Introduction to Data Science, Harvard T.H. Chan
School of Public Health, Fall 2026*

Firearms have killed more than 40,000 people a year in the United States
since 2020, and the risk depends heavily on where you live: in 2024 the
age-adjusted firearm death rate ranged from 3.7 per 100,000 in the
lowest state to 28 in the highest. Most US gun law is made by state
legislatures. This project asks a simple question: **are states with
more restrictive firearm laws also states with fewer firearm deaths?**

To answer it, I turned the RAND State Firearm Law Database, a record of
1,902 changes to state gun law, into a year-by-year measure of how
restrictive each state’s laws are. I then linked that measure to CDC
firearm and homicide mortality for all 50 states and the District of
Columbia, 2014–2024.

![Scatter plot of 2024 firearm death rate against the net
restrictiveness index for 50 states and DC; rates fall from about 20 per
100,000 in the least restrictive states to about 6 in the most
restrictive.](reference/figures/README-mortality-vs-laws.png)

Scatter plot of 2024 firearm death rate against the net restrictiveness
index for 50 states and DC; rates fall from about 20 per 100,000 in the
least restrictive states to about 6 in the most restrictive.

## Main findings

- **State gun laws have diverged.** Between 1990 and 2024 the average
  state’s net restrictiveness index (restrictive minus permissive
  provisions in force) tripled, from 4 to 12, but the gap between states
  doubled. By 2024 the median Northeastern state scored 24 and the
  median Southern state 4.
- **One number captures most of the difference.** A principal component
  analysis of 19 kinds of law found that a single “overall
  restrictiveness” dimension explains 40% of the variation between
  states and matches the simple index (r = 0.98).
- **More restrictive states have lower firearm mortality.** After
  adjusting for year, census region and each state’s 2005 death rate,
  each additional net restrictive provision was associated with 0.16
  fewer firearm deaths per 100,000 (95% state-level bootstrap CI
  0.07–0.22). A hierarchical model gave a similar result.
- **The link is not with homicide.** Restrictiveness was not associated
  with homicide rates, which suggests the association runs mainly
  through other firearm deaths, which nationally are mostly suicides.
- **One policy, no clear answer.** In the 23 states that adopted
  permitless concealed carry in 2015–2023, a difference-in-differences
  analysis found no change that could be distinguished from chance or
  from trends that were already under way.

These are state-level, observational associations. They describe where
firearm deaths are high and low, not the causal effect of any law.

![Line chart of the net restrictiveness index by state, 1990 to 2024,
with loess trends by census region; the Northeast and West rise while
the South and North Central regions stay
low.](reference/figures/README-legislation-trend.png)

Line chart of the net restrictiveness index by state, 1990 to 2024, with
loess trends by census region; the Northeast and West rise while the
South and North Central regions stay low.

## Explore the project

| Article | What you will find |
|----|----|
| [**State firearm legislation in the USA, 1990–2024**](https://ruoqixiao.github.io/finalproject/articles/legislation.html) | Where the legislation data come from, how law changes become a state-year index, an interactive map and heatmap, loess trends by region, and a PCA of state legislative profiles |
| [**Firearm mortality and state firearm legislation, 2014–2024**](https://ruoqixiao.github.io/finalproject/articles/mortality.html) | Where the CDC data come from, regional comparisons with confidence intervals, regression and hierarchical models, a difference-in-differences study of permitless carry, and bootstrap and permutation inference |
| [Project proposal](https://ruoqixiao.github.io/finalproject/articles/proposal.html) | The original research plan submitted to the BST260 teaching team |
| [Function and data reference](https://ruoqixiao.github.io/finalproject/reference/index.html) | Documentation for the datasets and the helper functions used in the analyses |

Each article opens with an abstract. The R code is folded away; click
**Show code** to see how any table or figure was made.

## Data sources

- **RAND State Firearm Law Database**: state firearm law changes,
  1813–2025. RAND Corporation,
  [doi:10.7249/TLA243-2-v4](https://doi.org/10.7249/TLA243-2-v4).
- **CDC/NCHS Stats of the States**: age-adjusted
  [firearm](https://www.cdc.gov/nchs/state-stats/deaths/firearms.html)
  and
  [homicide](https://www.cdc.gov/nchs/state-stats/deaths/homicide.html)
  death rates by state, from the National Vital Statistics System.
- Background reading: RAND, *The Science of Gun Policy*, 4th ed. (2024),
  [doi:10.7249/RRA243-9](https://doi.org/10.7249/RRA243-9).

## Use the package

``` r
# install.packages("devtools")
devtools::install_github("RuoqiXiao/finalproject")

library(finalproject)
data("gunleg")
panel <- restrictiveness_panel(gunleg, years = 2014:2024)  # state-year law index
head(panel)
```

The package also contains the CDC mortality data (`cdcfiremort`,
`cdcmurd`) and a CDC waterborne disease outbreak dataset (`waterborne`)
provided with the course template. The README figures are produced by
`data-raw/readme-figures.R`.

## Feedback

Questions and suggestions are welcome as [GitHub
issues](https://github.com/RuoqiXiao/finalproject/issues).
