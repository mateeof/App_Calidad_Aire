# Paginas/theil_sen.R
library(bsicons)

ui_theilsen <- nav_panel_hidden(
  "pagina_theilsen", style = "margin-top:50px;",
  layout_sidebar(
    sidebar = sidebar(
      title = span(bs_icon("graph-up"), " Tendencia Theil-Sen"),
      bg = "#FDF2F8",
      
      selectInput("station_ts", "Estación de Monitoreo:", choices = NULL),
      selectInput("pollutant_ts", "Contaminante:", choices = NULL),
      
      hr(style = "border-top: 1px solid #FBCFE8;"),
      
      actionButton(
        "volver_inicio8", "Volver al Menú",
        icon = bs_icon("arrow-left-circle"),
        style = "background-color: transparent; color: #455A64; border: 1px solid #CFD8DC; width: 100%; font-weight: 500; border-radius: 6px;"
      )
    ),
    
    card(
      full_screen = TRUE,
      card_header(
        div(class = "d-flex justify-content-between align-items-center",
            span(bs_icon("graph-up"), " Tendencia de Contaminantes (Theil-Sen)"),
            span(class = "badge",
                 style = "background-color: #BE185D; color: white; font-size: 0.75rem; padding: 5px 10px; border-radius: 20px; font-weight: 600;",
                 "Theil-Sen"))
      ),
      card_body(
        uiOutput("img_theilsen")
      ),
      style = "border-radius: 12px; border: 1px solid #FBCFE8;"
    )
  ),
  
  tags$style(HTML("
    #volver_inicio8:hover {
      transform: translateY(-5px);
      box-shadow: 0 15px 30px rgba(69, 90, 100, 0.4) !important;
      filter: brightness(1.1);
    }
  "))
)