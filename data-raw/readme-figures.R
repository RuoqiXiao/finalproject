# Generates the figures shown on the README / pkgdown home page.
# Run from the package root: Rscript data-raw/readme-figures.R
devtools::load_all(quiet = TRUE)
library(ggplot2)
data("gunleg", package = "finalproject")
data("cdcfiremort", package = "finalproject")

panel <- restrictiveness_panel(gunleg, 1990:2024)
panel$region <- state_region(panel$abb)

p1 <- ggplot(panel, aes(year, net_index, colour = region)) +
  geom_line(aes(group = state), alpha = 0.15) +
  geom_smooth(method = "loess", span = 0.5, se = FALSE, linewidth = 1.3) +
  labs(x = NULL, y = "Net restrictiveness index", colour = "Census region",
       title = "State firearm law has diverged since 1990",
       subtitle = "Restrictive minus permissive state provisions in force; thin lines are states, thick lines loess trends") +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom")
ggsave("man/figures/README-legislation-trend.png", p1, width = 8, height = 5, dpi = 150, bg = "white")

f24 <- subset(cdcfiremort, YEAR == 2024)
f24$abb <- ifelse(f24$Location == "District of Columbia", "DC",
                  state.abb[match(f24$Location, state.name)])
p24 <- subset(panel, year == 2024)
f24 <- merge(f24, p24[, c("abb", "net_index", "region")], by = "abb")
p2 <- ggplot(f24, aes(net_index, Death.Rate)) +
  geom_smooth(method = "loess", span = 0.9, colour = "grey30", fill = "grey85") +
  geom_point(aes(colour = region), alpha = 0) +
  geom_text(aes(label = abb, colour = region), size = 3.3, fontface = "bold",
            show.legend = FALSE) +
  guides(colour = guide_legend(override.aes = list(alpha = 1, size = 3))) +
  labs(x = "Net restrictiveness index of state firearm law, 2024",
       y = "Firearm deaths per 100,000 (age-adjusted)", colour = "Census region",
       title = "States with more restrictive gun laws have lower firearm mortality",
       subtitle = "50 states and DC, 2024; loess fit with 95% band") +
  theme_minimal(base_size = 12) + theme(legend.position = "bottom")
ggsave("man/figures/README-mortality-vs-laws.png", p2, width = 8, height = 5.5, dpi = 150, bg = "white")
