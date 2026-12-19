# State firearm legislation in the USA, 1990–2024

## Abstract

Apart from the federal laws of the mid-1990s, nearly every firearm-law
change recorded since 1990 was made by a state legislature, so the legal
environment a resident lives in depends heavily on the state. This
vignette turns the RAND State Firearm Law Database ([RAND Corporation
2026](#ref-rand2026database)) into a state-year measure of how
restrictive each state’s firearm laws are. The measure becomes the
exposure for the mortality analysis in the companion vignette. Between
1990 and 2024 the average state’s net restrictiveness index (restrictive
minus permissive provisions in force) rose from 4 to 12, and 39 of 51
jurisdictions became more restrictive. States also grew apart: the
standard deviation of the index doubled, from 6.3 to 12.5. By 2024 the
median Northeastern state had an index of 24, compared with 4 in the
South. A principal component analysis of 19 law classes shows that a
single “overall restrictiveness” dimension explains 40% of the variation
between states and tracks the simple index almost perfectly (r = 0.98).
This supports using the index as a one-number summary of state firearm
policy.

## Motivation and objectives

Firearm policy in the United States is largely set state by state. To
ask whether stricter laws go with fewer firearm deaths, a central
question in injury epidemiology and the subject of a large RAND evidence
review ([RAND Corporation 2024](#ref-rand2024science)), we first need a
defensible measure of how strict each state’s laws are in each year.
This vignette has three objectives:

1.  Document the provenance and structure of the RAND legislation data
    and the decisions needed to use it.
2.  Convert the record of individual law changes into a state-year panel
    of laws in force, and describe how state firearm policy changed
    between 1990 and
    2024. 
3.  Check whether a single restrictiveness index captures the main
    differences between states, using dimension reduction.

## Data provenance

Show code

``` r
n_fed <- sum(is_federal(gunleg))
n_rep <- sum(gunleg$Type.of.Change == "Repeal")
n_disc <- sum(gunleg$Discrepancies != "")
```

**Source.** The data come from the *RAND State Firearm Law Database*,
first released by Cherney et al. ([2018](#ref-cherney2018database)) and
documented in its current version by RAND Corporation
([2026](#ref-rand2026database)). The BST260 instructor retrieved it from
the RAND website and provided it in this package as `gunleg` (see
[`?gunleg`](https://ruoqixiao.github.io/finalproject/reference/gunleg.md)).
RAND researchers compiled the database from state statutes. Each record
quotes the statutory text it is based on (`Content`) and cites the
statute (`Statutory.Citation`).

**Unit of observation.** Each of the 1902 rows is one *change* to state
law, not one law in force. A row gives the state, the law class (20
classes such as background checks or concealed carry), a subtype, the
direction of the change (`Effect`: Restrictive or Permissive), the type
of change (Implement, Modify or Repeal), the date it took effect, and,
if a later change replaced it, the date it was superseded. Effective
dates run from 1813 to 2025 and cover all 50 states and the District of
Columbia.

**Decisions made before analysis.**

- *Federal provisions.* RAND records 400 provisions of federal law, such
  as the 1994 Brady Act background-check rules and the federal assault
  weapons ban of 1994–2004, as a separate row in every state. They
  change all states at once and say nothing about state choices, so they
  are excluded by default (helper
  [`is_federal()`](https://ruoqixiao.github.io/finalproject/reference/is_federal.md)).
- *Repeals.* The 65 rows recording a repeal describe the absence of a
  law from that date on. They are not counted as laws in force.
- *Direction.* RAND’s `Effect` field codes each provision as restrictive
  or permissive. We use it as given. One record seems inconsistent:
  Texas’s 2021 change to permitless concealed carry (`TX1051`) is coded
  *Restrictive*, while the other 28 permitless-carry changes are coded
  *Permissive*. We keep RAND’s coding and note the issue.
- *Flagged records.* 37 rows have an entry in `Discrepancies` and 195
  have a note on the effective date. They are kept here and flagged for
  sensitivity analysis.

## From law changes to a state-year panel

A provision is **in force** in year *t* if it took effect in or before
*t* and had not been superseded by *t*. The package function
[`laws_in_effect()`](https://ruoqixiao.github.io/finalproject/reference/laws_in_effect.md)
applies this rule, and
[`restrictiveness_panel()`](https://ruoqixiao.github.io/finalproject/reference/restrictiveness_panel.md)
repeats it for every state and year. For each state-year it counts the
restrictive provisions (`n_restrictive`) and the permissive provisions
(`n_permissive`) in force and forms the **net restrictiveness index**
`net_index = n_restrictive - n_permissive`.

Show code

``` r
panel <- restrictiveness_panel(gunleg, years = 1990:2024)
panel$region <- state_region(panel$abb)
head(subset(panel, abb == "TX"))
```

        state abb year n_restrictive n_permissive net_index region
    44  Texas  TX 1990             5            3         2  South
    95  Texas  TX 1991             5            3         2  South
    146 Texas  TX 1992             5            3         2  South
    197 Texas  TX 1993             5            3         2  South
    248 Texas  TX 1994             5            3         2  South
    299 Texas  TX 1995             6            3         3  South

The result has 1785 state-years (51 jurisdictions × 35 years).

## Descriptive statistics

### Which kinds of law change are recorded?

Show code

``` r
state_changes <- subset(gunleg, !is_federal(gunleg))
tab <- as.data.frame.matrix(table(state_changes$Law.Class, state_changes$Effect))
tab$Total <- rowSums(tab)
tab$`% restrictive` <- round(100 * tab$Restrictive / tab$Total)
tab <- tab[order(-tab$Total), ]
DT::datatable(tab, options = list(pageLength = 10), caption =
  "State law changes in the RAND database, by law class and direction (federal provisions excluded)")
```

Most law classes are one-sided. Background checks, prohibited
possessors, minimum age, child-access and waiting-period laws are almost
always restrictive, while castle doctrine, preemption of local law and
concealed-carry changes are mostly permissive. Concealed carry is the
main area of permissive change. Its subtypes trace a sequence from
prohibition to discretionary (“may issue”) and then mandatory (“shall
issue”) permits, and finally to permitless carry (“permit not
required”).

### When did states change their laws?

Show code

``` r
ch <- subset(state_changes, Effective.Date.Year %in% years)
ch_year <- as.data.frame(table(year = ch$Effective.Date.Year, Effect = ch$Effect))
ch_year$year <- as.integer(as.character(ch_year$year))
ggplot(ch_year, aes(year, Freq, fill = Effect)) +
  geom_col() +
  scale_fill_manual(values = c(Permissive = "#E69F00", Restrictive = "#0072B2")) +
  labs(x = NULL, y = "Number of state law changes",
       title = "State firearm law changes taking effect each year, 1990–2024") +
  theme_minimal()
```

![](legislation_files/figure-html/changes-by-year-1.png)

Restrictive changes outnumber permissive ones in every decade. The
busiest years were 1994 (91 state changes), 2013 (55) and 2018 (45).
Since 2013, restrictive changes have concentrated on prohibited
possessors, background checks and untraceable (“ghost”) firearms.

### How restrictive is each state now?

Show code

``` r
plotly::plot_geo(p2024, locationmode = "USA-states") |>
  plotly::add_trace(
    z = ~net_index, locations = ~abb, type = "choropleth",
    text = ~paste0(state, "<br>restrictive: ", n_restrictive,
                   "<br>permissive: ", n_permissive),
    colorscale = "Viridis", reversescale = TRUE,
    colorbar = list(title = "Net index")
  ) |>
  plotly::layout(title = "Net restrictiveness index of state firearm law, 2024",
                 geo = list(scope = "usa"))
```

In 2024 the index ranged from -3 (Georgia) to 43 (California), with a
median of 7. The ten most restrictive jurisdictions were CA, NJ, NY, DC,
MA, IL, CT, HI, MD, WA, mostly coastal states plus Illinois and DC. Of
the 15 least restrictive, 8 are in the South and most of the rest are in
the Plains and Mountain West.

## Trends over time (smoothing)

Show code

``` r
ggplot(panel, aes(year, net_index, colour = region)) +
  geom_line(aes(group = state), alpha = 0.15) +
  geom_smooth(method = "loess", span = 0.5, se = TRUE, linewidth = 1.2) +
  labs(x = NULL, y = "Net restrictiveness index", colour = "Census region",
       title = "State trajectories (thin lines) and loess trend by region") +
  theme_minimal()
```

![](legislation_files/figure-html/smooth-1.png)

The loess curves show that in 1990 the regions were close together
(regional medians 1–3.5). The Northeast pulled ahead during the 1990s
and again after about 2016. The West rose steadily and faster after
2013. The South and North Central regions have changed little since
2000. Of the 51 jurisdictions, 39 became more restrictive between 1990
and 2024, 4 did not change and 8 became less restrictive. The largest
increases were in CT, CA, NY, CO.

Show code

``` r
ord <- p2024$abb[order(p2024$net_index)]
hp <- ggplot(panel, aes(year, factor(abb, levels = ord), fill = net_index,
                        text = paste0(state, " ", year, ": ", net_index))) +
  geom_tile() +
  scale_fill_viridis_c(direction = -1, name = "Net index") +
  labs(x = NULL, y = NULL,
       title = "Net restrictiveness index by state and year (states ordered by 2024 value)") +
  theme_minimal() + theme(axis.text.y = element_text(size = 6))
plotly::ggplotly(hp, tooltip = "text")
```

## Legislative profiles (dimension reduction)

The net index weights every provision equally. To see whether that hides
important structure, we built a state × law-class matrix for 2024,
scoring each restrictive provision +1 and each permissive provision −1
([`law_class_matrix()`](https://ruoqixiao.github.io/finalproject/reference/law_class_matrix.md)),
and ran a principal component analysis on the scaled columns.

Show code

``` r
scree <- data.frame(pc = seq_along(ve), share = ve)[1:8, ]
ggplot(scree, aes(factor(pc), share)) + geom_col(fill = "#0072B2") +
  scale_y_continuous(labels = scales::percent) +
  labs(x = "Principal component", y = "Share of variance",
       title = "Variance explained by each principal component (2024)") +
  theme_minimal()
```

![](legislation_files/figure-html/pca-scree-1.png)

Show code

``` r
scores <- data.frame(abb = rownames(pca$x), PC1 = pca$x[, 1], PC2 = pca$x[, 2])
scores$region <- state_region(scores$abb)
ggplot(scores, aes(PC1, PC2, colour = region, label = abb)) +
  geom_text(size = 3.2, fontface = "bold") +
  labs(x = paste0("PC1 (", pct(ve[1]), "): overall restrictiveness"),
       y = paste0("PC2 (", pct(ve[2]), "): carry laws vs. other laws"),
       colour = "Census region", title = "State legislative profiles, 2024") +
  theme_minimal()
```

![](legislation_files/figure-html/pca-biplot-1.png)

Show code

``` r
load <- data.frame(law_class = rownames(pca$rotation),
                   PC1 = round(pca$rotation[, 1], 2), PC2 = round(pca$rotation[, 2], 2))
DT::datatable(load[order(-load$PC1), ], rownames = FALSE,
              options = list(pageLength = 10, dom = "tp"),
              caption = "Loadings of each law class on the first two components")
```

**PC1** (40% of variance) loads positively on almost every class, most
strongly on sales restrictions, reporting of lost or stolen firearms,
dealer licensing, prohibited-possessor and permit-to-purchase laws. It
is essentially an “overall restrictiveness” axis and correlates 0.98
with the net index. **PC2** (10%) contrasts concealed- and open-carry
laws, plus campus carry and training requirements, with state preemption
of local law, firearm removal at domestic-violence scenes and K-12
rules. It separates states that differ mainly in how they regulate
carrying a gun. The first component dominates and the next ones are
small, so for the mortality analysis we use the net index (and PC1 as a
check) rather than many separate law classes.

## Exposures carried into the mortality analysis

The companion vignette recomputes this panel with
`restrictiveness_panel(gunleg, 2005:2024)` and uses:

- `net_index` as the main exposure,
- PC1 scores as an alternative exposure that weights law classes by the
  data (each year’s law-class matrix projected onto the 2024
  components),
- an index rebuilt without the flagged records, as a sensitivity
  analysis,
- adoption dates of specific laws, such as permitless carry, to define
  “treated” states for a difference-in-differences comparison.

## Limitations

- **Counting is not weighting.** A minor amendment and a major new
  regime each count as one provision. PCA weights classes empirically
  but cannot judge the strength of individual statutes.
- **Coding of direction.** `Effect` describes the direction of a change.
  We treat it as describing the provision in force. This mostly holds,
  but it can misclassify, as with record `TX1051`.
- **Law on the books only.** The database records statutes, not
  enforcement, court rulings, or local ordinances, and it excludes
  federal law by our choice.
- **Coverage.** RAND codes a defined set of law classes, so other
  relevant policies, such as funding for violence-intervention programs,
  are not measured.

## References

Cherney, Samantha, Andrew R. Morral, and Terry L. Schell. 2018. *RAND
State Firearm Law Database*. RAND Corporation.
<https://doi.org/10.7249/TL283>.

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

Xie, Yihui, Joe Cheng, Xianying Tan, and Garrick Aden-Buie. 2025. *DT: A
Wrapper of the JavaScript Library ’DataTables’*.
<https://doi.org/10.32614/CRAN.package.DT>.

This analysis used R ([R Core Team 2026](#ref-rcore)) with ggplot2
([Wickham 2016](#ref-ggplot2)), plotly ([Sievert 2020](#ref-plotly)) and
DT ([Xie et al. 2025](#ref-DT)).
