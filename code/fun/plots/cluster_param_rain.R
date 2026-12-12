################################################################################
#                                                                              #
#           FUNCTION FOR PLOTTING CLUSTER-BASED PARAMETER ESTIMATES            #
#                                                                              #
################################################################################

cluster_param_rain <- function(
    df,
    param,
    cluster_var,
    y_label,
    y_breaks,
    y_limits,
    vir_begin = vir_begin,
    vir_end = vir_end,
    vir_opt = vir_opt,
    fill_labels = NULL
) {
  
  # convert cluster_var string to symbol
  group_var <- rlang::sym(cluster_var)
  
  # summary statistics
  df_sum <- dstats_summary(
    data = df |> dplyr::filter(param == !!param),
    group_vars = cluster_var,
    dv = "value"
  )
  
  # raincloud plot
  ggplot(
    data = df |> dplyr::filter(param == !!param),
    aes(
      x = !!group_var,
      y = value,
      color = !!group_var,
      fill = !!group_var
    )
  ) +
    ggrain::geom_rain(
      rain.side = "r",
      id.long.var = "participant_id",
      boxplot.args = list(
        color = "black",
        linewidth = .75,
        notch = TRUE,
        outlier.shape = NA,
        show.legend = FALSE
      ),
      boxplot.args.pos = list(
        width = .2,
        position = position_nudge(x = .3)
      ),
      point.args = list(
        alpha = 1/3,
        size = 2,
        show.legend = FALSE
      ),
      point.args.pos = list(
        position = position_jitter(
          width = .1,
          seed = seed
        )
      ),
      violin.args = list(
        alpha = .5,
        color = NA,
        adjust = 1.5,
        quantiles = FALSE,
        trim = FALSE
      ),
      violin.args.pos = list(
        position = position_nudge(x = .3)
      )
    ) +
    geom_crossbar(
      data = df_sum,
      aes(
        x = !!group_var,
        y = mean,
        ymin = ci95.lb,
        ymax = ci95.ub
      ),
      stat = "identity",
      color = "black",
      alpha = 2/3,
      width = .3,
      show.legend = FALSE
    ) +
    labs(
      x = "Cluster",
      y = y_label
    ) + 
    guides(
      color = "none",
      fill = "none"
    ) +
    scale_x_discrete(labels = fill_labels) +
    scale_y_continuous(
      breaks = y_breaks,
      limits = y_limits,
      expand = c(0,0)
    ) +
    scale_fill_viridis_d(
      name = NULL,
      begin = vir_begin,
      end = vir_end,
      option = vir_opt,
      aesthetics = c("color", "fill")
    ) +
    coord_cartesian(clip = "off") +
    plot.theme
}