ui_estado_actual <- nav_panel_hidden(
  "pagina_estado_actual", style = "margin-top:100px;",
  
  # --- FILA SUPERIOR: MITAD Y MITAD ---
  layout_column_wrap(
    width = 1/2,
    heights_equal = "row",
    
    # Bloque Izquierdo: Mapa
    card(
      card_header(class = "bg-light", strong("Estaciones de Monitoreo RMCAB")),
      leafletOutput("mapa_bogota", height = "400px")
    ),
    
    # Bloque Derecho: Estado Actual
    card(
      style = "padding:20px; border-radius: 15px;",
      div(class = "text-center mb-3",
          h4("Estado Actual de la Calidad del Aire", style = "font-weight:600")
      ),
      div(class = "d-flex justify-content-around align-items-center mb-4",
          uiOutput("ica_box_ui"),
          uiOutput("contaminante_ui")
      ),
      div(class = "text-center mb-4",
          actionButton("generar_estado", " Generar Estado Actual",
                       icon = icon("play"), class = "btn-success btn-lg",
                       style = "
        width: 100%;
        font-weight: 700;
        padding: 15px;
        border-radius: 12px;
        border: none;
        background: #FF8C8C;
        color: white;
        box-shadow: 0 4px 15px rgba(255, 140, 140, 0.2);
        transition: all 0.3s ease;
        cursor: pointer;
      ")
      ),
      
      uiOutput("contenedor_contaminantes_ui"),
      
      div(style = "background-color: #F8F9FA; padding: 15px; border-radius: 10px; border: 1px solid #eee;",
          p(strong("Nota técnica:"), " Los valores corresponden al promedio de la red monitoreada el día anterior.", 
            style = "font-size: 0.85rem; color: #555; text-align: center;")
      )
    )
  ), # <-- AQUÍ CERRAMOS EL GRID DE LA MITAD SUPERIOR
  
  br(), # Un pequeño espacio de separación vertical
  
  # --- FILA INFERIOR: ANCHO COMPLETO ---
  # Al estar fuera del layout anterior, esta tarjeta adopta naturalmente el 100% del ancho del panel
  card(
    style = "border-radius: 15px; width: 100%;", 
    card_header(strong("¿Qué es el IBOCA?")),
    card_body(
      p("El", strong("Índice Bogotano de Calidad del Aire (IBOCA)"),
        "es un instrumento que sirve para comunicar el estado de la calidad del aire en Bogotá, considerando los principales contaminantes atmosféricos por la Red de Monitoreo de Calidad del Aire de Bogotá (RMCAB)."),
      br(),
      
      # Barra de degradé
      div(style = "width:100%; height:30px; border-radius:8px;
                 background: linear-gradient(to right,
                 #68E045, #FFFE54, #ECBA41, #E63527, #8F3F97, #66329A);
                 margin-bottom:6px;"),
      
      # Números debajo del degradé
      div(style = "display:flex; justify-content:space-between; 
                 font-size:0.8rem; color:#555; margin-bottom:12px; padding: 0 5px;",
          span("0"), span("50"), span("100"), span("150"), 
          span("200"), span("300"), span("500")
      ),
      
      # Etiquetas de colores
      div(style = "display:flex; justify-content:space-between; flex-wrap:wrap; gap:8px; padding: 0 5px;",
          div(style = "display:flex; align-items:center; gap:6px;",
              div(style = "width:18px; height:18px; background:#68E045; border-radius:50%;"),
              span("Bajo", style = "font-size:0.85rem;")
          ),
          div(style = "display:flex; align-items:center; gap:6px;",
              div(style = "width:18px; height:18px; background:#FFFE54; border-radius:50%; border:1px solid #ccc;"),
              span("Moderado", style = "font-size:0.85rem;")
          ),
          div(style = "display:flex; align-items:center; gap:6px;",
              div(style = "width:18px; height:18px; background:#ECBA41; border-radius:50%;"),
              span("Regular", style = "font-size:0.85rem;")
          ),
          div(style = "display:flex; align-items:center; gap:6px;",
              div(style = "width:18px; height:18px; background:#E63527; border-radius:50%;"),
              span("Alto", style = "font-size:0.85rem;")
          ),
          div(style = "display:flex; align-items:center; gap:6px;",
              div(style = "width:18px; height:18px; background:#8F3F97; border-radius:50%;"),
              span("Peligroso", style = "font-size:0.85rem;")
          )
      )
    )
  ),
  
  # Botón volver
  actionButton(
    "volver_inicio6", "Volver al menú",
    icon = bs_icon("arrow-left-short"),
    style = "background-color: transparent; color: #FF8C8C; border: 1px solid #DDD6FE; width: 100%; margin-top: 15px; font-weight: 500;"
  ),
  
  # CSS adicional para efectos de 'Hover'
  tags$style(HTML("
     #generar_estado:hover {
        transform: translateY(-5px);
        box-shadow: 0 15px 30px rgba(255, 140, 140, 0.4) !important;
        filter: brightness(1.1);
     }
     #volver_inicio6:hover {
        transform: translateY(-5px);
        box-shadow: 0 15px 30px rgba(255, 140, 140, 0.4) !important;
        filter: brightness(1.1);
     }"
  ))
)
