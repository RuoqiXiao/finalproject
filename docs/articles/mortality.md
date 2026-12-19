# Firearm mortality and state firearm legislation, 2014–2024

## Abstract

Firearms have caused more than 40,000 deaths a year in the United States
since 2020, and in 2024 state firearm death rates ranged from 3.7 to 28
per 100,000. This vignette asks whether states with more restrictive
firearm laws have lower firearm mortality. It links CDC age-adjusted
firearm death rates for 51 jurisdictions, 2014–2024 ([National Center
for Health Statistics 2025a](#ref-nchs2025firearm)), to the net
restrictiveness index built from the RAND State Firearm Law Database in
the companion vignette. States with more restrictive laws had markedly
lower firearm death rates. After adjustment for year, census region and
each state’s 2005 firearm death rate, each additional net restrictive
provision was associated with 0.16 fewer firearm deaths per 100,000
(state-level bootstrap 95% CI 0.07 to 0.22 fewer). A hierarchical model
with states nested in census divisions gave a similar estimate (-0.14
per provision). Most of the association reflects stable differences
between states. Within a state, increases in restrictiveness over time
went with a smaller decline (-0.10 per provision). Restrictiveness was
not associated with all-cause homicide rates ([National Center for
Health Statistics 2025b](#ref-nchs2025homicide)), which suggests that
the association runs mainly through non-homicide (largely suicide)
firearm deaths. A difference-in-differences comparison of the 23 states
that adopted permitless concealed carry in 2015–2023 found an estimated
change of +0.51 deaths per 100,000, but the bootstrap interval included
zero, and adopting states were already diverging before adoption. These
are ecological, observational associations, not causal effects.

## Motivation and objectives

Gun policy is one of the most debated areas of US public health, and the
evidence base is uneven. RAND’s review of the research found the
strongest evidence for some policies and limited or inconclusive
evidence for many others ([RAND Corporation
2024](#ref-rand2024science)). This project uses publicly available state
data to ask a simpler descriptive question: **among US states, is a more
restrictive firearm-law environment associated with a lower firearm
death rate?** The objectives are to

1.  document the provenance of the CDC mortality data and describe state
    firearm mortality, 2014–2024;
2.  estimate the association between legal restrictiveness and firearm
    mortality with regression and hierarchical models, adjusting for
    confounders chosen in advance;
3.  examine one specific policy change, the adoption of permitless
    concealed carry, as a treatment effect using
    difference-in-differences; and
4.  quantify uncertainty with resampling (bootstrap and permutation
    tests).

## Data provenance

**Outcome data.** `cdcfiremort` and `cdcmurd` come from the National
Center for Health Statistics *Stats of the States* pages for firearm
mortality ([National Center for Health Statistics
2025a](#ref-nchs2025firearm)) and homicide mortality ([National Center
for Health Statistics 2025b](#ref-nchs2025homicide)). NCHS draws them
from the National Vital Statistics System via CDC WONDER. Both report
the **age-adjusted death rate per 100,000 total population** and the
number of deaths for each state and the District of Columbia. Age
adjustment removes differences due to states’ age structure, so rates
can be compared across states.

**What each outcome measures.** Firearm mortality counts deaths from any
firearm injury: suicide, homicide, unintentional, legal intervention and
undetermined intent. Homicide mortality counts homicides by any means,
not only those involving firearms. The two overlap but neither contains
the other.

**Coverage and gaps.**

- Both files contain 2005 and 2014–2024, so **2006–2013 are missing**.
  The analysis uses the continuous 2014–2024 panel (561 state-years),
  with 2005 as a pre-period baseline.
- 28 homicide rates are blank. NCHS does not show rates that fail its
  reliability standards. The blank rates come from small states (ME, ND,
  NH, RI, VT, WY) with 10–19 homicides. These state-years are left out
  of the homicide models, not imputed. The firearm file has no missing
  rates.
- `cdcfiremort` names states in full and `cdcmurd` uses postal codes;
  both are converted to postal codes before merging. All 612 state-years
  matched.

**Exposure data.** The net restrictiveness index comes from the RAND
database ([RAND Corporation 2026](#ref-rand2026database)). It is
computed with the package function
[`restrictiveness_panel()`](https://ruoqixiao.github.io/finalproject/reference/restrictiveness_panel.md)
exactly as described in the legislation vignette: state laws only, with
federal provisions and repeals excluded.

## Descriptive statistics

Show code

``` r
nat <- aggregate(fire_deaths ~ year, d, sum)
ggplot(nat, aes(year, fire_deaths)) +
  geom_line(colour = "#0072B2") + geom_point(colour = "#0072B2") +
  scale_y_continuous(labels = scales::comma, limits = c(0, NA)) +
  labs(x = NULL, y = "Firearm deaths",
       title = "Total firearm deaths, 50 states + DC (2006–2013 not in the data)") +
  theme_minimal()
```

![](mortality_files/figure-html/national-trend-1.png)

Total firearm deaths rose from 33,594 in 2014 to a peak of 48,830 in
2021, then fell to 44,447 in 2024.

Show code

``` r
ci_tab <- do.call(rbind, lapply(split(r2024, r2024$region), function(x) {
  tt <- t.test(x$fire_rate)
  data.frame(region = x$region[1], states = nrow(x), mean_rate = round(mean(x$fire_rate), 1),
             ci_low = round(tt$conf.int[1], 1), ci_high = round(tt$conf.int[2], 1),
             median_index = median(x$net_index))
}))
knitr::kable(ci_tab, row.names = FALSE,
  col.names = c("Census region", "States", "Mean firearm death rate", "95% CI low",
                "95% CI high", "Median net index"),
  caption = "Firearm death rate per 100,000 by region in 2024 (unweighted mean of states, t-based 95% CI)")
```

| Census region | States | Mean firearm death rate | 95% CI low | 95% CI high | Median net index |
|:---|---:|---:|---:|---:|---:|
| Northeast | 9 | 7.5 | 4.7 | 10.2 | 24 |
| South | 17 | 17.9 | 15.5 | 20.2 | 4 |
| North Central | 12 | 13.8 | 11.8 | 15.7 | 6 |
| West | 13 | 16.1 | 12.1 | 20.1 | 11 |

Firearm death rate per 100,000 by region in 2024 (unweighted mean of
states, t-based 95% CI)

Firearm mortality is lowest in the Northeast, the region with by far the
most restrictive laws, and highest in the South. The Northeast’s 95%
interval does not overlap with the South’s or the West’s.

Show code

``` r
ggplot(main, aes(hom_rate, fire_rate, colour = region)) +
  geom_point(alpha = 0.6) +
  geom_abline(linetype = 2, colour = "grey50") +
  labs(x = "Homicide death rate (all means) per 100,000",
       y = "Firearm death rate per 100,000", colour = "Census region",
       title = "Firearm vs. homicide mortality, state-years 2014–2024",
       subtitle = "Dashed line: equal rates") +
  theme_minimal()
```

![](mortality_files/figure-html/fire-vs-hom-1.png)

The two outcomes are correlated (r = 0.71), but firearm death rates are
higher than homicide rates in 98% of state-years. Most of the excess is
likely firearm suicide, which these data do not separate out.

## Restrictiveness and mortality (smoothing)

Show code

``` r
sp <- ggplot(main, aes(net_index, fire_rate)) +
  geom_point(aes(colour = region, text = paste0(state, " ", year)), alpha = 0.55) +
  geom_smooth(method = "loess", span = 0.75, colour = "black", se = TRUE) +
  labs(x = "Net restrictiveness index (state law)", y = "Firearm death rate per 100,000",
       colour = "Census region",
       title = "Firearm mortality vs. legal restrictiveness, 2014–2024 (loess fit)") +
  theme_minimal()
plotly::ggplotly(sp, tooltip = c("text", "x", "y"))
```

The loess curve is roughly flat among the least restrictive states
(index below about 5, rates around 16–18 per 100,000). It then declines
steadily, to about 7 per 100,000 at an index of 40. A straight line is
therefore only a rough summary of the relationship. In 2024 alone the
correlation between index and rate was -0.67.

Show code

``` r
ggplot(main, aes(year, fire_rate, colour = region)) +
  geom_line(aes(group = abb), alpha = 0.15) +
  geom_smooth(method = "loess", span = 0.6, se = FALSE, linewidth = 1.2) +
  labs(x = NULL, y = "Firearm death rate per 100,000", colour = "Census region",
       title = "State trajectories and loess trend by region, 2014–2024") +
  theme_minimal()
```

![](mortality_files/figure-html/region-trend-1.png)

All regions show the national rise to 2021 and decline afterwards, so
year effects must be part of any model.

## Regression and hierarchical models

The confounders were chosen before looking at associations (see the
proposal): **calendar year** for national shocks such as the 2020–2021
surge, **census region** as a proxy for differences in culture, rurality
and gun ownership, and the **2005 firearm death rate** for a state’s
baseline level, which may also drive legislation (reverse causation).

Show code

``` r
row <- function(label, est, lo, hi, n) {
  data.frame(Model = label, Estimate = f2(est), `95% CI` = paste0(f2(lo), " to ", f2(hi)),
             `State-years` = n, check.names = FALSE)
}
ci_lm <- function(m, term) confint(m)[term, ]
ci_lme <- function(tab, term) tab[term, "Value"] + c(-1, 1) * qnorm(0.975) * tab[term, "Std.Error"]
res <- rbind(
  row("Linear, unadjusted", b_crude, ci_lm(m_crude, "net_index")[1], ci_lm(m_crude, "net_index")[2], nobs(m_crude)),
  row("Linear, adjusted (year, region, 2005 rate)", b_adj, ci_lm(m_adj, "net_index")[1], ci_lm(m_adj, "net_index")[2], nobs(m_adj)),
  row("  same, state-level bootstrap CI", b_adj, ci_boot_adj[1], ci_boot_adj[2], nobs(m_adj)),
  row("Hierarchical, adjusted (states in divisions)", b_h, ci_h[1], ci_h[2], nrow(main)),
  row("Hierarchical: between-state component", wb_tab["net_mean", "Value"],
      ci_lme(wb_tab, "net_mean")[1], ci_lme(wb_tab, "net_mean")[2], nrow(main)),
  row("Hierarchical: within-state component", wb_tab["net_within", "Value"],
      ci_lme(wb_tab, "net_within")[1], ci_lme(wb_tab, "net_within")[2], nrow(main)),
  row("Sensitivity: index lagged one year", lag_tab["net_index_lag", "Value"],
      ci_lme(lag_tab, "net_index_lag")[1], ci_lme(lag_tab, "net_index_lag")[2], nrow(main)),
  row("Sensitivity: homicide outcome", hom_tab["net_index", "Value"],
      ci_lme(hom_tab, "net_index")[1], ci_lme(hom_tab, "net_index")[2], h_hom$dims$N),
  row("Sensitivity: flagged law records dropped", clean_tab["net_index_clean", "Value"],
      ci_lme(clean_tab, "net_index_clean")[1], ci_lme(clean_tab, "net_index_clean")[2], nrow(main))
)
knitr::kable(res, row.names = FALSE,
  caption = "Change in death rate per 100,000 for each additional net restrictive provision")
```

| Model | Estimate | 95% CI | State-years |
|:---|:---|:---|---:|
| Linear, unadjusted | -0.30 | -0.33 to -0.27 | 561 |
| Linear, adjusted (year, region, 2005 rate) | -0.16 | -0.18 to -0.15 | 561 |
| same, state-level bootstrap CI | -0.16 | -0.22 to -0.07 | 561 |
| Hierarchical, adjusted (states in divisions) | -0.14 | -0.18 to -0.10 | 561 |
| Hierarchical: between-state component | -0.25 | -0.34 to -0.16 | 561 |
| Hierarchical: within-state component | -0.10 | -0.17 to -0.03 | 561 |
| Sensitivity: index lagged one year | -0.15 | -0.19 to -0.10 | 561 |
| Sensitivity: homicide outcome | 0.01 | -0.04 to 0.06 | 536 |
| Sensitivity: flagged law records dropped | -0.15 | -0.19 to -0.10 | 561 |

Change in death rate per 100,000 for each additional net restrictive
provision

**Interpretation.**

- *Pooled regression.* Unadjusted, each extra net restrictive provision
  goes with 0.30 fewer firearm deaths per 100,000. Adjustment for year,
  region and baseline rate roughly halves this to 0.16. The usual
  regression confidence interval treats all 561 state-years as
  independent, which they are not. The **state-level bootstrap**
  resamples whole states and gives the more honest interval -0.22 to
  -0.07, which still excludes zero. On this scale, the 20-point gap
  between a typical Northeastern and a typical Southern state
  corresponds to about 3.3 deaths per 100,000.
- *Hierarchical model.* Random intercepts for states nested within
  census divisions ([Pinheiro et al. 2026](#ref-nlme)) account for
  repeated measures on each state. The estimate, -0.14 (95% CI -0.18 to
  -0.10), is close to the pooled one. Most of the residual variation is
  between states (state SD 1.88 vs. residual SD 1.44).
- *Within vs. between.* Splitting the index into each state’s average
  and its year-to-year deviation shows that the **between-state**
  association (-0.25) is stronger than the **within-state** one (-0.10).
  Cross-sectional comparisons are the most vulnerable to confounding by
  unmeasured state characteristics. The smaller within-state estimate,
  which compares each state with itself, is the more conservative
  figure.
- *Sensitivity.* Lagging the index by one year changes little. For
  **all-cause homicide** the association is near zero (0.01), so the
  link between restrictive law and lower firearm mortality does not
  appear to run through homicide.
- *Flagged law records.* Dropping the 222 RAND records that carry a
  discrepancy or effective-date note and rebuilding the index gives
  -0.15 per provision, close to the main estimate.

**Index or legislative profile?** The legislation vignette found that
the first principal component (PC1) of the state × law-class matrix
tracks the net index closely. As a check, each year’s matrix was
projected onto the 2024 components to give a PC1 score for every
state-year, and the hierarchical model was refitted with that score in
place of the index. To make the two exposures comparable, both are
scaled to one standard deviation.

Show code

``` r
pc1_res <- rbind(
  row("Net restrictiveness index (per 1 SD)", sd_tab["net_index_sd", "Value"],
      ci_lme(sd_tab, "net_index_sd")[1], ci_lme(sd_tab, "net_index_sd")[2], nrow(main)),
  row("PC1 legislative-profile score (per 1 SD)", pc1_tab["pc1_sd", "Value"],
      ci_lme(pc1_tab, "pc1_sd")[1], ci_lme(pc1_tab, "pc1_sd")[2], nrow(main))
)
knitr::kable(pc1_res, row.names = FALSE,
  caption = "Hierarchical model, adjusted: change in firearm death rate per 100,000 for a one-SD more restrictive exposure")
```

| Model | Estimate | 95% CI | State-years |
|:---|:---|:---|---:|
| Net restrictiveness index (per 1 SD) | -1.57 | -2.07 to -1.08 | 561 |
| PC1 legislative-profile score (per 1 SD) | -1.75 | -2.26 to -1.24 | 561 |

Hierarchical model, adjusted: change in firearm death rate per 100,000
for a one-SD more restrictive exposure

A one-SD more restrictive legal environment goes with 1.57 fewer firearm
deaths per 100,000 using the index and 1.75 fewer using PC1 (correlation
between the two exposures across state-years: 0.98). Weighting law
classes by the data rather than counting provisions equally does not
change the conclusion.

## A treatment effect: permitless concealed carry

Between 2015 and 2023, 23 states adopted **permitless concealed carry**,
a major permissive change. We compare them with the 22 jurisdictions
that had not adopted it by 2024 using a two-way fixed-effects
**difference-in-differences** model:

``` math
\text{rate}_{st} = \alpha_s + \gamma_t + \beta \cdot \text{post}_{st} + \varepsilon_{st},
```

where $`\alpha_s`$ and $`\gamma_t`$ are state and year fixed effects,
and $`\text{post}_{st} = 1`$ in the full calendar years after state
$`s`$ adopted. States that adopted before 2015 (AK, AZ, VT, WY) have no
pre-period in the data, and those that adopted in 2024 (LA, SC) have no
post-period, so both groups are excluded.

Show code

``` r
ctrl_mean <- aggregate(fire_rate ~ year, subset(did, !treated), mean)
names(ctrl_mean)[2] <- "ctrl_rate"
ev <- merge(subset(did, treated), ctrl_mean, by = "year")
ev$event_time <- ev$year - ev$adopt_year
ev$gap <- ev$fire_rate - ev$ctrl_rate
ev_sum <- aggregate(gap ~ event_time, ev, function(x) c(mean = mean(x), n = length(x)))
ev_sum <- data.frame(event_time = ev_sum$event_time, gap = ev_sum$gap[, "mean"], n = ev_sum$gap[, "n"])
ev_sum <- subset(ev_sum, n >= 5)
ggplot(ev_sum, aes(event_time, gap)) +
  geom_vline(xintercept = 0.5, linetype = 2, colour = "grey50") +
  geom_line(colour = "#D55E00") + geom_point(aes(size = n), colour = "#D55E00") +
  labs(x = "Years relative to adoption of permitless carry",
       y = "Adopters minus non-adopters\n(deaths per 100,000)", size = "States",
       title = "Gap in firearm mortality around adoption (event times with at least 5 states)") +
  theme_minimal()
```

![](mortality_files/figure-html/event-plot-1.png)

Show code

``` r
did_res <- data.frame(
  Outcome = c("Firearm death rate", "Homicide rate (all means)"),
  Estimate = f2(c(did_est, did_hom)),
  `95% CI (state bootstrap)` = c(ci_txt(ci_did), "—"),
  `Permutation p-value` = c(formatC(p_perm, format = "f", digits = 3), "—"),
  check.names = FALSE
)
knitr::kable(did_res, row.names = FALSE,
  caption = "Difference-in-differences estimate of adopting permitless carry (deaths per 100,000)")
```

| Outcome | Estimate | 95% CI (state bootstrap) | Permutation p-value |
|:---|:---|:---|:---|
| Firearm death rate | 0.51 | -0.26 to 1.33 | 0.213 |
| Homicide rate (all means) | -0.04 | — | — |

Difference-in-differences estimate of adopting permitless carry (deaths
per 100,000)

**Interpretation.** The point estimate suggests firearm mortality rose
by about 0.51 deaths per 100,000 in adopting states relative to
non-adopters. However, the state bootstrap interval (-0.26 to 1.33)
includes zero. The **permutation test**, which reassigns the observed
adoption years to randomly chosen states 1,000 times, gives p = 0.213.
The event plot also shows that adopting states already had higher rates
and that the gap was **widening before adoption**. This violates the
parallel-trends assumption behind difference-in-differences. Staggered
adoption with effects that vary over time can also bias two-way
fixed-effects estimates. We therefore read this analysis as
**inconclusive** about permitless carry. RAND’s review covers
concealed-carry laws in detail (its chapter 18), drawing on studies with
far longer follow-up and richer controls than this simple design ([RAND
Corporation 2024](#ref-rand2024science)).

## Findings

1.  Firearm mortality differs widely across states and is strongly and
    inversely associated with how restrictive state firearm law is.
2.  The association survives adjustment for year, region and baseline
    mortality, and resampling whole states. It is mostly a between-state
    difference, and the within-state association is smaller but still
    negative.
3.  Restrictiveness is not associated with all-cause homicide. This is
    consistent with the restrictive-law association acting mainly on
    firearm suicide, although these data cannot split firearm deaths by
    intent.
4.  For one specific permissive policy, permitless carry, the data
    cannot separate a policy effect from pre-existing divergence between
    adopting and non-adopting states.

## Limitations

- **Ecological, observational design.** These are state-level
  associations. They do not describe individual risk, and they are not
  causal effects.
- **Unmeasured confounding.** Household gun ownership, rurality, poverty
  and policing differ between states and are not in the package data.
  Census region and baseline mortality are only partial proxies. Gun
  ownership in particular may drive both legislation and mortality.
- **Reverse causation.** States with high firearm mortality may pass
  different laws than states with low mortality. Adjusting for the 2005
  rate and lagging the exposure reduce this concern but cannot remove
  it.
- **Exposure measurement.** The net index counts provisions without
  weighting their strength or enforcement (see the legislation
  vignette).
- **Outcome detail.** CDC state pages give overall rates only, without
  intent, age, sex or race strata. The homicide outcome includes
  non-firearm homicides, and 28 small-state homicide rates are
  suppressed.
- **Missing years.** The 2006–2013 gap limits the study of laws passed
  in those years, and the difference-in-differences relies on at most
  nine years of follow-up.

## References

National Center for Health Statistics. 2025a. *Firearm Mortality by
State*. Stats of the States, Centers for Disease Control and Prevention.
<https://www.cdc.gov/nchs/state-stats/deaths/firearms.html>.

National Center for Health Statistics. 2025b. *Homicide Mortality by
State*. Stats of the States, Centers for Disease Control and Prevention.
<https://www.cdc.gov/nchs/state-stats/deaths/homicide.html>.

Pinheiro, José, Douglas Bates, and R Core Team. 2026. *Nlme: Linear and
Nonlinear Mixed Effects Models*.
<https://doi.org/10.32614/CRAN.package.nlme>.

R Core Team. 2026. *R: A Language and Environment for Statistical
Computing*. R Foundation for Statistical Computing.
<https://doi.org/10.32614/R.manuals>.

RAND Corporation. 2024. *The Science of Gun Policy: A Critical Synthesis
of Research Evidence on the Effects of Gun Policies in the United
States*. Fourth. RAND Corporation. <https://doi.org/10.7249/RRA243-9>.

RAND Corporation. 2026. *Development of the RAND State Firearm Law
Database and Supporting Materials*. RAND Corporation.
<https://doi.org/10.7249/TLA243-2-v4>.

Sievert, Carson. 2020. *Interactive Web-Based Data Visualization with r,
Plotly, and Shiny*. Chapman; Hall/CRC. <https://plotly-r.com>.

Wickham, Hadley. 2016. *Ggplot2: Elegant Graphics for Data Analysis*.
Springer-Verlag New York. <https://ggplot2.tidyverse.org>.

This analysis used R ([R Core Team 2026](#ref-rcore)) with ggplot2
([Wickham 2016](#ref-ggplot2)), plotly ([Sievert 2020](#ref-plotly)) and
nlme ([Pinheiro et al. 2026](#ref-nlme)).
