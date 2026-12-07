# Pairwise + Triple Venn Diagrams — Universal Shiny App (CORRECTED v2)

library(ggtext)
library(shiny)
library(ggplot2)
library(colourpicker)   
library(dplyr)
library(patchwork)
library(eulerr)
library(svglite)
library(grid)


# ── UI ──────────────────────────────────────────────────────
ui <- fluidPage(
  
  tags$head(tags$style(HTML("
    body { font-family: 'Helvetica Neue', Arial, sans-serif; background: #f7f7f7; }
    .well { background: #ffffff; border: 1px solid #ddd; border-radius: 6px; }
    h2 { color: #2c3e50; font-weight: 700; }
    .section-title { color: #555; font-size: 13px; font-weight: 600;
                     text-transform: uppercase; letter-spacing: 0.5px;
                     margin-top: 14px; margin-bottom: 4px; }
    .drill-box { background: #fff; border: 1px solid #ddd; border-radius: 6px;
                 padding: 14px; margin-top: 10px; }
    table.drill-table { width: 100%; border-collapse: collapse; font-size: 13px; }
    table.drill-table th { background: #2c3e50; color: white; padding: 8px 10px;
                           text-align: left; }
    table.drill-table td { padding: 6px 10px; border-bottom: 1px solid #eee; }
    table.drill-table tr:nth-child(even) { background: #f9f9f9; }
  "))),
  
  titlePanel(
    div(h2("Venn Multiples"),
        p(style = "color:#777; font-size:14px; margin-top:-8px;",
          "Upload a CSV — one column per group. Switch between pairwise and 3-group comparisons."))
  ),
  
  sidebarLayout(
    sidebarPanel(width = 3,
                 
                 # ── 1. Data ───────────────────────────────────────────
                 div(class = "section-title", "1 · Data"),
                 fileInput("file", "Upload CSV File",
                           accept = ".csv", buttonLabel = "Browse…",
                           placeholder = "No file selected"),
                 checkboxInput("use_example", "Use example dataset (4 groups, no upload needed)", value = FALSE),
                 tags$hr(),
                 
                 # ── 2. Rename groups ──────────────────────────────────
                 div(class = "section-title", "2 · Rename Groups (optional)"),
                 uiOutput("rename_ui"),
                 tags$hr(),
                 
                 # ── 3. Colors ─────────────────────────────────────────
                 div(class = "section-title", "3 · Group Colors"),
                 uiOutput("color_ui"),
                 tags$hr(),
                 
                 # ── 4. Plot controls ──────────────────────────────────
                 div(class = "section-title", "4 · Plot Controls"),
                 radioButtons("mode", "Comparison Mode",
                              choices = c("Pairwise (2 groups)" = "pair",
                                          "Triple (3 groups)"   = "triple"),
                              selected = "pair", inline = TRUE),
                 radioButtons("area_scale", "Area scaling",
                              choices = c("Global (common scale)" = "global",
                                          "Independent (fit each panel)" = "local"),
                              selected = "global"),
                 sliderInput("alpha",  "Circle transparency", 0.1, 0.8, 0.35, 0.05),
                 sliderInput("lbl_sz", "Label font size",     2,   7,   4,    0.5),
                 checkboxInput("show_n", "Show group totals in title", value = TRUE),
                 tags$hr(),
                 
                 # ── 5. Export ─────────────────────────────────────────
                 div(class = "section-title", "5 · Export"),
                 downloadButton("dl_plot",  "Download Plot (PNG)",
                                style = "width:100%; white-space:normal; text-align:left;"),
                 br(), br(),
                 downloadButton("dl_table", "Download Overlap Table (CSV)",
                                style = "width:100%; white-space:normal; text-align:left;"),
                 br(), br(),
                 downloadButton("dl_drill", "Download Explore-a-Pair (CSV)",
                                style = "width:100%; white-space:normal; text-align:left;"),
                 br(), br(),
                 div(class = "section-title", "Download Individual Plot"),
                 uiOutput("pick_individual"),
                 radioButtons("dl_format", "Format",
                              choices = c("PNG" = "png", "SVG" = "svg"),
                              inline = TRUE),
                 downloadButton("dl_individual", "Download Selected Plot",
                                style = "width:100%; white-space:normal; text-align:left;")
    ),
    
    mainPanel(width = 9,
              
              plotOutput("venn_grid", height = "650px"),
              textOutput("fit_notice"),
              br(),
              
              # ── Explore section ───────────────────────────────────
              div(style = "background:#fff; border:1px solid #ddd; border-radius:6px; padding:14px;",
                  h4(style = "color:#2c3e50; margin-top:0;",
                     "\U0001F50D Explore a Comparison — see the actual items"),
                  p(style = "color:#777; font-size:13px; margin-bottom:10px;",
                    "Pick groups and click Show Items to see unique and shared elements."),
                  fluidRow(
                    column(3, uiOutput("pick_group1")),
                    column(3, uiOutput("pick_group2")),
                    column(3, uiOutput("pick_group3")),   # shown only in triple mode
                    column(3, br(),
                           actionButton("show_items", "Show Items \u2192",
                                        style = "background:#2c3e50; color:white; border:none;
                                       border-radius:4px; padding:8px 20px; margin-top:2px;"))
                  ),
                  br(),
                  uiOutput("drill_results")
              ),
              br(),
              
              div(class = "section-title", "Summary Table — All Overlaps"),
              tableOutput("overlap_table")
    )
  )
)

# ── Server ──────────────────────────────────────────────────
server <- function(input, output, session) {
  
  # ── Helper function to clean data (removes NA AND empty strings) ────
  clean_vector <- function(v) {
    v <- na.omit(v)
    v <- v[!is.na(v)]
    v <- trimws(as.character(v))
    v <- v[v != ""]
    unique(v)
  }
  
  # Default colors
  base_colors <- c("#1b9e77","#7570b3","#d95f02","#e7298a",
                   "#1f78b4","#33a02c","#ff7f00","#6a3d9a",
                   "#b15928","#a6cee3")
  
  # ── Load data ─────────────────────────────────────────────
  raw_df <- reactive({
    if (input$use_example) {
      set.seed(42)
      n <- 50
      data.frame(
        GroupA = sample(1:100, n, replace = FALSE),
        GroupB = sample(1:100, n, replace = FALSE),
        GroupC = sample(1:100, n, replace = FALSE),
        GroupD = sample(1:100, n, replace = FALSE)
      )
    } else {
      req(input$file)
      read.csv(input$file$datapath, stringsAsFactors = FALSE, colClasses = "character", check.names = FALSE)
    }
  })
  
  # ── Rename inputs ─────────────────────────────────────────
  output$rename_ui <- renderUI({
    df <- raw_df(); cols <- colnames(df)
    lapply(seq_along(cols), function(i)
      textInput(paste0("label_", i), paste("Column:", cols[i]),
                value = cols[i], width = "100%"))
  })
  
  group_labels <- reactive({
    df <- raw_df(); cols <- colnames(df)
    sapply(seq_along(cols), function(i) {
      val <- input[[paste0("label_", i)]]
      if (is.null(val) || trimws(val) == "") cols[i] else trimws(val)
    })
  })
  
  # ── Color pickers ─────────────────────────────────────────
  output$color_ui <- renderUI({
    labels <- group_labels()
    lapply(seq_along(labels), function(i)
      colourInput(paste0("color_", i),
                  label = paste("Color for", labels[i]),
                  value = base_colors[((i-1) %% length(base_colors)) + 1]))
  })
  
  group_colors <- reactive({
    labels <- group_labels()
    clrs <- sapply(seq_along(labels), function(i) {
      val <- input[[paste0("color_", i)]]
      if (is.null(val)) base_colors[((i-1) %% length(base_colors)) + 1] else val
    })
    setNames(clrs, labels)
  })
  
  # ── Build a colored markdown title as a thin ggplot strip ──
  # (eulerr's own title is plain text, so we keep the colored
  #  per-panel title as a small ggplot stacked above the diagram.)
  title_strip <- function(title_str, size = 15, lineheight = 1.1) {
    ggplot() + theme_void() + labs(title = title_str) +
      theme(plot.title = element_markdown(hjust = 0.5, size = size,
                                          lineheight = lineheight,
                                          margin = margin(b = 1)),
            plot.background = element_rect(fill = "white", color = NA),
            plot.margin = margin(1, 1, 0, 1))
  }
  
  # ── Fit geometry once per comparison ───────────────────────
  # Areas are expressed in element-count units. A single uniform
  # rescaling preserves all relative areas and overlap geometry.
  fit_comparison <- function(sets, labels) {
    m <- length(sets)
    ids <- LETTERS[seq_len(m)]
    totals <- setNames(lengths(sets), ids)
    values <- unique(unlist(sets, use.names = FALSE))
    masks <- seq_len(2^m - 1L)
    region_names <- vapply(masks, function(mask) {
      paste(ids[bitwAnd(mask, 2^(seq_len(m)-1L)) != 0], collapse = "&")
    }, character(1))
    membership <- integer(length(values))
    for (j in seq_len(m)) {
      membership <- membership + as.integer(values %in% sets[[j]]) * 2^(j-1L)
    }
    combo <- setNames(tabulate(membership, nbins = length(masks)), region_names)
    active <- ids[totals > 0]
    geom <- data.frame(h = numeric(), k = numeric(), a = numeric(),
                       b = numeric(), phi = numeric(), id = character())
    diag_error <- 0
    if (length(active) == 1L) {
      r <- sqrt(totals[active] / pi)
      geom <- data.frame(h = 0, k = 0, a = unname(r), b = unname(r),
                         phi = 0, id = active)
    } else if (length(active) >= 2L) {
      keep <- vapply(strsplit(names(combo), "&", fixed = TRUE),
                     function(x) all(x %in% active), logical(1))
      fit <- eulerr::euler(combo[keep], input = "disjoint",
                            shape = if (length(active) == 2L) "circle" else "ellipse")
      geom <- as.data.frame(coef(fit))
      geom$id <- rownames(geom)
      geom <- geom[match(active, geom$id), , drop = FALSE]
      if (any(!is.finite(as.matrix(geom[, c("h", "k", "a", "b", "phi")]))) ||
          any(geom$a <= 0 | geom$b <= 0)) stop("Invalid fitted ellipse geometry.")
      # Normalize total fitted set area to total observed set size.
      # This is one factor per fit, NOT one factor per ellipse.
      factor <- sqrt(sum(totals) / sum(pi * geom$a * geom$b))
      geom[, c("h", "k", "a", "b")] <- geom[, c("h", "k", "a", "b")] * factor
      diag_error <- fit$diagError
    }
    # Exact axis-aligned bounds of rotated ellipses.
    if (nrow(geom)) {
      dx <- sqrt((geom$a*cos(geom$phi))^2 + (geom$b*sin(geom$phi))^2)
      dy <- sqrt((geom$a*sin(geom$phi))^2 + (geom$b*cos(geom$phi))^2)
      xr <- range(geom$h-dx, geom$h+dx)
      yr <- range(geom$k-dy, geom$k+dy)
      geom$h <- geom$h - mean(xr)
      geom$k <- geom$k - mean(yr)
      half <- max(diff(xr), diff(yr))/2
    } else half <- 0
    list(geom = geom, totals = totals, labels = labels, combo = combo,
         region_names = region_names, half = half, diag_error = diag_error)
  }

  # ── Find positions inside the correct disjoint regions ──────
  # Candidate points are scored by their distance from boundaries
  # in normalized ellipse coordinates. Very small regions may not
  # contain a sampled point; report their counts separately.
  region_positions <- function(model) {
    g <- model$geom
    out <- data.frame(x = numeric(), y = numeric(), Count = integer())
    missing <- character()
    if (!nrow(g)) return(list(points = out, missing = missing))
    lim <- model$half
    axis <- seq(-lim, lim, length.out = 181)
    xy <- expand.grid(x = axis, y = axis)
    # Add ellipse centers and samples just inside/outside boundaries.
    theta <- seq(0, 2*pi, length.out = 721)
    for (j in seq_len(nrow(g))) {
      e <- g[j, ]
      xy <- rbind(xy, data.frame(x = e$h, y = e$k))
      for (r in c(0.98, 0.999, 1.001, 1.02)) {
        u <- r*e$a*cos(theta); v <- r*e$b*sin(theta)
        xy <- rbind(xy, data.frame(x = e$h + u*cos(e$phi)-v*sin(e$phi),
                                  y = e$k + u*sin(e$phi)+v*cos(e$phi)))
      }
    }
    mask <- integer(nrow(xy)); clearance <- rep(Inf, nrow(xy))
    for (j in seq_len(nrow(g))) {
      e <- g[j, ]; dx <- xy$x-e$h; dy <- xy$y-e$k
      rho <- sqrt(((dx*cos(e$phi)+dy*sin(e$phi))/e$a)^2 +
                  ((-dx*sin(e$phi)+dy*cos(e$phi))/e$b)^2)
      mask <- mask + as.integer(rho < 1) * 2^(match(e$id, names(model$totals))-1L)
      clearance <- pmin(clearance, abs(rho-1)*min(e$a,e$b))
    }
    for (i in which(model$combo > 0)) {
      candidates <- which(mask == i)
      if (length(candidates)) {
        best <- candidates[which.max(clearance[candidates])]
        out <- rbind(out, data.frame(x = xy$x[best], y = xy$y[best],
                                     Count = unname(model$combo[i])))
      } else {
        missing <- c(missing, paste0(model$region_names[i], "=", model$combo[i]))
      }
    }
    list(points = out, missing = missing)
  }

  # ── Draw fitted ellipses on a fixed square coordinate system ─
  draw_comparison <- function(model, half, colors, alpha, lbl_sz, show_n) {
    g <- model$geom
    labels <- model$labels
    ids <- names(model$totals)
    pcols <- setNames(unname(colors[labels]), ids)
    theta <- seq(0, 2*pi, length.out = 721)
    polygons <- lapply(seq_len(nrow(g)), function(j) {
      e <- g[j, ]; u <- e$a*cos(theta); v <- e$b*sin(theta)
      data.frame(x = e$h + u*cos(e$phi)-v*sin(e$phi),
                 y = e$k + u*sin(e$phi)+v*cos(e$phi), id = e$id)
    })
    p <- ggplot()
    if (length(polygons)) {
      poly <- do.call(rbind, polygons)
      p <- p + geom_polygon(data = poly, aes(x, y, group = id, fill = id),
                            alpha = alpha, colour = NA) +
        geom_path(data = poly, aes(x, y, group = id, colour = id), linewidth = 0.6) +
        scale_fill_manual(values = pcols) + scale_colour_manual(values = pcols)
    }
    p <- p + geom_text(data = model$positions$points, aes(x, y, label = Count),
                       size = lbl_sz, colour = "gray20") +
      coord_fixed(xlim = c(-half, half), ylim = c(-half, half), expand = FALSE) +
      theme_void() + theme(legend.position = "none", plot.margin = margin(0,0,0,0),
                           plot.background = element_rect(fill = "white", colour = NA))
    # Force a square physical viewport even in rectangular grid cells.
    square <- grid::grobTree(ggplotGrob(p), vp = grid::viewport(
      width = grid::unit(1, "snpc"), height = grid::unit(1, "snpc")))
    title_parts <- vapply(seq_along(labels), function(j) {
      label <- htmltools::htmlEscape(labels[j])
      if (show_n) label <- paste0(label, " (", model$totals[j], ")")
      paste0("<span style='color:", pcols[j], "'>**", label, "**</span>")
    }, character(1))
    title_str <- paste(title_parts, collapse = if (length(ids)==2) " vs " else " &middot; ")
    title_strip(title_str, size = 15) /
      patchwork::wrap_elements(full = square) +
      patchwork::plot_layout(heights = c(1, 9))
  }

  # ── Layout string ─────────────────────────────────────────
  make_layout <- function(k) {
    LETTERS_ext <- c(LETTERS, paste0("A", LETTERS))
    total <- k*(k-1)/2
    plot_letters <- LETTERS_ext[seq_len(total)]
    idx <- 1; rows <- character(k-1)
    for (i in seq_len(k-1)) {
      row_str <- paste(plot_letters[idx:(idx+i-1)], collapse="")
      pad     <- paste(rep("#", (k-1)-i), collapse="")
      rows[i] <- paste0(row_str, pad)
      idx     <- idx + i
    }
    paste(c("", rows, ""), collapse="\n")
  }
  
  make_layout_triple <- function(total) {
    LETTERS_ext <- c(LETTERS, paste0("A", LETTERS))
    cols <- ceiling(sqrt(total))
    rows_n <- ceiling(total / cols)
    letters_padded <- c(LETTERS_ext[seq_len(total)],
                        rep("#", rows_n * cols - total))
    rows <- sapply(seq_len(rows_n), function(i)
      paste(letters_padded[((i-1)*cols+1):(i*cols)], collapse=""))
    paste(c("", rows, ""), collapse="\n")
  }
  
  # ── Fit all comparisons before choosing the common scale ───
  fitted_models <- reactive({
    df <- raw_df(); labels <- group_labels(); k <- length(labels)
    m <- if (input$mode == "pair") 2L else 3L
    validate(need(k >= m, "Not enough groups for this comparison."),
             need(k <= 6, "Please upload at most six groups."),
             need(!anyDuplicated(labels), "Group names must be unique."))
    sets <- lapply(df, clean_vector)
    lapply(combn(k, m, simplify = FALSE), function(idx) {
      model <- fit_comparison(sets[idx], labels[idx])
      model$positions <- region_positions(model)
      model
    })
  })

  all_plots <- reactive({
    models <- fitted_models(); colors <- group_colors()
    common_half <- max(1e-8, vapply(models, function(x) x$half, numeric(1))) * 1.12
    if (common_half < 1e-7) common_half <- 1
    lapply(models, function(model) {
      half <- if (input$area_scale == "global" || model$half == 0) common_half else model$half * 1.12
      draw_comparison(model, half, colors, input$alpha, input$lbl_sz, input$show_n)
    })
  })

  output$fit_notice <- renderText({
    models <- fitted_models()
    err <- max(vapply(models, function(x) x$diag_error, numeric(1)), na.rm = TRUE)
    missing <- vapply(models, function(x) {
      if (!length(x$positions$missing)) return("")
      paste0(paste(x$labels, collapse = " / "), ": ", paste(x$positions$missing, collapse = ", "))
    }, character(1))
    paste0("Maximum eulerr region proportion error: ", sprintf("%.2f%%", 100*err),
           ". ", if (any(nzchar(missing))) paste0("Positive regions without a label position (A/B/C refer to panel order): ",
              paste(missing[nzchar(missing)], collapse = "; "), ". See Explore a Comparison for exact counts.") else "")
  })

  # ── Final plot ────────────────────────────────────────────
  final_plot <- reactive({
    plots <- all_plots(); labels <- group_labels(); k <- length(labels)
    req(length(plots) > 0)
    total <- length(plots)
    layout_str <- if (input$mode == "pair") make_layout(k)
    else make_layout_triple(total)
    patchwork::wrap_plots(plots, design=layout_str, widths = 1, heights = 1) +
      patchwork::plot_annotation(
        title = paste(if(input$mode=="pair") "Pairwise" else "Triple",
                      "Venn Diagrams:", paste(labels, collapse=" – ")),
        theme = theme(plot.title=element_text(hjust=0.5, face="bold",
                                              size=14, color="#2c3e50")))
  })
  
  output$venn_grid <- renderPlot({ final_plot() })
  
  # ── Group pickers ─────────────────────────────────────────
  output$pick_group1 <- renderUI({
    selectInput("grp1", "Group 1", choices=group_labels(), selected=group_labels()[1])
  })
  output$pick_group2 <- renderUI({
    selectInput("grp2", "Group 2", choices=group_labels(), selected=group_labels()[2])
  })
  output$pick_group3 <- renderUI({
    if (input$mode == "triple" && length(group_labels()) >= 3)
      selectInput("grp3", "Group 3", choices=group_labels(), selected=group_labels()[3])
  })
  
  # ── Drill-down data ───────────────────────────────────────
  drill <- eventReactive(input$show_items, {
    df <- raw_df(); labels <- group_labels()
    g1 <- input$grp1; g2 <- input$grp2
    idx1 <- which(labels == g1); idx2 <- which(labels == g2)
    req(length(idx1)>0, length(idx2)>0, g1!=g2)
    
    s1 <- sort(clean_vector(df[[idx1]]))
    s2 <- sort(clean_vector(df[[idx2]]))
    
    if (input$mode == "triple") {
      g3 <- input$grp3
      idx3 <- which(labels == g3)
      req(length(idx3)>0, g3!=g1, g3!=g2)
      s3 <- sort(clean_vector(df[[idx3]]))
      
      only1  <- sort(setdiff(s1, union(s2, s3)))
      only2  <- sort(setdiff(s2, union(s1, s3)))
      only3  <- sort(setdiff(s3, union(s1, s2)))
      ovl12  <- sort(setdiff(intersect(s1, s2), s3))
      ovl13  <- sort(setdiff(intersect(s1, s3), s2))
      ovl23  <- sort(setdiff(intersect(s2, s3), s1))
      ovl123 <- sort(Reduce(intersect, list(s1, s2, s3)))
      
      max_len <- max(length(only1), length(only2), length(only3),
                     length(ovl12), length(ovl13), length(ovl23),
                     length(ovl123), 1)
      pad <- function(x) c(x, rep("", max_len - length(x)))
      
      tbl <- setNames(data.frame(
        pad(only1), pad(only2), pad(only3),
        pad(ovl12), pad(ovl13), pad(ovl23),
        pad(ovl123),
        stringsAsFactors = FALSE
      ), c(
        paste0("Only ", g1), paste0("Only ", g2), paste0("Only ", g3),
        paste0(g1, " & ", g2), paste0(g1, " & ", g3), paste0(g2, " & ", g3),
        paste0(g1, " & ", g2, " & ", g3)
      ))
      list(mode="triple", g1=g1, g2=g2, g3=g3, tbl=tbl)
    } else {
      only1 <- sort(setdiff(s1, s2))
      both  <- sort(intersect(s1, s2))
      only2 <- sort(setdiff(s2, s1))
      max_len <- max(length(only1), length(both), length(only2), 1)
      col1 <- c(only1, rep("", max_len - length(only1)))
      col2 <- c(both,  rep("", max_len - length(both)))
      col3 <- c(only2, rep("", max_len - length(only2)))
      tbl <- setNames(data.frame(col1, col2, col3, stringsAsFactors=FALSE),
                      c(paste0("Only in ", g1), "In Both", paste0("Only in ", g2)))
      list(mode="pair", g1=g1, g2=g2, tbl=tbl)
    }
  })
  
  # ── Render drill table ────────────────────────────────────
  output$drill_results <- renderUI({
    d <- drill()
    div(class="drill-box",
        h4(style="color:#2c3e50; margin-top:0;",
           if(d$mode=="pair") paste0(d$g1, " vs ", d$g2)
           else paste0(d$g1, " vs ", d$g2, " vs ", d$g3)),
        renderTable(d$tbl, striped=TRUE, hover=TRUE, bordered=TRUE,
                    align="c", width="100%")
    )
  })
  
  # ── Summary overlap table ─────────────────────────────────
  overlap_data <- reactive({
    df <- raw_df(); labels <- group_labels(); k <- length(labels)
    if (input$mode == "pair") {
      pairs <- combn(k, 2, simplify=FALSE)
      rows <- lapply(pairs, function(p) {
        s1 <- clean_vector(df[[p[1]]])
        s2 <- clean_vector(df[[p[2]]])
        ovl <- intersect(s1, s2)
        data.frame(Group1=labels[p[1]], Group2=labels[p[2]],
                   N_Group1=length(s1), N_Group2=length(s2),
                   N_Overlap=length(ovl),
                   Pct_of_G1=round(100*length(ovl)/max(length(s1),1),1),
                   Pct_of_G2=round(100*length(ovl)/max(length(s2),1),1),
                   stringsAsFactors=FALSE)
      })
    } else {
      if (k < 3) return(data.frame())
      trips <- combn(k, 3, simplify=FALSE)
      rows <- lapply(trips, function(p) {
        s1 <- clean_vector(df[[p[1]]])
        s2 <- clean_vector(df[[p[2]]])
        s3 <- clean_vector(df[[p[3]]])
        n123 <- length(Reduce(intersect, list(s1,s2,s3)))
        data.frame(Group1=labels[p[1]], Group2=labels[p[2]], Group3=labels[p[3]],
                   N_G1=length(s1), N_G2=length(s2), N_G3=length(s3),
                   N_All_Three=n123,
                   N_G1_G2=length(intersect(s1,s2)),
                   N_G1_G3=length(intersect(s1,s3)),
                   N_G2_G3=length(intersect(s2,s3)),
                   stringsAsFactors=FALSE)
      })
    }
    do.call(rbind, rows)
  })
  
  output$overlap_table <- renderTable({
    overlap_data()
  }, striped=TRUE, hover=TRUE, bordered=TRUE)
  
  # ── Downloads ─────────────────────────────────────────────
  output$dl_plot <- downloadHandler(
    filename = function() paste0("Venn_", Sys.Date(), ".png"),
    content  = function(file) {
      k <- ncol(raw_df()); w <- min(max(k*2.5, 7), 20)
      ggsave(file, plot=final_plot(), width=w, height=w*0.85, dpi=150, bg="white")
    }
  )
  output$dl_table <- downloadHandler(
    filename = function() paste0("Venn_overlaps_", Sys.Date(), ".csv"),
    content  = function(file) write.csv(overlap_data(), file, row.names=FALSE)
  )
  output$dl_drill <- downloadHandler(
    filename = function() paste0("Venn_explore_", Sys.Date(), ".csv"),
    content  = function(file) {
      d <- drill()
      write.csv(d$tbl, file, row.names=FALSE)
    }
  )
  
  output$pick_individual <- renderUI({
    labels <- group_labels(); k <- length(labels)
    if (input$mode == "pair") {
      pairs <- combn(k, 2, simplify=FALSE)
      nms <- sapply(pairs, function(p) paste0(labels[p[1]], " vs ", labels[p[2]]))
    } else {
      pairs <- combn(k, 3, simplify=FALSE)
      nms <- sapply(pairs, function(p) paste0(labels[p[1]], " vs ", labels[p[2]], " vs ", labels[p[3]]))
    }
    selectInput("selected_plot", "Select Plot", choices = nms)
  })
  
  output$dl_individual <- downloadHandler(
    filename = function() {
      paste0("Venn_", gsub(" vs ", "_", input$selected_plot),
             "_", Sys.Date(), ".", input$dl_format)
    },
    content = function(file) {
      plots <- all_plots(); labels <- group_labels(); k <- length(labels)
      if (input$mode == "pair") {
        pairs <- combn(k, 2, simplify=FALSE)
        nms <- sapply(pairs, function(p) paste0(labels[p[1]], " vs ", labels[p[2]]))
      } else {
        pairs <- combn(k, 3, simplify=FALSE)
        nms <- sapply(pairs, function(p) paste0(labels[p[1]], " vs ", labels[p[2]], " vs ", labels[p[3]]))
      }
      idx <- which(nms == input$selected_plot)
      ggsave(file, plot=plots[[idx]], width=6, height=5,
             device=input$dl_format, bg="white")
    }
  )
}

shinyApp(ui, server)