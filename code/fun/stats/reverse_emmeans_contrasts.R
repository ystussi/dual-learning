################################################################################
#                                                                              #
#                 FUNCTION FOR REVERSING EMMEANS CONTRASTS                     #
#                                                                              #
################################################################################

#-------------------------------------------------------------------------------
# INPUTS ARGUMENTS:
#-------------------------------------------------------------------------------
# df - emmeans contrast dataframe
# contrast_col - column with contrast (string) 
# or_col - column with odds ratio
# or_lb_col - column with lower bound of confidence interval around odds ratio
# or_ub_col - column with upper bound of confidence interval around odds ratio
# z_col - column with z-statistics
#-------------------------------------------------------------------------------
# created on 2026-07-07 by YS
# last updated on 2026-07-07 by YS

# REVERSE CONTRASTS
reverse_emmeans_contrasts <- function(
    df,
    contrast_col = "contrast",
    or_col = "odds.ratio",
    or_lb_col = "asymp.LCL",
    or_ub_col = "asymp.UCL",
    z_col = "z.ratio"
) {
  
  df |> 
    dplyr::mutate(
      # reverse contrast names
      !!contrast_col := stringr::str_replace(
        .data[[contrast_col]],
        "(.+) / (.+)",
        "\\2 / \\1"
      ),
      
      # reverse odds ratios and OR CIs
      !!or_col := 1 / .data[[or_col]],
      
      "{or_lb_col}_tmp" := 1 / .data[[or_ub_col]],
      "{or_ub_col}_tmp" := 1 / .data[[or_lb_col]],
      
      # reverse test statistic
      !!z_col := -.data[[z_col]],
    ) |> 
    dplyr::select(
      -all_of(c(or_lb_col, or_ub_col))
    ) |> 
    dplyr::rename(
      !!or_lb_col := paste0(or_lb_col, "_tmp"),
      !!or_ub_col := paste0(or_ub_col, "_tmp")
    )
}