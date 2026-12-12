################################################################################
#                                                                              #
#          FUNCTION FOR PLOTTING CORRELATIONS WITH MARGINAL DENSITIES          #
#                                                                              #
################################################################################

r_scatter_density <- function(
    df,
    x_var,
    y_var,
    # smooth
    smooth_meth      = "lm",
    smooth_se        = TRUE,
    smooth_level     = .95,
    # aesthetics
    point_color      = "dimgray",
    point_fill       = "white",
    point_shape      = 21,
    point_size       = 2,
    smooth_color     = "black",
    smooth_fill      = "black",
    density_x_fill   = "black",
    density_y_fill   = "gray40",
    # labels
    x_label          = NULL,
    y_label          = NULL,
    # axis breaks & limits
    x_breaks         = waiver(),
    x_limits         = NULL,
    x_expand         = c(0, 0),
    y_breaks         = waiver(),
    y_limits         = NULL,
    y_expand         = c(0, 0),
    # correlation annotation
    add_corr         = FALSE,
    show_p           = TRUE,
    show_ci          = FALSE,
    digits           = 3,
    annotate_x       = Inf,
    annotate_y       = Inf,
    annotate_hjust   = 1.05,
    annotate_vjust   = 1.1,
    annotate_size    = 4,
    annotate_label_params = list(
      fill = ggplot2::alpha("white", 0.8),
      color = "black",
      label.size = 0
    )
) {
  #-----------------------------------------------------------------------------
  # tidy-eval variables
  x <- rlang::sym(x_var)
  y <- rlang::sym(y_var)
  
  #-----------------------------------------------------------------------------
  # base scatter + smooth
  p <- ggplot(df, aes(x = !!x, y = !!y)) +
    geom_point(
      color = point_color,
      fill  = point_fill,
      shape = point_shape,
      size  = point_size
    ) +
    geom_smooth(
      method = smooth_meth,
      se     = smooth_se,
      level  = smooth_level,
      color  = smooth_color,
      fill   = smooth_fill
    )
  
  #-----------------------------------------------------------------------------
  # side densities
  p <- p +
    ggside::geom_xsidedensity(
      aes(y = after_stat(density)),
      alpha = .5, 
      color = NA, 
      fill = density_x_fill
    ) +
    ggside::geom_ysidedensity(
      aes(x = after_stat(density)),
      alpha = .5, 
      color = NA, 
      fill = density_y_fill
    )
  
  #-----------------------------------------------------------------------------
  # labels + scales
  p <- p +
    labs(x = x_label, y = y_label) +
    scale_x_continuous(
      breaks = x_breaks, 
      limits = x_limits, 
      expand = x_expand
    ) +
    scale_y_continuous(
      breaks = y_breaks, 
      limits = y_limits, 
      expand = y_expand,
                       
      oob = scales::oob_keep
    ) +
    coord_cartesian(clip = "off")
  
  #-----------------------------------------------------------------------------
  # correlation annotation: Pearson (r) & Spearman (rho)
  if (add_corr) {
    
    # format
    fmt_corr <- function(x, digits = 3) {
      out <- format(round(x, digits), nsmall = digits)
      
      # remove leading zero
      out <- sub("^0\\.", ".", out)
      out <- sub("^-0\\.", "-.", out)
      
      out
    }
    
    # pearson
    pearson <- cor.test(df[[x_var]], df[[y_var]], method = "pearson")
    r_val   <- as.numeric(pearson$estimate)
    r_fmt <- fmt_corr(r_val, digits)
    
    # p formatting: p < .001 or p = .xyz (no leading zero)
    p1 <- pearson$p.value
    if (show_p) {
      if (p1 < .001) {
        p1_op  <- "<"
        p1_fmt <- ".001"
      } else {
        p1_op  <- "=="
        p1_fmt <- sub("^0\\.", ".", format(round(p1, digits), nsmall = digits))
      }
    }
    
    # line for pearson
    line_pearson <- if (show_p) {
      paste0(
        'italic(r) == "', r_fmt,
        '" ~ "," ~ italic(p) ', p1_op, ' "', p1_fmt, '"'
      )
    } else {
      paste0('italic(r) == "', r_fmt, '"')
    }
    
    # optional ci for pearson
    pearson_ci_line <- NULL
    if (show_ci && !is.null(pearson$conf.int)) {
      ci_low  <- format(round(pearson$conf.int[1], digits), nsmall = digits)
      ci_high <- format(round(pearson$conf.int[2], digits), nsmall = digits)
      pearson_ci_line <- paste0('"95% CI [', ci_low, ', ', ci_high, ']"')
    }
    
    # spearman
    spearman <- cor.test(df[[x_var]], df[[y_var]], method = "spearman", exact = FALSE)
    rho_val  <- as.numeric(spearman$estimate)
    rho_fmt <- fmt_corr(rho_val, digits)
    
    p2 <- spearman$p.value
    if (show_p) {
      if (p2 < .001) {
        p2_op  <- "<"
        p2_fmt <- ".001"
      } else {
        p2_op  <- "=="
        p2_fmt <- sub("^0\\.", ".", format(round(p2, digits), nsmall = digits))
      }
    }
    
    # Line for Spearman (italic rho and italic p)
    line_spearman <- if (show_p) {
      paste0(
        'italic(rho) == "', rho_fmt,
        '" ~ "," ~ italic(p) ', p2_op, ' "', p2_fmt, '"'
      )
    } else {
      paste0('italic(rho) == "', rho_fmt, '"')
    }
    
    # optional CI for spearman
    spearman_ci_line <- NULL
    if (show_ci && !is.null(spearman$conf.int)) {
      ci_low_s  <- format(round(spearman$conf.int[1], digits), nsmall = digits)
      ci_high_s <- format(round(spearman$conf.int[2], digits), nsmall = digits)
      spearman_ci_line <- paste0('"95% CI [', ci_low_s, ', ', ci_high_s, ']"')
    }
    
    # combine lines using plotmath's atop() for multi-line annotation
    lines <- c(line_pearson, pearson_ci_line, line_spearman, spearman_ci_line)
    lines <- lines[!vapply(lines, is.null, logical(1))]
    
    label_pm <- lines[[1]]
    if (length(lines) > 1) {
      for (i in 2:length(lines)) {
        label_pm <- paste0("atop(", label_pm, ", ", lines[[i]], ")")
      }
    }
    
    # annotate in the main panel (works with ggside)
    p <- p +
      annotate(
        "label",
        x = annotate_x,
        y = annotate_y,
        label = label_pm,
        size = annotate_size,
        hjust = annotate_hjust,
        vjust = annotate_vjust,
        fill = annotate_label_params$fill,
        color = annotate_label_params$color,
        label.size = annotate_label_params$label.size,
        parse = TRUE  # enable plotmath parsing for italic r, rho, and p
      )
  }
  
  p
}