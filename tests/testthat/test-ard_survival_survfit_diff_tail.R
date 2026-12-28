skip_if_pkg_not_installed(c("survival", "broom"))

test_that("ard_survival_survfit_diff() preserves small nonzero p-values", {
  for (events in c(10, 19)) {
    time <- c(rep(1, events), rep(2, 20 - events), 1, rep(2, 19))
    data <- data.frame(
      time = time, event = as.integer(time == 1),
      group = rep(c("A", "B"), each = 20)
    )
    fit <- survival::survfit(survival::Surv(time, event) ~ group, data = data)
    result <- ard_survival_survfit_diff(fit, times = 1)
    actual <- result$stat[[which(result$stat_name == "p.value")]]

    # At the single event time per group, Greenwood's variance is S * (1-S) / n.
    survival_prob <- 1 - c(events, 1) / 20
    z <- abs(diff(survival_prob)) / sqrt(sum(survival_prob * (1 - survival_prob) / 20))
    expected <- 2 * stats::integrate(stats::dnorm, z, Inf, abs.tol = 0)$value

    expect_equal(actual / expected, 1)
  }
})
