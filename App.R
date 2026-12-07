library(shiny)
library(bslib)
library(bsicons)
library(leaflet)
library(ggplot2)
library(shinycssloaders)
library(bogotAIR)
library(gganimate)
library(magick)
library(httr2)
library(jsonlite)
library(tidyterra)
library(dplyr)
library(lubridate)
library(sf)
library(png)
library(maptiles)
library(gstat) 
library(terra) 
library(scales)
library(geodata)

if(file.exists("clave_gemini.R")) source("clave_gemini.R")
GEMINI_MODELO <- "gemini-3.5-flash-lite"
GEMINI_URL <- paste0("https://generativelanguage.googleapis.com/v1beta/models/",
                     GEMINI_MODELO, ":generateContent")

source("Scripts/data_download_processing.R")
source("Scripts/plots.R")
source("Scripts/analisis_ia.R")
source("Paginas/time_variation.R")
source("Paginas/rose_pollution.R")
source("Paginas/cor_plot.R")
source("Paginas/gif_maker.R")
source("Paginas/scatter_plot.R")
source("Paginas/teoria.R")
source("Paginas/modulos_analisis.R")
source("Paginas/estado_actual.R")
source("Paginas/inicio.R")
source("Paginas/Calendar_plot.R")
source("Paginas/theil_sen.R")


# Dataset de Estaciones (Coordenadas aproximadas RMCAB)
# --- Dataset de Estaciones Completo (RMCAB) ---
estaciones_bog <- rmcab_aqs[,c("aqs","lat","lon")]
names(estaciones_bog)<-c("nombre","lat","lng")

# Tema profesional con tonos pasteles
my_theme <- bs_theme(
  version = 5,
  bootswatch = "minty",
  primary = "#2E8B57",  
  secondary = "#4682B4", 
  base_font = font_google("Manrope"),
  heading_font = font_google("Montserrat")
)


#--- UI ---
docs_gemini <- tryCatch(preparar_fragmentos_docs("docs_aprende"), error = function(e) list())

ui <- page_fillable(
  
  #Para que al darle click a los botones salga arriba de la pagina, actualiza el scroll
  tags$script("
  Shiny.addCustomMessageHandler('scroll-top', function(message) {
    window.scrollTo({top: 0, behavior: 'smooth'});
  });
"),
  theme = my_theme,
  
  # BARRA SUPERIOR
  div(class = "d-flex justify-content-between align-items-center p-3", 
      style = "background-color: #ffffff; border-bottom: 2px solid #f0f0f0; box-shadow: 0 2px 10px rgba(0,0,0,0.05);
      position:fixed;top:0;left:0;rigth:0;z-index:2000;height:70px; width:100%",
      
      div(
        style = "
        display:flex;
        align-items:center;
        justify-content:center;
        margin-right: 10px;
      ",
        
        tags$img(
          src = "LogoAura.png",
          height = "60px",
          style = "
          object-fit: contain;
          filter: drop-shadow(0 2px 4px rgba(0,0,0,0.12));
        "
        )
      ),
      div(class="d-flex align-items-center gap-3",
          # Botón Inicio
          actionButton("inicio", "Inicio",
                       icon = icon("home"),
                       style = "background: none; border: none; color: #555; font-weight: 600; padding: 8px 15px; transition: 0.3s;"),
          
          # Botón Ver Teoría
          actionButton("volver_teoria", "Aprende",
                       icon = icon("book-open"),
                       style = "background: #f0fdf4; border: 1px solid #dcfce7; color: #166534; font-weight: 600; border-radius: 10px; padding: 8px 20px; transition: 0.3s;"),
          
          # Botón Ver Análisis
          actionButton("empezar_app2", "Analiza Datos",
                       icon = icon("chart-simple"),
                       style = "background: #28a745; border: none; color: white; font-weight: 600; border-radius: 10px; padding: 8px 20px; box-shadow: 0 4px 6px rgba(40, 167, 69, 0.2); transition: 0.3s;")
      ),
      
      tags$img(src = "Logo Unal Sin Fondo.png", height = "45px")
  ),
  # CSS para los efectos hover de la barra (añádelo a tu bloque de tags$style)
  tags$style(HTML("
  #inicio:hover { color: #28a745 !important; background: #f8f9fa !important; }
  #volver_teoria:hover { background: #dcfce7 !important; transform: translateY(-2px); }
  #empezar_app2:hover { background: #218838 !important; transform: translateY(-2px); box-shadow: 0 6px 12px rgba(40, 167, 69, 0.3) !important; }
")),
  
  navset_hidden(
    id = "paginas_app",
    
    # --- PÁGINA 1: INICIO ---
    nav_panel_hidden("inicio",ui_inicio),
    
    # --- PÁGINA 2: TEORIA ---
    nav_panel_hidden("teoria", ui_teoria),
    
    # --- PÁGINA 3: MODULOS ANALISIS ---
    nav_panel_hidden("analisis",ui_modulos_analisis),
    
    # 1. REFERENCIA A TUS UI EXTERNAS
    # Estos IDs deben coincidir con los que usas en nav_select en el server
    nav_panel_hidden("pagina_time_variation", ui_time_variation),
    nav_panel_hidden("pagina_rosa", ui_rose_pollution),
    nav_panel_hidden("pagina_cor", ui_corplot),
    nav_panel_hidden("pagina_gif", ui_gif_maker),
    nav_panel_hidden("pagina_scatter", ui_scatter),
    nav_panel_hidden("pagina_estado_actual", ui_estado_actual),
    nav_panel_hidden("pagina_calendar_plot", ui_calendar_plot),
    nav_panel_hidden("pagina_theilsen", ui_theilsen)
  ),
  
  
# --- FOOTER ---
  tags$footer(
    style = "background-color: #ffffff; padding: 25px 0; border-top: 1px solid #eaeaea; margin-top: 30px; font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;",
    div(class = "container",
        div(class = "row align-items-center g-3", # g-3 añade espaciado responsive entre columnas
            
            # Columna Izquierda: Identidad de la App
            div(class = "col-md-4 text-center text-md-start",
                p(strong("Datos RMCAB"), style = "margin-bottom: 2px; color: #2d3748; font-size: 0.95rem; letter-spacing: -0.3px;"),
                p("Red de Monitoreo de Calidad del Aire de Bogotá", 
                  style = "font-size: 0.8rem; color: #718096; margin-bottom: 0;")
            ),
            
            # Columna Central: Créditos y Stack Tecnológico
            div(class = "col-md-4 text-center",
                p(style = "margin-bottom: 4px; font-size: 0.85rem; color: #4a5568;",
                  strong("Desarrollado por:"), " Mateo Franco - Natalia Lopez - Diana Vega"
                ),
                # Stack tecnológico con diseño limpio
                p(style = "font-size: 0.78rem; color: #718096; margin-bottom: 6px; display: flex; align-items: center; justify-content: center; gap: 6px;",
                  span("Potenciado con"),
                  span("openair", style = "background-color: #edf2f7; color: #2b5c8f; padding: 2px 6px; border-radius: 4px; font-weight: 500; font-size: 0.73rem;"),
                  span("•"),
                  span("Gemini IA", style = "background-color: #e8f0fe; color: #1a73e8; padding: 2px 6px; border-radius: 4px; font-weight: 500; font-size: 0.73rem;")
                ),
                p("© 2026 — Universidad Nacional de Colombia", 
                  style = "font-size: 0.75rem; color: #a0aec0; font-weight: 300; margin-bottom: 0;")
            ),
            
            # Columna Derecha: Enlaces de navegación limpios
            div(class = "col-md-4 text-center text-md-end",
                div(style = "display: inline-flex; gap: 15px; justify-content: center;",
                    tags$a("Manual de Usuario", href = "#", 
                           style = "color: #4a5568; text-decoration: none; font-size: 0.85rem; font-weight: 500; transition: color 0.2s;",
                           onmouseover = "this.style.color='#2E8B57'", onmouseout = "this.style.color='#4a5568'"),
                    span("|", style = "color: #e2e8f0;"),
                    tags$a("Soporte", href = "mailto:anfrancor@unal.edu.co", 
                           style = "color: #4a5568; text-decoration: none; font-size: 0.85rem; font-weight: 500; transition: color 0.2s;",
                           onmouseover = "this.style.color='#2E8B57'", onmouseout = "this.style.color='#4a5568'")
                )
            )
        )
    )
  )
)
# ---- SERVIDOR  ----

server <- function (input, output, session){

  # --- NAVEGACIÓN ---
  
  observeEvent(input$ir_modulo_analisis,{nav_select("paginas_app","analisis")})
  observeEvent(input$ir_teoria,{nav_select("paginas_app","teoria")})
  
  observeEvent(input$empezar_app,{nav_select("paginas_app","analisis")
    session$sendCustomMessage("scroll-top", list())})
  observeEvent(input$empezar_app2,{nav_select("paginas_app","analisis")
    session$sendCustomMessage("scroll-top", list())})
  
  
  
  # El ID "paginas_app" es el del navset_hidden. 
  # El segundo argumento es el valor del nav_panel_hidden definido arriba.
  
  
  observeEvent(input$ir_time_variation, { nav_select("paginas_app", "pagina_time_variation") })
  observeEvent(input$ir_rosa, { nav_select("paginas_app", "pagina_rosa") })
  observeEvent(input$ir_cor, { nav_select("paginas_app", "pagina_cor") })
  observeEvent(input$ir_gif, { nav_select("paginas_app", "pagina_gif") })
  observeEvent(input$ir_scatter,{nav_select("paginas_app", "pagina_scatter")})
  observeEvent(input$ir_estado_actual,{nav_select("paginas_app", "pagina_estado_actual")})
  observeEvent(input$ir_calendar,{nav_select("paginas_app", "pagina_calendar_plot")})
  observeEvent(input$ir_theilsen, { nav_select("paginas_app", "pagina_theilsen") })
  
  # Lógica para botones de "Volver" 
  observeEvent(input$inicio,{nav_select("paginas_app","inicio")})
  
  
  observeEvent(input$volver_teoria,{nav_select("paginas_app","teoria")})
  observeEvent(input$volver_teoria2,{nav_select("paginas_app","teoria")})
  observeEvent(input$volver_inicio, { nav_select("paginas_app", "analisis") })
  observeEvent(input$volver_inicio2, { nav_select("paginas_app", "analisis") })
  observeEvent(input$volver_inicio3, { nav_select("paginas_app", "analisis") })
  observeEvent(input$volver_inicio4, { nav_select("paginas_app", "analisis") })
  observeEvent(input$volver_inicio5, { nav_select("paginas_app", "analisis") })
  observeEvent(input$volver_inicio6, { nav_select("paginas_app", "analisis") })
  observeEvent(input$volver_inicio7, { nav_select("paginas_app", "analisis") })
  observeEvent(input$volver_inicio8, { nav_select("paginas_app", "analisis") })
  #INICIADORES
  observe({
    req(rmcab_aqs)
    #ESTACIONES
    updateSelectInput(session, "station", choices = rmcab_aqs$aqs)
    updateSelectInput(session, "station_rose", choices = rmcab_aqs$aqs)
    updateSelectInput(session, "station_corplot", choices = rmcab_aqs$aqs)
    updateSelectInput(session, "station_scatter", choices = rmcab_aqs$aqs)
    updateSelectInput(session, "station_cal", choices = rmcab_aqs$aqs)
    
    #CONTAMINANTES
    lista_contaminantes <- c("pm10", "pm2.5", "co", "no", "no2", "nox", "so2", "ozono")
    updateSelectInput(session, "pollutant", choices = lista_contaminantes)
    updateSelectInput(session, "pollutant_rose", choices = lista_contaminantes)
    updateSelectInput(session, "pollutant_gif",
                      choices = c("pm2.5", "pm10", "ozono", "no2", "so2", "co"))
    updateSelectInput(session, "Pollutant_x", choices = lista_contaminantes)
    updateSelectInput(session, "Pollutant_y", choices = lista_contaminantes)
    updateSelectInput(session, "pollutant_cal", choices = lista_contaminantes)
    updateSelectInput(session, "station_ts", choices = rmcab_aqs$aqs)
    updateSelectInput(session, "pollutant_ts", choices = c("pm10", "pm2.5", "co", "no", "no2", "nox", "so2", "ozono"))
  })
  
  
  
  #--- MAPA BOGOTÁ CON LAS 10 ESTACIONES -----
  
  output$mapa_bogota <- renderLeaflet({
    #Icono estacion
    icono_estacion <- makeIcon(
      iconUrl = "broadcasting.png",
      iconWidth = 20, iconHeight = 20,
      iconAnchorX = 17, iconAnchorY = 35
    )
    
    leaflet(estaciones_bog) %>%
      addProviderTiles(providers$CartoDB.Positron) %>%
      setView(lng = -74.10, lat = 4.65, zoom =10.5) %>%
      addMarkers(
        lng = ~lng, lat = ~lat,
        icon = icono_estacion,
        popup = ~nombre,
        label = ~nombre
      )
  })

  
#---- Contaminante Dominante con Botón y Progreso -----
  # ---- Servidor: Lógica Multicontaminante -----
  
  # 1. Variable reactiva para almacenar los datos descargados
  resumen_data <- reactiveVal(NULL)
  
  # 2. Evento del botón para disparar la descarga de datos de la RMCAB
  observeEvent(input$generar_estado, {
    withProgress(message = 'Iniciando conexión con RMCAB...', value = 0.1, {
      res <- get_rmcab_summary(update = setProgress) 
      resumen_data(res)
    })
  })
  
  # 3. Renderizado del contenedor dinámico de tarjetas
  output$contenedor_contaminantes_ui <- renderUI({
    res <- req(resumen_data())
    contaminantes <- res$items
    
    lista_tarjetas <- lapply(names(contaminantes), function(nom) {
      info <- contaminantes[[nom]]
      
      # Formateo visual de las etiquetas de los contaminantes
      nom_display <- toupper(nom)
      if(nom_display == "PM25")  nom_display <- "PM₂.₅"
      if(nom_display == "PM10")  nom_display <- "PM₁₀"
      if(nom_display == "OZONO") nom_display <- "O₃"
      if(nom_display == "NO2")   nom_display <- "NO₂"
      if(nom_display == "SO2")   nom_display <- "SO₂"
      
      # Unidades de concentración física
      unidades <- ifelse(nom == "co", "mg/m³", "µg/m³")
      
      # Construcción de la tarjeta con el color basado ESTRICTAMENTE en el valor adimensional
      div(
        style = paste0(
          "background-color: ", info$color, "; ",
          "padding: 15px; ",
          "border-radius: 12px; ",
          "text-align: center; ",
          "box-shadow: 0 4px 10px rgba(0,0,0,0.05); ",
          "border: 1px solid rgba(0,0,0,0.05); ",
          "display: flex; flex-direction: column; justify-content: space-between; height: 100%;"
        ),
        h5(nom_display, style = "margin-top: 0; font-weight: 800; color: #222;"),
        
        # Mostramos la concentración real
        h3(info$val_concentracion, style = "font-size: 2.2rem; font-weight: 800; margin: 5px 0; color: #111;"),
        p(unidades, style = "margin-bottom: 8px; font-weight: 500; font-size: 0.8rem; color: #444;"),
        
        # Badge inferior que muestra el valor adimensional real calculado
        div(style = "background: rgba(255,255,255,0.6); padding: 5px 8px; border-radius: 15px; font-weight: 700; font-size: 0.75rem; color: #111;",
            paste0(info$emoji, " IBOCA: ", info$iboca_adimensional, " (", info$nivel, ")")
        )
      )
    })
    
    # Distribución automática en la cuadrícula de bslib
    layout_column_wrap(
      width = "140px", 
      gap = "15px",
      fixed_width = TRUE,
      !!!lista_tarjetas
    )
  })
  
  
  #----LÓGICA: Asistente de documentos (Aprende)----
  texto_respuesta_docs <- reactiveVal("")
  historial_chat_docs  <- reactiveVal(list())
  
  observeEvent(input$btn_preguntar_docs, {
    req(nzchar(trimws(input$pregunta_docs)))
    
    if (length(docs_gemini) == 0) {
      texto_respuesta_docs("No hay documentos cargados en la carpeta docs_aprende.")
      return()
    }
    texto_respuesta_docs("Buscando en los documentos...")
    
    # Agregamos la nueva pregunta al historial acumulado
    nuevo_historial <- append(historial_chat_docs(), list(
      list(role = "user", text = input$pregunta_docs)
    ))
    
    tryCatch({
      r <- consultar_docs_gemini(nuevo_historial, docs_gemini, GEMINI_URL)
      
      if (!is.null(r$candidates)) {
        respuesta <- r$candidates[[1]]$content$parts[[1]]$text
        texto_respuesta_docs(respuesta)
        
        # Guardamos la respuesta en el historial para futuras preguntas
        historial_chat_docs(append(nuevo_historial, list(
          list(role = "model", text = respuesta)
        )))
      } else {
        texto_respuesta_docs("No se obtuvo respuesta. Intenta de nuevo.")
      }
    }, error = function(e) {
      detalle <- tryCatch(httr2::resp_body_string(e$resp),
                          error = function(x) "sin detalle")
      message("Gemini respondió: ", detalle)
      texto_respuesta_docs(paste("Error al consultar:", e$message))
    })
  })
  
  output$respuesta_docs <- renderUI({
    if (texto_respuesta_docs() == "") {
      p("Escribe una pregunta y presiona 'Preguntar'.",
        style = "color: #888; font-style: italic;")
    } else if (texto_respuesta_docs() == "Buscando en los documentos...") {
      div(style = "color: #2E8B57; font-weight: 600; padding: 10px;",
          icon("circle-notch", class = "fa-spin"), " Buscando en los documentos...")
    } else {
      div(style = "background-color:#f8f9fa; border-left:4px solid #2E8B57; padding:15px; border-radius:4px;",
          markdown(texto_respuesta_docs()))
    }
  })
#----LOGICA PAGINA: Variacion Temporal----

datos_time_historicos <- reactiveVal(NULL)
esta_cargando_time <- reactiveVal(FALSE)

#Variables IA
v_res_tv_objeto <- reactiveVal(NULL) #Guarda el objeto de openar
texto_analisis_ia <- reactiveVal("") #Guarda la respuesta
esta_analizando_ia <- reactiveVal(FALSE) #Estado de carga de la ia


output$control_time_ui <- renderUI({
  if(esta_cargando_time()){
    div(
      style= "padding:15px; background: #f0fdf4; border-radius: 12px; border: 1px solid #dcfce7; text-align: center;",
      # Un spinner pequeño o icono de carga
      icon("circle-notch", class = "fa-spin", style = "color: #28a745; font-size: 1.5rem; margin-bottom: 10px;"),
      p("Descargando datos de la RMCAB...", style="font-weight:bold; color: #166534; margin-bottom: 5px"),
      textOutput("mensaje_carga_time")
    )
  } else {
    actionButton(
      "generar_time", 
      "Generar Gráfica",
      icon = icon("chart-line"),
      # Quitamos "btn-primary" para usar nuestro propio estilo
      style = "
        width: 100%;
        font-weight: 700;
        padding: 15px;
        border-radius: 12px;
        border: none;
        background: #1A73E8;
        color: white;
        box-shadow: 0 4px 15px rgba(40, 167, 69, 0.2);
        transition: all 0.3s ease; /* CLAVE para el hover */
        cursor: pointer;
      "
    )
  }
})




#Logica descarga al presionar boton
observeEvent(input$generar_time, {
  req(input$anio, input$station)
  
  
  texto_analisis_ia("")
  v_res_tv_objeto(NULL)
  esta_cargando_time(TRUE)
  
  #Limpiar analisis previo al generar nueva grafica
  texto_analisis_ia("")
  
  withProgress(message = "Conectando con servidor RMCAB...", value=0,{
    #Ejecutamos descarga
    resultado <- try({
      get_data_clean(
        aqs=input$station,
        start_date = format(as.Date(paste0(input$anio, "-01-01")), "%d-%m-%Y"),
        end_date   = format(as.Date(paste0(input$anio, "-12-31")), "%d-%m-%Y")
      )
    },silent = TRUE)
    
    #Detectar error
    if(inherits(resultado, "try-error") || is.null(resultado) || nrow(resultado)==0){
      message("Error o datos vacíos en:", input$station)
      
      # Notificación visual para el usuario 
      showNotification(
        "La estación seleccionada no reporta datos en este periodo. Por favor, intenta con otra estación o rango de fechas.",
        type = "warning",
        duration = 10
      )
      datos_time_historicos(NULL) 
    }else{
      datos_time_historicos(resultado)
    }
  })
  esta_cargando_time(FALSE)
})
#Renderizar la grafica
# 1. Gráfica del contaminante elegido en el selector
output$time_variation_plot <- renderPlot({
  input$generar_time
  df <- datos_time_historicos()
  if (is.null(df)) return(NULL)
  
  p_sel <- input$pollutant
  s_sel <- input$station
  
  shiny::validate(
    shiny::need(!is.null(df), "Por favor, selecciona una estación y haz clic en 'Generar Gráfica'"),
    shiny::need(is.data.frame(df), "Hubo un problema técnico al procesar los datos"),
    shiny::need(nrow(df) > 0, "La RMCAB no devolvió datos para esta estación en estas fechas."),
    shiny::need(p_sel %in% names(df), paste("La estación", s_sel, "no mide", p_sel))
  )
  
  tryCatch({
    res <- plot_time_variation(data = df, pollutant = p_sel)
    v_res_tv_objeto(res)
  }, error = function(e) {
    v_res_tv_objeto(NULL)
    validate("Error de graficación: No hay suficientes datos válidos para este contaminante")
  })
})

# 2. Gráfica aparte: PM10 y PM2.5
output$time_variation_pm <- renderPlot({
  input$generar_time
  df <- datos_time_historicos()
  if (is.null(df)) return(NULL)
  if (!any(c("pm10", "pm2.5") %in% names(df))) return(NULL)
  
  plot_time_variation_pm(data = df)
})

# 3. Gráfica aparte: O3 y NO2
output$time_variation_o3no2 <- renderPlot({
  input$generar_time
  df <- datos_time_historicos()
  if (is.null(df)) return(NULL)
  if (!any(c("ozono", "o3", "no2") %in% tolower(names(df)))) return(NULL)
  
  plot_time_variation_o3no2(data = df)
})

observeEvent(input$btn_analizar_tv, {
  req(v_res_tv_objeto()) 
  texto_analisis_ia(NULL)
  
  # Aislamos para evitar reactividad no deseada
  p_ia <- isolate(input$pollutant)
  s_ia <- isolate(input$station)
  
  texto_analisis_ia("Estableciendo conexión segura con Google...")
  
  # Preparar datos
  res_obj <- v_res_tv_objeto()
  datos_df <- as.data.frame(res_obj$data$day.hour[, c("hour", "Mean")])
  datos_json <- jsonlite::toJSON(datos_df)
  
  tryCatch({
    api_key <- Sys.getenv("GEMINI_API_KEY")    
    # URL MODIFICADA (Usando gemini-pro que es la ruta más compatible)
    url_ia <- GEMINI_URL

    
    # Construcción manual del cuerpo para asegurar compatibilidad total
    cuerpo <- list(
      contents = list(
        list(parts = list(list(text = paste(
          "Analiza como experto en aire de Bogotá el contaminante", p_ia, 
          "en la estación", s_ia, "con estos datos:", datos_json
        ))))
      )
    )
    
    # Petición usando el método de tubería (pipeline) de httr2
    resp <- httr2::request(url_ia) %>%
      httr2::req_url_query(key = api_key) %>%
      httr2::req_body_json(cuerpo) %>%
      httr2::req_method("POST") %>%
      httr2::req_perform()
    
    # Procesar respuesta
    resultado <- httr2::resp_body_json(resp)
    
    # Extraer texto (con validación de existencia)
    if (!is.null(resultado$candidates)) {
      texto_final <- resultado$candidates[[1]]$content$parts[[1]]$text
      texto_analisis_ia(texto_final)
    } else {
      texto_analisis_ia("El servidor respondió pero no generó texto. Intenta de nuevo.")
    }
    
  }, error = function(e) {
    # Si sigue saliendo 404, el mensaje nos dirá exactamente qué URL falló
    texto_analisis_ia(paste("Error en la ruta del modelo:", e$message))
    message("Error 404 detectado. URL intentada: ", url_ia)
  })
})

output$analisis_ia_out<- renderUI({
  if(texto_analisis_ia()==""){
    p("Haz clic en 'Analizar Gráfica' para generar una interpretacion automática.",
      style = "color: #888; font-style:italic; padding:10px")
  }else{
    div(
      class="analisis-container",
      style="background-color:#f8f9fa; border-left:4px solid #0d6efd; padding:15px; border-radius:px",
      markdown(texto_analisis_ia())
    )
  }
})




#----LOGICA PAGINA: Rosa de Contaminantes----

datos_rose <- reactiveVal(NULL)
esta_cargando_rose <- reactiveVal(FALSE)

#Variables IA
v_res_rp_objeto <- reactiveVal(NULL) #Guarda el objeto de openar
texto_analisis_ia_rp <- reactiveVal("") #Guarda la respuesta
esta_analizando_ia_rp <- reactiveVal(FALSE) #Estado de carga de la ia

# Badge con el año seleccionado
output$badge_year_rose <- renderText({ input$year_rose })

# Helper: rangos de cada trimestre dado un año
trimestres_del_anio <- function(yr) {
  yr <- as.integer(yr)
  list(
    Q1 = as.Date(c(paste0(yr, "-01-01"), paste0(yr, "-03-31"))),
    Q2 = as.Date(c(paste0(yr, "-04-01"), paste0(yr, "-06-30"))),
    Q3 = as.Date(c(paste0(yr, "-07-01"), paste0(yr, "-09-30"))),
    Q4 = as.Date(c(paste0(yr, "-10-01"), paste0(yr, "-12-31")))
  )
}

#Control Dinamico Boton
output$control_rose_ui <- renderUI({
  if(esta_cargando_rose()){
    div(
      style= "padding:15px; background: #f0fdf4; border-radius: 12px; border: 1px solid #dcfce7; text-align: center;",
      # Un spinner pequeño o icono de carga
      icon("circle-notch", class = "fa-spin", style = "color: #28a745; font-size: 1.5rem; margin-bottom: 10px;"),
      p("Descargando datos de la RMCAB...", style="font-weight:bold; color: #166534; margin-bottom: 5px"),
      textOutput("mensaje_carga_rose")
    )
  } else {
    actionButton(
      "generar_rose", 
      "Generar Rosa de Contaminantes",
      icon = icon("wind"),
      # Quitamos "btn-primary" para usar nuestro propio estilo
      style = "
        width: 100%;
        font-weight: 700;
        padding: 15px;
        border-radius: 12px;
        border: none;
        background: #0369A1;
        color: white;
        box-shadow: 0 4px 15px rgba(40, 167, 69, 0.2);
        transition: all 0.3s ease; /* CLAVE para el hover */
        cursor: pointer;
      "
    )
  }
})

#Logica descarga al presionar boton
observeEvent(input$generar_rose,{
  req(input$year_rose, input$station_rose)
  
  datos_rose(NULL)
  texto_analisis_ia_rp("")
  esta_cargando_rose(TRUE)
  
  yr <- as.integer(input$year_rose)
  tms <- trimestres_del_anio(yr)
  
  
  withProgress(message = "Descargando año completo...", value=0.3,{
    output$mensaje_carga_rose <- renderText({ 
      paste("Estación:", input$station_rose, "| Año:", yr) 
    })
    #Ejecutamos descarga
    df <- try({
      get_data_clean(
        aqs=input$station_rose,
        start_date = format(tms$Q1[1],"%d-%m-%Y"),
        end_date = format(tms$Q4[2], "%d-%m-%Y")
      )
    },silent = TRUE)
    
    #Detectar error
    if(inherits(df, "try-error") || is.null(df) || (is.data.frame(df) && nrow(df)==0)){
      showNotification(
        "No hay datos para esta estación en el año seleccionado.",
        type = "warning",
        duration = 10
      )
      datos_rose(NULL)
    }else{
      df$date<- as.Date(df$date)
      datos_rose(df)
    }
  })
  esta_cargando_rose(FALSE)
})
render_rosa_trimestre<-function(df_full, p_sel, q_rango, q_label){
  # 1. Validación inicial
  shiny::validate(
    shiny::need(is.data.frame(df_full), "Primero descargue los datos."),
    shiny::need(!is.null(p_sel), "Seleccione un contaminante")
  )
  
  # 2. Convertir la columna date a clase Date (por si acaso viene como texto)
  df_full$date <- as.Date(df_full$date)
  
  # 3. Asegurar que los límites del rango sean clase Date
  inicio_q <- as.Date(q_rango[1])
  fin_q    <- as.Date(q_rango[2])
  
  # 4. Filtrar usando objetos Date puros
  df_q <- df_full[df_full$date >= inicio_q & df_full$date <= fin_q, ]
  
  
  shiny::validate(
    shiny::need(nrow(df_q)>0,
    paste("Sin datos para", q_label)),
    shiny::need(p_sel %in% names(df_q) && sum(!is.na(df_q[[p_sel]]))>0,
                paste(q_label, "- Sin registros de", toupper(p_sel))),
    shiny::need(sum(!is.na(df_q$ws))>0 && sum(!is.na(df_q$wd))>0,
                paste(q_label, "- Sin datos de viento validos"))
  )
  tryCatch({
    # openair necesita que la columna se llame exactamente 'date'
    plot_pollution_rose(data = df_q, pollutant = p_sel)
  }, error = function(e) {
    NULL
  })
}

#Renderizar la grafica

output$plot_rose_q1<-renderPlot({
  req(datos_rose())
  tms<-trimestres_del_anio(input$year_rose)
  render_rosa_trimestre(datos_rose(), input$pollutant_rose, tms$Q1, "Q1 (Ene-Mar")})
  
output$plot_rose_q2<-renderPlot({
  req(datos_rose())
  tms<-trimestres_del_anio(input$year_rose)
  render_rosa_trimestre(datos_rose(), input$pollutant_rose, tms$Q2, "Q2 (Abri-Jun")})

output$plot_rose_q3<-renderPlot({
  req(datos_rose())
  tms<-trimestres_del_anio(input$year_rose)
  render_rosa_trimestre(datos_rose(), input$pollutant_rose, tms$Q3, "Q3 (Julio-Sep")})

output$plot_rose_q4<-renderPlot({
  req(datos_rose())
  tms<-trimestres_del_anio(input$year_rose)
  render_rosa_trimestre(datos_rose(), input$pollutant_rose, tms$Q4, "Q4 (Oct-Dic")})



observeEvent(input$btn_analizar_rp, {
  req(datos_rose())
  texto_analisis_ia_rp(NULL)
  
  p_ia <- isolate(input$pollutant_rose)
  s_ia <- isolate(input$station_rose)
  yr_ia <- isolate(input$year_rose)
  tms   <- trimestres_del_anio(yr_ia)
  
  texto_analisis_ia_rp("Estableciendo conexión segura con Google...")
  
  df_full <- datos_rose()
  
  # --- Helper: resume un trimestre en tabla de dirección + bins ---
  resumir_trimestre <- function(df_full, q_rango, q_label) {
    df_q <- df_full[df_full$date >= q_rango[1] & df_full$date <= q_rango[2], ]
    
    if (nrow(df_q) == 0 || !p_ia %in% names(df_q) ||
        sum(!is.na(df_q[[p_ia]])) == 0) {
      return(list(trimestre = q_label, error = "Sin datos válidos"))
    }
    
    tryCatch({
      res_obj   <- plot_pollution_rose(data = df_q, pollutant = p_ia)
      datos_df  <- as.data.frame(res_obj$data)
      cols_bins <- grep("^Interval", names(datos_df), value = TRUE)
      
      resumen <- datos_df[, c("wd", cols_bins), drop = FALSE]
      resumen$frecuencia_total_pct <- rowSums(resumen[, cols_bins], na.rm = TRUE)
      
      # Renombrar bins a lenguaje claro
      etiquetas <- c("concentracion_baja", "concentracion_media_baja",
                     "concentracion_media", "concentracion_media_alta",
                     "concentracion_alta")
      for (i in seq_along(cols_bins)) {
        label <- if (i <= length(etiquetas)) etiquetas[i] else paste0("nivel_", i)
        names(resumen)[names(resumen) == cols_bins[i]] <- label
      }
      
      list(trimestre = q_label, datos = resumen)
      
    }, error = function(e) {
      detalle <- tryCatch(httr2::resp_body_string(e$resp), error = function(x) "sin detalle")
      message("Gemini respondió: ", detalle)          # <- nueva
      texto_analisis_ia_rp(paste("Error al conectar con Gemini:", e$message))
    })
  }
  
  # --- Construir JSON con los 4 trimestres ---
  datos_4q <- list(
    resumir_trimestre(df_full, tms$Q1, "Q1 Enero-Marzo"),
    resumir_trimestre(df_full, tms$Q2, "Q2 Abril-Junio"),
    resumir_trimestre(df_full, tms$Q3, "Q3 Julio-Septiembre"),
    resumir_trimestre(df_full, tms$Q4, "Q4 Octubre-Diciembre")
  )
  
  datos_json <- jsonlite::toJSON(
    list(
      contaminante = p_ia,
      estacion     = s_ia,
      anio         = yr_ia,
      descripcion  = paste(
        "Datos de rosa de contaminantes para", p_ia, "en la estación", s_ia,
        "durante el año", yr_ia, "divididos en 4 trimestres.",
        "Cada trimestre tiene datos por sector de dirección del viento.",
        "Los niveles van de concentración baja a alta.",
        "frecuencia_total_pct indica qué tan frecuente es el viento desde esa dirección."
      ),
      trimestres = datos_4q
    ),
    auto_unbox = TRUE, pretty = FALSE, na = "null"
  )
  
  #Llamada a Gemini
  tryCatch({
    api_key <- Sys.getenv("GEMINI_API_KEY")
    url_ia <- GEMINI_URL

    
    prompt_texto <- paste0(
      "Eres un experto en calidad del aire de Bogotá. ",
      "Analiza los datos de Rosas de Contaminantes para '", p_ia,
      "' en la estación '", s_ia, "' durante el año ", yr_ia, ". ",
      "Los datos están divididos en 4 trimestres. Cada trimestre tiene sectores de dirección del viento ",
      "con sus frecuencias y niveles de concentración del contaminante. ",
      
      "Por favor realiza un análisis COMPARATIVO entre trimestres que incluya: ",
      "1) Para cada trimestre: direcciones predominantes del viento y si coinciden con altas concentraciones. ",
      "2) Comparación entre trimestres: ¿en qué época del año es peor la contaminación y por qué? ",
      "3) ¿Cambia la dirección de procedencia del contaminante entre estaciones del año? Esto puede indicar ",
      "   cambios en fuentes o en patrones de viento estacionales. ",
      "4) Conclusión sobre el riesgo para la zona a lo largo del año. ",
      
      "El análisis debe ser claro para el público general pero mantener rigor técnico. ",
      "No menciones los nombres técnicos de las columnas (como 'frecuencia_total_pct'). ",
      "Usa lenguaje natural: 'vientos desde el norte', 'niveles altos de concentración', etc. ",
      "Organiza la respuesta con subtítulos por trimestre y luego una sección comparativa final. ",
      
      "Datos JSON: ", datos_json
    )
    
    cuerpo <- list(
      contents = list(
        list(parts = list(list(text = prompt_texto)))
      )
    )
    
    resp <- httr2::request(url_ia) %>%
      httr2::req_url_query(key = api_key) %>%
      httr2::req_body_json(cuerpo) %>%
      httr2::req_method("POST") %>%
      httr2::req_perform()
    
    resultado <- httr2::resp_body_json(resp)
    
    if (!is.null(resultado$candidates)) {
      texto_final <- resultado$candidates[[1]]$content$parts[[1]]$text
      texto_analisis_ia_rp(texto_final)
    } else {
      texto_analisis_ia_rp("El servidor respondió pero no generó texto. Intenta de nuevo.")
    }
    
  }, error = function(e) {
    texto_analisis_ia_rp(paste("Error al conectar con Gemini:", e$message))
  })
})

output$analisis_ia_out_rp <- renderUI({
  texto <- texto_analisis_ia_rp()
  if (is.null(texto) || texto == "") {
    p("Haz clic en 'Analizar Rosa' para generar una interpretación automática.",
      style = "color: #888; font-style:italic; padding:10px")
  } else {
    div(
      class = "analisis-container",
      style = "background-color:#f8f9fa; border-left:4px solid #0277BD; padding:15px; border-radius:4px",
      markdown(texto)
    )
  }
})


#----LOGICA PAGINA: Correlacion de Contaminantes----

datos_corplot <- reactiveVal(NULL)
esta_cargando_corplot <- reactiveVal(FALSE)

#Variables IA
v_res_cor_objeto <- reactiveVal(NULL) #Guarda el objeto de openar
texto_analisis_ia_cor <- reactiveVal("") #Guarda la respuesta
esta_analizando_ia <- reactiveVal(FALSE) #Estado de carga de la ia

# Control Dinámico Botón
output$control_corplot_ui <- renderUI({
  if(esta_cargando_corplot()){
    div(
      style= "padding:15px; background: #f0fdf4; border-radius: 12px; border: 1px solid #dcfce7; text-align: center;",
      # Un spinner pequeño o icono de carga
      icon("circle-notch", class = "fa-spin", style = "color: #28a745; font-size: 1.5rem; margin-bottom: 10px;"),
      p("Descargando datos de la RMCAB...", style="font-weight:bold; color: #166534; margin-bottom: 5px"),
      textOutput("mensaje_carga_corplot")
    )
  } else {
    actionButton(
      "generar_corplot", 
      "Generar Correlación de Contaminantes",
      icon = icon("table"),
      # Quitamos "btn-primary" para usar nuestro propio estilo
      style = "
        width: 100%;
        font-weight: 700;
        padding: 15px;
        border-radius: 12px;
        border: none;
        background: #0369A1;
        color: white;
        box-shadow: 0 4px 15px rgba(40, 167, 69, 0.2);
        transition: all 0.3s ease; /* CLAVE para el hover */
        cursor: pointer;
      "
    )
  }
})


# Lógica descarga al presionar botón
observeEvent(input$generar_corplot, {
  req(input$dates_corplot, input$station_corplot)

  datos_corplot(NULL)
  texto_analisis_ia_cor("")
  v_res_cor_objeto(NULL)
  esta_cargando_corplot(TRUE)
  
  withProgress(message = "Obteniendo datos para matriz...", value=0.2, {
    output$mensaje_carga_corplot <- renderText({ 
      paste("Analizando estación:", input$station_corplot) 
    })
    
    # Ejecutamos descarga
    df <- try({
      get_data_clean(
        aqs = input$station_corplot,
        start_date = format(input$dates_corplot[1], "%d-%m-%Y"),
        end_date = format(input$dates_corplot[2], "%d-%m-%Y")
      )
    }, silent = TRUE)
    
    # Detectar error técnico (Bosa/Usme/API)
    if(inherits(df, "try-error") || is.null(df) || (is.data.frame(df) && nrow(df)==0)){
      showNotification(
        paste("La estación no reporta datos suficientes para la matriz de correlación en estas fechas."),
        type = "warning",
        duration = 10
      )
      datos_corplot(NULL)
    } else {
      datos_corplot(df)
    }
  })
  esta_cargando_corplot(FALSE)
})

# Renderizar la gráfica
output$plot_corplot <- renderPlot({

  df <- datos_corplot()
  if(is.null(df)) return(NULL)
  
  # Verificar dataframe válido
  if(!is.data.frame(df) || nrow(df) < 5){
    plot.new()
    text(0.5, 0.5,"No hay suficientes datos para calcular correlación.",cex = 1.2)
    return()
  }
  # Variables numéricas
  variables_permitidas <- c("pm10","pm2.5","no","no2","nox","so2","co","ozono","temperatura","hr") #Contaminantes + humedad + temperatura
  
  df_num <- df[, intersect(variables_permitidas, names(df)), drop = FALSE]
  
  if(ncol(df_num) < 2){
    plot.new()
    text(0.5, 0.5,"No hay suficientes variables numéricas.",cex = 1.2)
    return()
  }
  
  # Quitar columnas con pocos datos
  df_num <- df_num[, colSums(!is.na(df_num)) > 5, drop = FALSE]
  
  # Quitar columnas constantes
  df_num <- df_num[, sapply(df_num, function(x) sd(x, na.rm = TRUE) > 0), drop = FALSE]
  
  if(ncol(df_num) < 2){
    plot.new()
    text(0.5, 0.5,"Las variables no presentan variabilidad suficiente.",cex = 1.2)
    return()
  }
  
  # Calcular matriz
  
  matriz_cor <- cor(df_num, use = "pairwise.complete.obs")
  
  # Verificar matriz válida
  if(any(is.na(matriz_cor)) || ncol(matriz_cor) < 2){
    plot.new()
    text(0.5, 0.5,"No fue posible construir una matriz de correlación válida.",cex = 1.2)
    return()
  }
  
  # Graficar
  par(bg = "white", mar = c(1,1,3,1))
  
  corrplot::corrplot(matriz_cor,method = "ellipse",type = "full",order = "hclust",addCoef.col = "black",number.cex = 0.7,tl.col = "black",tl.cex = 0.9,tl.srt = 45,col = colorRampPalette(c("#83D0A4", "#FAFFB5","#A32B50" ))(200))
  
  title(main = paste("Matriz de Correlación - Estación", input$station_corplot),line = 1)
})
#Analisis IA
observeEvent(input$btn_analizar_cor, {
  req(v_res_cor_objeto()) 
  texto_analisis_ia_cor(NULL)
  
  if(is.null(v_res_cor_objeto()$data)) {
    showNotification("Error: No hay datos en la matriz para analizar.", type = "error")
    return()
  }
  
  res_obj <- v_res_cor_objeto()
  datos_df <- as.data.frame(res_obj$data)
  
  # Aislamos para evitar reactividad no deseada

  s_ia_cor <- isolate(input$station_corplot)
  
  names(datos_df)[1]<- "var1"
  names(datos_df)[2]<- "var2"
  
  if("cor" %in% names(datos_df)){
    names(datos_df)[names(datos_df) == "cor"] <- "valor"
  } else {
    names(datos_df)[3]<-"valor"
  }
  
  
  texto_analisis_ia_cor("Analizando matriz de correalciones")
  
  # Preparar datos
 datos_df <- datos_df[as.character(datos_df$var1) != as.character(datos_df$var2), ]
 datos_df$valor <- round(as.numeric(datos_df$valor), 1)
 datos_df<- datos_df[as.numeric(factor(datos_df$var1))>as.numeric(factor(datos_df$var2)), ]
 datos_json <- jsonlite::toJSON(datos_df)
  
  tryCatch({
    api_key <- Sys.getenv("GEMINI_API_KEY")
    url_ia <- GEMINI_URL
    
    # Construcción manual del cuerpo para asegurar compatibilidad total
    cuerpo <- list(
      contents = list(
        list(parts = list(list(text = paste(
          "Actúa como un experto en calidad del aire de la red RMCAB de Bogotá.",
          "Analiza la siguiente matriz de correlación de contaminantes:", datos_json,"para la estacion", s_ia_cor,
          "Explica qué significan las correlaciones más fuertes (cercanas a 1 o -1)",
          "y menciona posibles fuentes comunes o reacciones químicas (como el ciclo fotoquímico NO2-O3) en el contexto de Bogotá."
        ))))
      )
    )
    
    # Petición usando el método de tubería (pipeline) de httr2
    resp <- httr2::request(url_ia) %>%
      httr2::req_url_query(key = api_key) %>%
      httr2::req_body_json(cuerpo) %>%
      httr2::req_method("POST") %>%
      httr2::req_perform()
    
    # Procesar respuesta
    resultado <- httr2::resp_body_json(resp)
    
    # Extraer texto (con validación de existencia)
    if (!is.null(resultado$candidates)) {
      texto_final <- resultado$candidates[[1]]$content$parts[[1]]$text
      texto_analisis_ia_cor(texto_final)
    } else {
      texto_analisis_ia_cor("El servidor respondió pero no generó texto. Intenta de nuevo.")
    }
    
  }, error = function(e) {
    # Si sigue saliendo 404, el mensaje nos dirá exactamente qué URL falló
    texto_analisis_ia_cor(paste("Error en la ruta del modelo:", e$message))
    message("Error 404 detectado. URL intentada: ", url_ia)
  })
})

output$analisis_ia_out_cor<- renderUI({
  if(texto_analisis_ia_cor()==""){
    p("Haz clic en 'Analizar Gráfica' para generar una interpretacion automática.",
      style = "color: #888; font-style:italic; padding:10px")
  }else{
    div(
      class="analisis-container",
      style="background-color:#f8f9fa; border-left:4px solid #0d6efd; padding:15px; border-radius:px",
      markdown(texto_analisis_ia_cor())
    )
  }
})

#------------------- PAGINA: MAPA GIF -------------------------------------------
datos_gif_path <- reactiveVal(NULL)

# Cargar datos históricos precalculados
datos_historicos_gif <- tryCatch({
  readRDS("datos/datos_gif_historicos.rds")
}, error = function(e) {
  message("Archivo histórico no encontrado")
  NULL
})

# Descargar fondo
fondo_bogota <- tryCatch({
  cache_path <- "datos/fondo_bogota.rds"
  if (file.exists(cache_path)){
    obj <- readRDS(cache_path)
    # Verificar que sea SpatRaster, si no, regenerar
    if (!inherits(obj, "SpatRaster")) {
      file.remove(cache_path)
      stop("Caché inválido, regenerando...")
    }
    obj
  } else {
    bbox_bogota <- sf::st_bbox(
      c(xmin = -74.40, ymin = 4.50, xmax = -73.85, ymax = 4.78),
      crs = sf::st_crs(4326)
    )
    tiles <- maptiles::get_tiles(
      x        = bbox_bogota,
      provider = "OpenStreetMap",
      zoom     = 11,
      crop     = TRUE
    )
    saveRDS(tiles, cache_path)
    tiles
  }
}, error = function(e) {
  message("Error cargando calles OSM: ", e$message)
  NULL
})
# descargar perimetro de bogota
bogota_poligono <- tryCatch({
  cache_pol <- "datos/bogota_poligono.rds"
  if (file.exists(cache_pol)){
    readRDS(cache_pol)
  } else {
    bog    <- geodata::gadm("COL", level = 2, path = tempdir())
    bog_sf <- sf::st_as_sf(bog)
    bogota <- bog_sf[bog_sf$NAME_2 == "Bogotá D.C.", ]
    saveRDS(bogota, cache_pol)
    bogota
  }
}, error = function(e) {
  message("Error descargando perímetro: ", e$message)
  NULL
})

# Botón dinámico
output$control_gif_ui <- renderUI({
    actionButton(
      "generar_gif", 
      "Generar GIF",
      icon = icon("film"),
      # Quitamos "btn-primary" para usar nuestro propio estilo
      style = "
        width: 100%;
        font-weight: 700;
        padding: 15px;
        border-radius: 12px;
        border: none;
        background: #FBC02D;
        color: white;
        box-shadow: 0 4px 15px rgba(40, 167, 69, 0.2);
        transition: all 0.3s ease; /* CLAVE para el hover */
        cursor: pointer;
      "
    )
  })


observeEvent(input$generar_gif, {
  p_sel <- input$pollutant_gif
  req(p_sel)
  #horas_ventana <- 24
  
  withProgress(message = "Descargando datos de ayer...", value = 0, {
    
    incProgress(0.1, detail = "Obteniendo datos recientes...")
    
    # Rango: últimas 24 horas
    ahora_bogota <- lubridate::with_tz(Sys.time(), "America/Bogota")
    fecha_hoy    <- as.Date(ahora_bogota)
    fecha_ayer   <- fecha_hoy - 1
    # Límites de ayer: 00:00 de ayer hasta 00:00 de hoy
    inicio_ayer <- as.POSIXct(paste(fecha_ayer, "00:00:00"), tz = "America/Bogota")
    fin_ayer    <- as.POSIXct(paste(fecha_hoy,  "00:00:00"), tz = "America/Bogota")
    
    # Descargar datos de todas las estaciones
    estaciones_lista <- rmcab_aqs$aqs[!rmcab_aqs$aqs %in% c("Bosa", "Usme")]
    
    datos_lista <- list()
    for(est in estaciones_lista){
      tryCatch({
        df <- get_data_clean(
          aqs        = est,
          start_date = format(fecha_ayer, "%d-%m-%Y"),
          end_date   = format(fecha_hoy,  "%d-%m-%Y")
        )
        if(is.null(df) || nrow(df) == 0) next
        datos_lista[[est]] <- df
      }, error = function(e) message("Error descargando: ", est))
    }
    
    if(length(datos_lista) == 0){
      showNotification("No se pudieron obtener datos recientes.", type = "error")
      return()
    }
    
    # Combinar todas las estaciones
    datos_24h <- bind_rows(datos_lista)
    
    # Asegurar que date sea POSIXct y extraer hora
    datos_24h$date <- as.POSIXct(datos_24h$date, tz = "UTC")
    datos_24h$date <- lubridate::with_tz(datos_24h$date, tzone = "America/Bogota")
    datos_24h$date_hora <- as.POSIXct(format(datos_24h$date, "%Y-%m-%d %H:00:00"), 
                                      tz = "America/Bogota")
    datos_24h$hora <- format(datos_24h$date, "%Y-%m-%d %H:00")
    
    # Solo los datos de ayer
    datos_24h <- datos_24h %>%
      filter(date >= inicio_ayer, date < fin_ayer)
    # Calcular IBOCA por estación y hora
    horas_unicas <- sort(unique(datos_24h$date_hora))
    
    datos_horarios <- purrr::map_dfr(horas_unicas, function(h){
      purrr::map_dfr(unique(datos_24h$site), function(est){
        df_est <- datos_24h %>% filter(site == est)
        if(nrow(df_est) == 0) return(NULL)
        
        iboca <- calcular_iboca_horario(df_est, h, contaminante = p_sel)   # <- cambio
        
        data.frame(
          hora  = format(h, "%Y-%m-%d %H:00"),
          site  = est,
          lat   = df_est$lat[1],
          lon   = df_est$lon[1],
          valor = iboca
        )
      })
    }) %>% filter(!is.na(valor), !is.na(lat), !is.na(lon))
    
    if(nrow(datos_horarios) == 0){
      showNotification("No hay datos válidos para ayer.", type = "warning")
      return()
    }
    
    incProgress(0.4, detail = "Generando frames...")
    
    # Grilla de interpolación
    grilla <- terra::rast(
      xmin = -74.40, xmax = -73.85,
      ymin =  4.50,  ymax =  4.78,
      resolution = 0.005,
      crs = "EPSG:4326"
    )
    
    grilla_sf <- sf::st_as_sf(
      as.data.frame(terra::xyFromCell(grilla, 1:terra::ncell(grilla))),
      coords = c("x", "y"), crs = 4326
    )
    
    bogota_vect <- if(!is.null(bogota_poligono)) terra::vect(bogota_poligono) else NULL
    
    horas <- sort(unique(datos_horarios$hora))
    
    icono_img  <- png::readPNG("www/broadcasting.png")
    icono_grob <- grid::rasterGrob(icono_img)
    
    frames <- lapply(horas, function(h){
      df_h <- datos_horarios %>% filter(hora == h)
      if(nrow(df_h) < 2) return(NULL)
      
      puntos_sf <- sf::st_as_sf(df_h, coords = c("lon", "lat"), crs = 4326)
      
      idw_result <- tryCatch({
        suppressMessages(
        gstat::idw(formula = valor ~ 1,
                   locations = puntos_sf,
                   newdata   = grilla_sf,
                   idp       = 2) )
      }, error = function(e) NULL)
      
      if(is.null(idw_result)) return(NULL)
      
      r <- grilla
      terra::values(r) <- idw_result$var1.pred
      if(!is.null(bogota_vect)) r <- terra::mask(r, bogota_vect)
      
      df_plot <- as.data.frame(r, xy = TRUE)
      names(df_plot) <- c("x", "y", "valor")
      
      ggplot() +
        { if(!is.null(fondo_bogota))
          tidyterra::geom_spatraster_rgb(data = fondo_bogota)
          else
            annotate("rect", xmin=-74.40, xmax=-73.85,
                     ymin=4.50, ymax=4.78, fill="#EEE8DA")
        } +
        geom_raster(data = df_plot,
                    aes(x = x, y = y, fill = valor),
                    alpha = 0.70) +
        purrr::map(seq_len(nrow(df_h)), function(j){
          annotation_custom(
            grob = icono_grob,
            xmin = df_h$lon[j] - 0.008, xmax = df_h$lon[j] + 0.008,
            ymin = df_h$lat[j] - 0.008, ymax = df_h$lat[j] + 0.008
          )
        }) +
        scale_fill_gradientn(
          colours = c("#68E045","#FFFE54","#ECBA41","#E63527","#8F3F97","#66329A"),
          values  = scales::rescale(c(0, 50, 100, 150, 200, 300, 500)),
          limits  = c(0, 500),
          oob     = scales::squish,
          name    = "IBOCA"
        ) +
        coord_sf(xlim = c(-74.28, -73.98), ylim = c(4.48, 4.82), expand = FALSE) +
        labs(
          title    = paste("Calidad del Aire en Bogotá -", toupper(p_sel)),
          subtitle = paste0("Hora: ", h, " | Estaciones: ", nrow(df_h))
        ) +
        theme_void() +
        theme(
          plot.title      = element_text(face = "bold", size = 14, hjust = 0.5),
          plot.subtitle   = element_text(size = 11, hjust = 0.5),
          plot.background = element_rect(fill = "white", color = NA),
          legend.position = "none",
          plot.margin     = margin(5, 5, 5, 5)
        )
    })
    
    frames <- Filter(Negate(is.null), frames)
    
    if(length(frames) == 0){
      showNotification("No se pudieron generar frames.", type = "error")
      return()
    }
    
    incProgress(0.8, detail = "Compilando GIF...")
    
    gif_frames <- magick::image_graph(width = 800, height = 700, res = 150)
    lapply(frames, print)
    dev.off()
    
    gif_animado <- magick::image_animate(gif_frames, fps = 2)
    path <- tempfile(fileext = ".gif")
    magick::image_write(gif_animado, path)
    datos_gif_path(path)
  })
})

output$gif_plot_output <- renderImage({
  path <- req(datos_gif_path())
  list(src = path, contentType = "image/gif", width = "70%", height = "auto",
       style = "display:block; margin:auto; max-width:100%;")
}, deleteFile = FALSE)




#----LOGICA PAGINA: SCATTER -------------------

datos_scatter <- reactiveVal(NULL)
esta_cargando_scatter <- reactiveVal(FALSE)


#Variables IA scatter
v_res_scatter_objeto <- reactiveVal(NULL)
texto_analisis_ia_scatter <- reactiveVal("")
esta_analizando_ia_scatter <- reactiveVal (FALSE)
                                


# ---- Botón dinámico ----
output$control_scatter_ui <- renderUI({
  if(esta_cargando_scatter()){
    div(
      style= "padding:15px; background: #f0fdf4; border-radius: 12px; border: 1px solid #dcfce7; text-align: center;",
      # Un spinner pequeño o icono de carga
      icon("circle-notch", class = "fa-spin", style = "color: #28a745; font-size: 1.5rem; margin-bottom: 10px;"),
      p("Descargando datos de la RMCAB...", style="font-weight:bold; color: #166534; margin-bottom: 5px"),
      textOutput("mensaje_carga_scatter")
    )
  } else {
    actionButton(
      "generar_scatter", 
      "Generar Diagrama Bivariado",
      icon = icon("chart-line"),
      # Quitamos "btn-primary" para usar nuestro propio estilo
      style = "
        width: 100%;
        font-weight: 700;
        padding: 15px;
        border-radius: 12px;
        border: none;
        background: #4F46E5;
        color: white;
        box-shadow: 0 4px 15px rgba(40, 167, 69, 0.2);
        transition: all 0.3s ease; /* CLAVE para el hover */
        cursor: pointer;
      "
    )
  }
})

# ---- Descarga al presionar botón ----
observeEvent(input$generar_scatter, {
  req(input$dates_scatter, input$station_scatter)
  esta_cargando_scatter(TRUE)
  withProgress(message = "Descargando datos de la RMCAB...", value = 0.3, {
    output$mensaje_carga_scatter <- renderText({
      paste("Procesando estación:", input$station_scatter)
    })
    df <- try({
      get_data_clean(
        aqs = input$station_scatter,
        start_date = format(input$dates_scatter[1], "%d-%m-%Y"),
        end_date   = format(input$dates_scatter[2], "%d-%m-%Y")
      )
    }, silent = TRUE)
    if (inherits(df, "try-error")) {
      datos_scatter("error_api")
    } else {
      datos_scatter(df)
    }
  })
  esta_cargando_scatter(FALSE)
})
# ---- Renderizado del diagrama ----
output$plot_scatter <- renderPlot({
  df <- datos_scatter()
  req(df,input$Pollutant_x,input$Pollutant_y)
  
  if (is.character(df)&& df=="error_api") return (NULL)
  
  
  shiny::validate(
    shiny::need(input$Pollutant_x %in% names(df), paste("La estación no mide", input$Pollutant_x)),
    shiny::need(input$Pollutant_y %in% names(df), paste("La estación no mide", input$Pollutant_y))
  )
  
  # Intentar graficar
  tryCatch({
    # Usamos el dataframe filtrado
    resultado<- plot_scatter(df,input$Pollutant_x, input$Pollutant_y)
    v_res_scatter_objeto(resultado)
    return (resultado)
    
  }, error = function(e){
    v_res_scatter_objeto(NULL)
    validate(paste("Error de graficación:", e$message))
  })
  
}) 

output$plot_corplot_scatter <- renderPlot({

  df <- datos_scatter()
  if(is.null(df)) return(NULL)
  
  # Verificar dataframe válido
  if(!is.data.frame(df) || nrow(df) < 5){
    plot.new()
    text(0.5, 0.5,"No hay suficientes datos para calcular correlación.",cex = 1.2)
    return()
  }
  # Variables numéricas
  variables_permitidas <- c("pm10","pm2.5","no","no2","nox","so2","co","ozono","temperatura","hr") #Contaminantes + humedad + temperatura
  
  df_num <- df[, intersect(variables_permitidas, names(df)), drop = FALSE]
  
  if(ncol(df_num) < 2){
    plot.new()
    text(0.5, 0.5,"No hay suficientes variables numéricas.",cex = 1.2)
    return()
  }
  
  # Quitar columnas con pocos datos
  df_num <- df_num[, colSums(!is.na(df_num)) > 5, drop = FALSE]
  
  # Quitar columnas constantes
  df_num <- df_num[, sapply(df_num, function(x) sd(x, na.rm = TRUE) > 0), drop = FALSE]
  
  if(ncol(df_num) < 2){
    plot.new()
    text(0.5, 0.5,"Las variables no presentan variabilidad suficiente.",cex = 1.2)
    return()
  }
  
  # Calcular matriz
  
  matriz_cor <- cor(df_num, use = "pairwise.complete.obs")
  
  # Verificar matriz válida
  if(any(is.na(matriz_cor)) || ncol(matriz_cor) < 2){
    plot.new()
    text(0.5, 0.5,"No fue posible construir una matriz de correlación válida.",cex = 1.2)
    return()
  }
  
  # Graficar
  par(bg = "white", mar = c(1,1,3,1))
  
  corrplot::corrplot(matriz_cor,method = "ellipse",type = "full",order = "hclust",addCoef.col = "black",number.cex = 0.7,tl.col = "black",tl.cex = 0.9,tl.srt = 45,col = colorRampPalette(c("#83D0A4", "#FAFFB5","#A32B50" ))(200))
  
  title(main = paste("Matriz de Correlación - Estación", input$station_corplot),line = 1)
})

#Analisis IA
observeEvent(input$btn_analizar_scatter,{
  req(datos_scatter())
  df_completo <- datos_scatter()
  
  p_x <- isolate(input$Pollutant_x)
  p_y <- isolate(input$Pollutant_y)
  s_ia <- isolate(input$station_scatter)
  
  df_subset<- df_completo[, c(p_x,p_y), drop=FALSE]
  df_subset <- na.omit(df_subset)
  
  #Validamos que hayan datos
  if(nrow(df_subset)<5){
    texto_analisis_ia_scatter("No hay suficientes datos válidos para calcular la relación entre estos contaminantes")
    return()
  }
  texto_analisis_ia_scatter("Analizando correlacion y tendencias ...")
  
  datos_json<- jsonlite::toJSON(df_subset)
  
  tryCatch({
    api_key <- Sys.getenv("GEMINI_API_KEY")
    url_ia <- GEMINI_URL
    
    cuerpo <- list(
      contents = list(
        list(parts=list(list(text=paste(
          "Eres un Especialista en Calidad del Aire y Análisis Estadístico de la Red de Monitoreo (RMCAB) en Bogotá. ",
          "Tu objetivo es interpretar un Diagrama de Dispersión (Scatter Plot) generado para la estación '", s_ia, "'.\n\n",
          
          "VARIABLES DEL GRÁFICO:\n",
          "- Eje X (Variable Independiente): ", p_x, "\n",
          "- Eje Y (Variable Dependiente): ", p_y, "\n\n",
          
          "DATOS DEL SCATTER PLOT (JSON):\n", datos_json, "\n\n",
          
          "TAREAS DE ANÁLISIS:\n",
          "1. CORRELACIÓN: Determina la fuerza y dirección de la relación (positiva, negativa, nula). ¿Es una relación lineal o existen clusters (agrupamientos)?\n",
          "2. FENOMENOLOGÍA: Explica si estos dos contaminantes comparten una fuente de emisión común en Bogotá (ej. tráfico vehicular si es NO2/PM2.5, o resuspensión si es PM10). ",
          "Considera si uno es un contaminante primario y el otro secundario.\n",
          "3. VALORES ATÍPICOS: Identifica si hay puntos que se alejan significativamente de la tendencia y qué podrían indicar.\n",
          "4. CONCLUSIÓN TÉCNICA: Resume el estado de la calidad del aire para este par de variables en 3 puntos clave.\n\n",
          
          "REGLAS DE FORMATO: Usa Markdown, negritas para términos técnicos y un tono profesional y científico, sin embargo, que una persona sin muchos conocimientos texnicos pueda entender."
        ))))
      )
    )
    resp <- httr2::request(url_ia) %>%
      httr2::req_url_query(key=api_key) %>%
      httr2::req_body_json(cuerpo) %>%
      httr2::req_method("POST") %>%
      httr2::req_perform()
    
    resultado <- httr2::resp_body_json(resp)
    if(!is.null(resultado$candidates)){
      texto_final <- resultado$candidates[[1]]$content$parts[[1]]$text
      texto_analisis_ia_scatter(texto_final)
    } else{
      texto_analisis_ia_scatter("La IA no pudo generar uan respuesta. Intenta de nuevo")
    }
    
  }, error= function(e){
      texto_analisis_ia_scatter(paste("Error en la conexión", e$message))
    
  })
  
  })
output$analisis_ia_scatter_out <- renderUI({
  if(texto_analisis_ia_scatter() == ""){
    p("Haz clic en 'Analizar Relación' para obtener una interpretación experta",
      style="color:#888; font-style:italic; padding:10px")
  } else{
    div(
      class="analisis_container",
      style="background-color:#f0f7ff; border-left:4px solid #2E8B57; padding:15px; border-radius:4px",
      markdown(texto_analisis_ia_scatter())
    )
  }
  
})

#----LOGICA PAGINA: Theil-Sen----
output$img_theilsen <- renderUI({
  req(input$station_ts, input$pollutant_ts)
  
  base <- paste0("TheilSen_", gsub(" ", "_", input$station_ts), "_", input$pollutant_ts)
  
  todos   <- list.files("www/TheilSen")
  nombres <- tools::file_path_sans_ext(todos)
  idx     <- which(tolower(nombres) == tolower(base))
  
  if(length(idx) == 0){
    return(div(
      style = "text-align:center; padding:40px; color:#888;",
      p("No hay gráfica disponible para esta combinación.",
        style = "font-weight:600; margin-bottom:4px;"),
      p("Es posible que la estación no mida este contaminante.",
        style = "font-size:0.85rem;")
    ))
  }
  
  div(
    style = "text-align:center;",
    tags$img(
      src   = paste0("TheilSen/", utils::URLencode(todos[idx[1]])),
      style = "max-width:100%; height:auto; border-radius:10px;"
    )
  )
})
#----LOGICA PAGINA: Calendar Plot----

datos_cal <- reactiveVal(NULL)
esta_cargando_cal <- reactiveVal(FALSE)

output$control_cal_ui <- renderUI({
  if(esta_cargando_cal()){
    div(
      style = "padding:15px; background: #f0fdf4; border-radius: 12px; border: 1px solid #dcfce7; text-align: center;",
      icon("circle-notch", class = "fa-spin", style = "color: #28a745; font-size: 1.5rem; margin-bottom: 10px;"),
      p("Descargando datos de la RMCAB...", style = "font-weight:bold; color: #166534; margin-bottom: 5px")
    )
  } else {
    actionButton(
      "generar_cal",
      "Generar Calendar Plot",
      icon = icon("calendar"),
      style = "
        width: 100%;
        font-weight: 700;
        padding: 15px;
        border-radius: 12px;
        border: none;
        background: #0D9488;
        color: white;
        box-shadow: 0 4px 15px rgba(26, 115, 232, 0.2);
        transition: all 0.3s ease;
        cursor: pointer;
      "
    )
  }
})

observeEvent(input$generar_cal, {
  req(input$anio_cal, input$station_cal)
  
  datos_cal(NULL)
  esta_cargando_cal(TRUE)
  
  # Calcular rango del mes seleccionado
  anio <- as.integer(input$anio_cal)
  #mes  <- as.integer(input$mes_cal)
  
  
  withProgress(message = "Conectando con servidor RMCAB...", value = 0, {
    resultado <- try({
      get_data_clean(
        aqs        = input$station_cal,
        start_date = format(as.Date(paste0(anio, "-01-01")), "%d-%m-%Y"),
        end_date   = format(as.Date(paste0(anio, "-12-31")), "%d-%m-%Y")
      )
    }, silent = TRUE)
    
    if(inherits(resultado, "try-error") || is.null(resultado) || nrow(resultado) == 0){
      showNotification(
        "La estación no reporta datos para el mes seleccionado. Intenta con otro mes o estación.",
        type = "warning",
        duration = 10
      )
      datos_cal(NULL)
    } else {
      datos_cal(resultado)
    }
  })
  esta_cargando_cal(FALSE)
})

output$calendar_plot <- renderPlot({
  input$generar_cal
  
  df <- datos_cal()
  if(is.null(df)) return(NULL)
  
  p_sel <- input$pollutant_cal
  s_sel <- input$station_cal
  
  shiny::validate(
    shiny::need(is.data.frame(df), "Hubo un problema técnico al procesar los datos."),
    shiny::need(nrow(df) > 0, "No hay datos para este período."),
    shiny::need(p_sel %in% names(df), paste("La estación", s_sel, "no mide", p_sel))
  )
  
  tryCatch({
    plot_calendar(
      data      = df,
      pollutant = p_sel,
      anio      = input$anio_cal
      #mes       = input$mes_cal
    )
  }, error = function(e){
    validate("Error de graficación: No hay suficientes datos válidos para este contaminante.")
  })
})

}

shinyApp(ui, server)
  
