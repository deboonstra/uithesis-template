# script.R
#
# Example analysis for the thesis template: an ordinary least squares
# (OLS) regression fit to Fisher's iris data. The script writes
#
# figures/ch-03/ols-observed-predicted.pdf  observed vs predicted (Chapter 3)
# figures/appendix-a/ols-residuals.pdf      residual histogram (Appendix A)
# tables/ch-03/ols-estimates.tex            parameter estimates (Chapter 3)
#
# The chapters pull these files in with \thesisfig and \input, so rerunning
# this script and rebuilding the PDF updates the thesis.

# Loading packages ####
library(here)
library(ggplot2)
library(knitr)
library(kableExtra)

# Model ####

# Sepal length regressed on sepal width, petal length, and species
# (setosa is the reference level)
fit <- lm(Sepal.Length ~ Sepal.Width + Petal.Length + Species, data = iris)
summary(fit)

plot_data <- data.frame(
  observed = iris$Sepal.Length,
  predicted = fitted(fit),
  residual = residuals(fit),
  species = iris$Species
)

# Figure: observed vs predicted ####

# Color-blind safe colors (Okabe-Ito), paired with point shapes so the
# species can be told apart without relying on color alone
species_colors <- c(
  setosa = "#E69F00",
  versicolor = "#0072B2",
  virginica = "#009E73"
)
species_shapes <- c(setosa = 16, versicolor = 17, virginica = 15)

axis_limits <- range(c(plot_data$observed, plot_data$predicted))

fig_obs_pred <- ggplot2::ggplot(
  plot_data,
  ggplot2::aes(x = predicted, y = observed)
) +
  ggplot2::geom_abline(
    intercept = 0,
    slope = 1,
    linetype = "dashed",
    color = "grey40"
  ) +
  ggplot2::geom_point(
    ggplot2::aes(color = species, shape = species),
    size = 2,
    alpha = 0.8
  ) +
  ggplot2::scale_color_manual(values = species_colors, name = "Species") +
  ggplot2::scale_shape_manual(values = species_shapes, name = "Species") +
  ggplot2::coord_equal(xlim = axis_limits, ylim = axis_limits) +
  ggplot2::labs(
    x = "Predicted sepal length (cm)",
    y = "Observed sepal length (cm)"
  ) +
  ggplot2::theme_bw(base_size = 12) +
  ggplot2::theme(legend.position = "bottom")

ggplot2::ggsave(
  filename = here::here("figures", "ch-03", "ols-observed-predicted.pdf"),
  plot = fig_obs_pred,
  width = 6.5,
  height = 4.5
)

# Figure: residual histogram (appendix) ####

fig_resid <- ggplot2::ggplot(plot_data, ggplot2::aes(x = residual)) +
  ggplot2::geom_histogram(
    binwidth = 0.1,
    boundary = 0,
    fill = "grey70",
    color = "grey20"
  ) +
  ggplot2::geom_vline(xintercept = 0, linetype = "dashed") +
  ggplot2::labs(x = "Residual (cm)", y = "Number of flowers") +
  ggplot2::theme_bw(base_size = 12)

ggplot2::ggsave(
  filename = here::here("figures", "appendix-a", "ols-residuals.pdf"),
  plot = fig_resid,
  width = 6.5,
  height = 4
)

# Table: parameter estimates ####

coefs <- summary(fit)$coefficients

term_labels <- c(
  "(Intercept)" = "Intercept",
  "Sepal.Width" = "Sepal width",
  "Petal.Length" = "Petal length",
  "Speciesversicolor" = "Species: versicolor",
  "Speciesvirginica" = "Species: virginica"
)

format_p <- function(p) {
  ifelse(p < 0.001, "$<$0.001", formatC(p, format = "f", digits = 3))
}

estimates <- data.frame(
  term = term_labels[rownames(coefs)],
  estimate = formatC(coefs[, "Estimate"], format = "f", digits = 3),
  se = formatC(coefs[, "Std. Error"], format = "f", digits = 3),
  statistic = formatC(coefs[, "t value"], format = "f", digits = 2),
  p_value = format_p(coefs[, "Pr(>|t|)"])
)
row.names(estimates) <- NULL

# Negative numbers get a true minus sign in math mode
for (col in c("estimate", "statistic")) {
  estimates[[col]] <- sub("^-(.*)$", "$-$\\1", estimates[[col]])
}

# Only the tabular is written to the file. The caption, label, and font
# size are set in the chapter, inside the thesistbl environment.
# table.envir = NULL drops the surrounding table float, but kableExtra
# leaves an empty \begin{}...\end{} behind, which the gsub() calls remove.
ols_table <- knitr::kable(
  estimates,
  format = "latex",
  booktabs = TRUE,
  escape = FALSE,
  align = "lrrrr",
  row.names = FALSE,
  col.names = c("Term", "Estimate", "SE", "$t$", "$p$-value")
) |>
  kableExtra::kable_styling(table.envir = NULL) |>
  gsub(pattern = "\\\\begin\\{\\}", replacement = "", x = _) |>
  gsub(pattern = "\\\\end\\{\\}", replacement = "", x = _)

writeLines(
  text = ols_table,
  con = here::here("tables", "ch-03", "ols-estimates.tex")
)

# Table: fit statistics (appendix) ----------------------------------------

fit_summary <- summary(fit)
f_stat <- fit_summary$fstatistic

# Values are formatted as text first, so each row can have its own
# number of decimal places
fit_stats <- data.frame(
  statistic = c(
    "Number of flowers ($n$)",
    "Number of parameters ($p$)",
    "Residual standard error ($\\widehat{\\sigma}$)",
    "$R^{2}$",
    "Adjusted $R^{2}$",
    sprintf(
      "$F$ statistic (%d and %d df)",
      f_stat[["numdf"]],
      f_stat[["dendf"]]
    ),
    "Smallest residual",
    "Largest residual"
  ),
  value = c(
    as.character(nobs(fit)),
    as.character(length(coef(fit))),
    formatC(fit_summary$sigma, format = "f", digits = 3),
    formatC(fit_summary$r.squared, format = "f", digits = 3),
    formatC(fit_summary$adj.r.squared, format = "f", digits = 3),
    formatC(f_stat[["value"]], format = "f", digits = 1),
    formatC(min(residuals(fit)), format = "f", digits = 2),
    formatC(max(residuals(fit)), format = "f", digits = 2)
  )
)
fit_stats$value <- sub("^-(.*)$", "$-$\\1", fit_stats$value)

fit_table <- knitr::kable(
  fit_stats,
  format = "latex",
  booktabs = TRUE,
  linesep = "",
  escape = FALSE,
  align = "lr",
  row.names = FALSE,
  col.names = c("Statistic", "Value")
) |>
  kableExtra::kable_styling(table.envir = NULL) |>
  gsub(pattern = "\\\\begin\\{\\}", replacement = "", x = _) |>
  gsub(pattern = "\\\\end\\{\\}", replacement = "", x = _)

writeLines(
  text = fit_table,
  con = here::here("tables", "appendix-a", "ols-fit.tex")
)
