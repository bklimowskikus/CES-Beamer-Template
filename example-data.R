# Simulated example data for the chart slides in template.qmd.
# Delete this file (and its source() line) once you use your own data.

set.seed(2026)

# survey: one row per respondent
ex_survey <- local({
  n <- 240
  party <- factor(sample(c("Party A", "Party B", "Party C"), n, replace = TRUE))
  income <- round(runif(n, 2, 12), 1)
  data.frame(party, income, trust = 3 + 0.35 * income + as.integer(party) * 0.8 + rnorm(n, 0, 1.2))
})

# vote shares by age group and party
ex_votes <- data.frame(
  age   = factor(rep(c("18-29", "30-49", "50-64", "65+"), each = 3)),
  party = rep(c("Party A", "Party B", "Party C"), times = 4),
  share = c(22, 30, 25,  28, 33, 21,  35, 30, 16,  44, 27, 11)
)

# turnout over time by place of residence
ex_turnout <- local({
  years <- seq(1991, 2023, by = 4)
  data.frame(
    year    = rep(years, 3),
    place   = rep(c("Rural", "Small towns", "Cities"), each = length(years)),
    turnout = c(40 + cumsum(rnorm(length(years), 1.2, 2)),
                43 + cumsum(rnorm(length(years), 1.5, 2)),
                47 + cumsum(rnorm(length(years), 1.8, 2)))
  )
})

# index scores by region
ex_regions <- data.frame(
  region = factor(rep(c("North", "South", "East", "West"), each = 300),
                  levels = c("North", "South", "East", "West")),
  score  = c(rnorm(300, 5.2, 1.4), rnorm(300, 4.6, 1.6), rnorm(300, 4.1, 1.5), rnorm(300, 5.6, 1.3))
)
