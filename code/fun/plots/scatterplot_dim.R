################################################################################
#                                                                              #
#             FUNCTION FOR PLOTTING SCATTERPLOT WITH 3 DIMENSIONS              #
#                                                                              #
################################################################################

scatterplot_dim <- function(
    data,
    x_var,
    y_var,
    color_var,
    x_label,
    y_label,
    legend_title,
    breaks,
    limits,
    color_opt = vir_opt2
) {
  
  ggplot(
    data = data,
    aes(
      x = .data[[x_var]],
      y = .data[[y_var]],
      color = .data[[color_var]]
    )
  ) +
    geom_point(alpha = 3/4) +
    labs(
      x = x_label,
      y = y_label
    ) +
    scale_x_continuous(
      breaks = seq(0, 1, .25),
      limits = c(0, 1),
      expand = c(0, 0)
    ) +
    scale_y_continuous(
      breaks = seq(0, 1, .25),
      limits = c(0, 1),
      expand = c(0, 0)
    ) +
    scale_color_viridis_c(
      name   = legend_title,
      begin  = 0,
      end    = 1,
      option = vir_opt2,
      breaks = breaks,
      limits = limits
    ) +
    coord_cartesian(clip = "off") +
    plot.theme +
    theme(
      legend.direction = "horizontal",
      legend.position = "top",
      legend.justification = "center",
      legend.text = element_text(size = 10),
      legend.title = element_text(size = 14, face = "bold", hjust = .5),
      legend.title.position = "top"
    )
}