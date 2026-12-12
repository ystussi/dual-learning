################################################################################
#                                                                              #
#                FUNCTION FOR COMPUTING DESCRIPTIVE STATISTICS                 #
#                                                                              #
################################################################################

#-------------------------------------------------------------------------------
# INPUTS ARGUMENTS:
#-------------------------------------------------------------------------------
# data       - dataframe
# group_vars - grouping variables (e.g., "group_var1") 
#              For multiple grouping variables: c("group_var1", "group_var2")
# dv         - dependent variable
#-------------------------------------------------------------------------------
# created on 2026-02-10 by YS
# last updated on 2026-02-10 by YS

dstats_summary <- function(data, group_vars, dv) {
  data |>
    dplyr::group_by(across(all_of(group_vars))) |>
    dplyr::summarize(
      n = n_distinct(participant_id),
      mean = mean(.data[[dv]], na.rm = TRUE),
      sd = sd(.data[[dv]], na.rm = TRUE),
      sem = sd / sqrt(n),
      ci95.lb = mean - qnorm(.975) * sem,
      ci95.ub = mean + qnorm(.975) * sem,
      median = median(.data[[dv]], na.rm = TRUE),
      min = min(.data[[dv]], na.rm = TRUE),
      max = max(.data[[dv]], na.rm = TRUE),
      range = max - min,
      quantile.0 = quantile(.data[[dv]], 0, na.rm = TRUE, type = 8, names = FALSE),
      quantile.25 = quantile(.data[[dv]], 0.25, na.rm = TRUE, type = 8, names = FALSE),
      quantile.50 = quantile(.data[[dv]], 0.5, na.rm = TRUE, type = 8, names = FALSE),
      quantile.75 = quantile(.data[[dv]], 0.75, na.rm = TRUE, type = 8, names = FALSE),
      quantile.100 = quantile(.data[[dv]], 1, na.rm = TRUE, type = 8, names = FALSE),
      .groups = "drop"
    )
}