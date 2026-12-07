library(openair)
library(latticeExtra)
library(gganimate)
library(magick)
library(transformr)
library(ggplot2)

# Límites normativos Res. 2254/2017 (µg/m³): solo anual y 24 h
limites_norma <- list(
  "pm10"  = c(anual = 50, diario = 75),
  "pm2.5" = c(anual = 25, diario = 37),
  "no2"   = c(anual = 60),
  "so2"   = c(diario = 50)
)

# Tipo de línea: anual = rayas (2), diario = puntos (3)
lty_norma <- c(anual = 2, diario = 3)

# Devuelve el formato exacto que espera ref.y en openair (o NULL si no aplica)
ref_norma <- function(pollutants, tipo) {
  cols_def <- c("#F8766D", "#00BFC4") # colores por defecto de openair
  h <- c(); col <- c()
  for (i in seq_along(pollutants)) {
    lim <- limites_norma[[tolower(pollutants[i])]]
    if (is.null(lim) || !(tipo %in% names(lim))) next
    h   <- c(h, unname(lim[tipo]))
    col <- c(col, cols_def[i])
  }
  if (length(h) == 0) return(NULL)
  list(h = h, col = col, lty = unname(lty_norma[tipo]), lwd = 2)
}

# Eje Y que incluye siempre el límite más alto
ylim_norma <- function(pollutants) {
  h <- unlist(limites_norma[tolower(pollutants)])
  if (length(h) == 0) return(NULL)
  c(0, max(h, na.rm = TRUE) * 1.15)
}

# Helper interno: dibuja los 4 paneles de timeVariation con líneas y etiquetas independientes
generar_tv_con_norma <- function(data, pollutants, titulo, ylab_txt = NULL) {
  r_dia  <- ref_norma(pollutants, "diario")
  r_anio <- ref_norma(pollutants, "anual")
  y_lim  <- ylim_norma(pollutants)
  xlab_v <- c("Dia y hora de la semana", "Hora", "Mes", "Semana")
  
  # 1. Gráfica base con límite diario (75 para PM10, 37 para PM2.5)
  res <- timeVariation(
    data,
    pollutant = pollutants,
    main      = titulo,
    ylab      = ylab_txt,
    xlab      = xlab_v,
    ylim      = y_lim,
    ref.y     = r_dia,
    plot      = FALSE
  )
  
  # 2. Si existe límite anual, generamos una versión con límite anual para extraer su panel de Mes
  p_month <- res$plot$month
  if (!is.null(r_anio)) {
    res_anio <- timeVariation(
      data,
      pollutant = pollutants,
      main      = titulo,
      ylab      = ylab_txt,
      xlab      = xlab_v,
      ylim      = y_lim,
      ref.y     = r_anio,
      plot      = FALSE
    )
    p_month <- res_anio$plot$month
  }
  
  # 3. Función para imprimir cada subgráfico con su etiqueta de texto encima de la línea
  imprimir_panel <- function(sub_plot, ref_obj, sufijo, pos_vec, mas_graficos = TRUE) {
    if (!is.null(ref_obj)) {
      panel_orig <- sub_plot$panel
      h_vals   <- ref_obj$h
      col_vals <- ref_obj$col
      
      sub_plot$panel <- function(...) {
        panel_orig(...)
        usr <- lattice::current.panel.limits()
        x_pos <- usr$xlim[1] + (usr$xlim[2] - usr$xlim[1]) * 0.98
        for (k in seq_along(h_vals)) {
          lattice::panel.text(
            x = x_pos, y = h_vals[k],
            labels = paste0(h_vals[k], " (", sufijo, ")"),
            pos = 3, offset = 0.25, cex = 0.72, font = 2,
            col = col_vals[k]
          )
        }
      }
    }
    print(sub_plot, position = pos_vec, more = mas_graficos)
  }
  # 4. Dibujamos los 4 paneles primero y al final la leyenda encima (para que lattice no la borre)
  grid::grid.newpage()
  
  tiene_leyenda <- length(pollutants) > 1
  y_top <- if (tiene_leyenda) 0.93 else 1.0
  
  imprimir_panel(res$plot$day.hour, r_dia,  "24h",   c(0, y_top * 0.5, 1, y_top),    TRUE)
  imprimir_panel(res$plot$hour,     r_dia,  "24h",   c(0, 0, 0.33, y_top * 0.5),    TRUE)
  imprimir_panel(p_month,           r_anio, "Anual", c(0.33, 0, 0.67, y_top * 0.5), TRUE)
  imprimir_panel(res$plot$day,      r_dia,  "24h",   c(0.67, 0, 1, y_top * 0.5),    FALSE)
  
  if (tiene_leyenda) {
    cols_def  <- c("#F8766D", "#00BFC4")
    etiquetas <- toupper(pollutants)
    etiquetas <- gsub("OZONO", "O3", etiquetas)
    pos_x     <- seq(0.40, 0.58, length.out = length(etiquetas))
    
    for (i in seq_along(etiquetas)) {
      grid::grid.lines(
        x = grid::unit(c(pos_x[i] - 0.04, pos_x[i] - 0.01), "npc"),
        y = grid::unit(c(0.965, 0.965), "npc"),
        gp = grid::gpar(col = cols_def[i], lwd = 3.5)
      )
      grid::grid.text(
        label = etiquetas[i],
        x = grid::unit(pos_x[i], "npc"),
        y = grid::unit(0.965, "npc"),
        just = "left",
        gp = grid::gpar(col = "#222222", fontsize = 11, fontface = "bold")
      )
    }
  }
  
  invisible(res)
}
plot_time_variation <- function(data, pollutant) {
  fecha_ini <- format(min(as.Date(data$date), na.rm = TRUE), "%d/%m/%Y")
  fecha_fin <- format(max(as.Date(data$date), na.rm = TRUE), "%d/%m/%Y")
  periodo   <- paste0("Período: ", fecha_ini, " - ", fecha_fin)
  
  generar_tv_con_norma(data, pollutant, titulo = periodo, ylab_txt = pollutant)
}

plot_time_variation_pm <- function(data) {
  fecha_ini <- format(min(as.Date(data$date), na.rm = TRUE), "%d/%m/%Y")
  fecha_fin <- format(max(as.Date(data$date), na.rm = TRUE), "%d/%m/%Y")
  periodo   <- paste0("PM10 y PM2.5 | Período: ", fecha_ini, " - ", fecha_fin)
  contaminantes <- intersect(c("pm10", "pm2.5"), names(data))
  
  generar_tv_con_norma(data, contaminantes, titulo = periodo)
}

plot_time_variation_o3no2 <- function(data) {
  fecha_ini <- format(min(as.Date(data$date), na.rm = TRUE), "%d/%m/%Y")
  fecha_fin <- format(max(as.Date(data$date), na.rm = TRUE), "%d/%m/%Y")
  periodo   <- paste0("O3 y NO2   |   Período: ", fecha_ini, " - ", fecha_fin)
  
  # 1. Buscar columnas respetando el orden: primero Ozono, segundo NO2
  nombres_low <- tolower(names(data))
  idx_o3  <- which(nombres_low %in% c("ozono", "o3"))[1]
  idx_no2 <- which(nombres_low == "no2")[1]
  
  contaminantes <- character(0)
  if (!is.na(idx_o3)  && sum(!is.na(data[[idx_o3]]))  > 0) contaminantes <- c(contaminantes, names(data)[idx_o3])
  if (!is.na(idx_no2) && sum(!is.na(data[[idx_no2]])) > 0) contaminantes <- c(contaminantes, names(data)[idx_no2])
  
  # Diagnóstico en consola de RStudio
  message("O3/NO2 columnas detectadas: ", paste(contaminantes, collapse = ", "))
  
  if (length(contaminantes) == 0) {
    grid::grid.newpage()
    grid::grid.text("Esta estación no cuenta con registros válidos de O3 ni NO2 en el período.",
                    gp = grid::gpar(cex = 1.1, col = "#555555"))
    return(invisible(NULL))
  }
  
  generar_tv_con_norma(data, contaminantes, titulo = periodo)
}

plot_pollution_rose <- function(data, pollutant){
  res<-pollutionRose(
    data, 
    pollutant = pollutant,
    sub="Frecuencia de registros por dirección del viento (%)",
    labels=c("Norte", "NE", "Oriente", "SE", "Sur", "SO", "Occidente", "NO"),
    key=list(
      header= "Niveles de \nconcentración",
      footer= paste("Unidades", toupper(pollutant))
    ),
    annotate=FALSE
    )
  return(res)
}

plot_correlation <- function (data){
  res<-corPlot(data)
  return(res)
}

plot_scatter <- function (data, x,y){
  res <- scatterPlot(data,x,y,method = "scatter" , linear=TRUE)
  
}

plot_calendar <- function(data, pollutant, anio, mes){
  calendarPlot(
    data,
    pollutant = pollutant,
    year = as.integer(anio),
    par.settings = list( fontsize = list(text = 10, points = 10),par.main.text = list(cex = 1.2) )
  )
  title(nombre_mes, cex.main=10)
  invisible(res)
}

