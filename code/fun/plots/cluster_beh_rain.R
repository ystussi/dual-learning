################################################################################
#                                                                              #
#             FUNCTION FOR PLOTTING CLUSTER-BASED BEHAVIORAL DATA              #
#                                                                              #
################################################################################

cluster_beh_rain <- function(
    df,
    df_stats,
    cluster_var,       
    cluster_level,     
    facet_var,
    y_var = "stage1_enter",
    x_label = "Phase",
    y_label = "Proportion of enter choice",
    facet_labeller,
    seed = seed,
    violin_nudge = c(-.3,.3),
    vir_begin = vir_begin,
    vir_end = vir_end,
    vir_opt = vir_opt
){
  
  # convert strings to symbols for tidy-eval
  cluster_sym <- rlang::sym(cluster_var)
  facet_sym <- rlang::sym(facet_var)
  y_sym <- rlang::sym(y_var)
  
  # filter datasets
  df_filt <- df |> dplyr::filter(!!cluster_sym == cluster_level)
  df_stats_filt <- df_stats |> dplyr::filter(!!cluster_sym == cluster_level)
  
  # build plot
  ggplot(
    data = df_filt,
    aes(
      x = condition,
      y = !!y_sym,
      color = condition,
      fill = condition
    )
  ) +
    ggrain::geom_rain(
      rain.side = "f",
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
        position = position_nudge(x = c(-.3,.3))
      ),
      line.args = list(
        alpha = .1,
        color = "dimgray",
        linewidth = 2/3
      ),
      line.args.pos = list(
        position = position_jitter(width = .1, seed = seed)
      ),
      point.args = list(
        alpha = 1/3,
        size = 2,
        show.legend = FALSE
      ),
      point.args.pos = list(
        position = position_jitter(width = .1, seed = seed)
      ),
      violin.args = list(
        alpha = .5,
        color = NA,
        adjust = 1.5,
        quantiles = FALSE,
        trim = FALSE
      ),
      violin.args.pos = list(
        position = position_nudge(x = violin_nudge)
      )
    ) +
    geom_crossbar(
      data = df_stats_filt,
      aes(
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
    facet_grid(
      rows = NULL,
      cols = vars(!!facet_sym),
      labeller = facet_labeller,
      switch = "x"
    ) +
    labs(
      x = x_label,
      y = y_label
    ) +
    guides(color = "none") +
    scale_y_continuous(
      breaks = seq(0,1,.25),
      limits = c(0,1),
      expand = c(0,0)
    ) +
    scale_fill_viridis_d(
      name = NULL,
      begin = vir_begin,
      end = vir_end,
      option = vir_opt,
      direction = -1,
      aesthetics = c("color", "fill"),
      labels = c("Valued", "Devalued")
    ) +
    coord_cartesian(clip = "off") +
    plot.theme +
    theme(
      strip.placement = "outside",
      axis.text.x = element_blank(),
      strip.text.x = element_text(size = 16, face = "plain"),
      axis.ticks.x = element_blank()
    )
}