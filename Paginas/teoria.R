# Paginas/teoria.R

ui_teoria <- div(
  class = "container-fluid", # Ocupa todo el ancho
  style = "padding: 40px; font-family: 'Manrope', sans-serif;",

  # --- SECCIÓN 1: BIENVENIDA Y CONTEXTO ---
  div(class = "row mb-5 text-center",
      style="margin-top:50px;",
      div(class = "col-12",
          h1("Fundamentos y Monitoreo del Aire en Bogotá", 
             style = "font-weight: 800; color: #2E8B57; font-size: 3rem;"),
          p("Entendiendo la Red de Monitoreo (RMCAB) y los contaminantes que respiramos.", 
            style = "font-size: 1.3rem; color: #555;")
      )
  ),
  
  # --- SECCIÓN 2: LA RED RMCAB (Ancho Completo) ---
  div(class = "row mb-5 align-items-center",
      div(class = "col-md-6",
          h3(bs_icon("geo-alt-fill", class="text-success"), " La Red de Monitoreo (RMCAB)", 
             style="font-weight:700;"),
          p("La calidad del aire en Bogotá no es una suposición; es un dato científico. La ", 
            strong("Red de Monitoreo de Calidad del Aire de Bogotá (RMCAB)"), 
            " es un sistema de vigilancia operado por la Secretaría de Ambiente."),
          p("Actualmente, la red cuenta con más de ", strong("20 estaciones automáticas"), 
            " distribuidas estratégicamente por toda la ciudad, desde Guaymaral en el norte hasta Usme en el sur."),
          tags$ul(
            tags$li(strong("Localidades clave:"), " Kennedy, Puente Aranda y Carvajal-Sevillana suelen reportar mayores niveles por su actividad industrial y alto tráfico."),
            tags$li(strong("Ubicación:"), " Las estaciones están en barrios como Las Ferias, Fontibón, Suba, San Cristóbal y el Tunal."),
            tags$li(strong("Tecnología:"), " Cada estación tiene sensores de alta precisión que miden contaminantes y variables del clima (viento, lluvia, temperatura).")
          )
      ),
      div(class = "col-md-6 text-center",
          
          div(style="background: #E8F5E9; border-radius: 20px; padding: 40px; border: 2px dashed #2E8B57;",
              bs_icon("broadcast", size = "5rem", class = "text-success mb-3"),
              h5("Dato en Tiempo Real", style="font-weight:700;"),
              p("Esta aplicación se conecta con los datos abiertos de la red para procesar la información minuto a minuto.")
          )
      )
  ),
  
  # --- SECCIÓN 3: CONTAMINANTES
  
  h3("Los 'Villanos' del Aire", class = "mb-4", 
     style = "font-weight: 700; border-left: 5px solid #2E8B57; padding-left: 15px;"),
  
  layout_column_wrap(
    width = 1/3,
    
    # PM 2.5 y PM 10
    card(
      class = "shadow-sm", style = "border-top: 5px solid #d9534f; height:100%; border-radius:15px",
      card_header(
        class = "bg-transparent",
        style="border_bottom:none; padding-top:15px",
        h5(strong("Material Particulado (PM2.5 / PM10)"), style="margin:0,color#333")
        ),
      card_body(
        style="display:flex; flex-direction:column",
        div(style="min-height:100px; margin-bottom:10px",
            p("El",strong("PM2.5"), "es 100 veces más delgado que un cabello humano. Debido a su tamaño, puede evadir las defensas naturales de la nariz y llegar a los alvéolos.",
              style="font-size:0.95rem; color: #555;") 
        ),
        
        div(style= "height:150px;display: flex; align-items:center;justify-content:center; border-radius:8px; overflow:hidden; margin-bottom:15px",
            tags$img(
              src="pm25_pm10.jpg",
              class = "img-fluid", 
              style = "max-height:180px; width:auto%; object-fit:contain;"
              )
            ),
        card_footer(
          style="min-height:40px",
          tags$small("Efectos: Enfermedades cardiovasculares, asma y reducción de la visibilidad (haze).",
                     style="color:#7f8c8d; font-style:italic")
        )
      )
    ),
    
    
    # Ozono O3
    card(
      class = "shadow-sm", style = "border-top: 5px solid #5bc0de; height:100%; border-radius:15px",
      card_header(
        class = "bg-transparent",
        style="border_bottom:none; padding-top:15px",
        h5(strong("Ozono Troposférico (O3)"), style="margin:0,color#333")
      ),
      card_body(
        style="display:flex; flex-direction:column",
        div(style="min-height:100px; margin-bottom:10px",
            p("No se emite por un tubo de escape; se 'cocina' en el aire. Es el resultado de una reacción química entre los rayos del sol y los gases de los autos. En Bogotá, sus niveles suben cuando el cielo está despejado y hace mucho sol.",
              style="font-size:0.95rem; color: #555;") 
        ),
        
        div(
          class="text-center my-3",
          style= "height:150px;display: flex; align-items:center;justify-content:center; border-radius:8px; overflow:hidden; margin-bottom:15px",
            tags$img(
              src="ozono.jpg",
              class = "img-fluid", 
              style = "max-height:100%; width:auto; object-fit:contain;"
            )
        ),
        card_footer(
          style="min-height:40px",
          tags$small("Es un contaminante secundario y un potente irritante pulmonar.",
                     style="color:#7f8c8d; font-style:italic")
        )
      )
    ),

    # CO y CO2
    card(
      class = "shadow-sm", style = "border-top: 5px solid #f0ad4e;",
      card_header(strong("Gases de Carbono (CO / CO2)")),
      card_body(
        style="display:flex; flex-direction:column",
        div(style="min-height:100px; margin-bottom:10px",
            p("El CO es el 'enemigo invisible': incoloro e inodoro, desplaza el oxígeno en la sangre siendo altamente tóxico. Por su parte, el CO2 no es tóxico directamente, pero actúa como una 'cobija térmica' (Efecto Invernadero) que atrapa el calor en la ciudad.",
              style="font-size:0.95rem; color: #555;") 
        ),
        
        div(
          class="text-center my-3",
          style= "height:150px;display: flex; align-items:center;justify-content:center; border-radius:8px; overflow:hidden; margin-bottom:15px",
          tags$img(
            src="co_co2.jpg",
            class = "img-fluid", 
            style = "max-height:100%; width:auto; object-fit:contain;"
          )
        ),
        card_footer(
          style="min-height:40px",
          tags$small("Fuente: Motores de gasolina y procesos industriales.",
                     style="color:#7f8c8d; font-style:italic")
        )
      )
      ),
    
    # NOx
    card(
      class = "shadow-sm", style = "border-top: 5px solid #5cb85c;",
      card_header(strong("Óxidos de Nitrógeno (NOx)")),
      card_body(
        style="display:flex; flex-direction:column",
        div(style="min-height:100px; margin-bottom:10px",
            p("Son los culpables de esa 'nata' o capa marrón que ves sobre el horizonte de Bogotá en las mañanas. Son gases muy reactivos que, al mezclarse con la humedad del aire, pueden formar ácidos que dañan edificios y plantas.",
              style="font-size:0.95rem; color: #555;") 
        ),
        
        div(
          class="text-center my-3",
          style= "height:150px;display: flex; align-items:center;justify-content:center; border-radius:8px; overflow:hidden; margin-bottom:15px",
          tags$img(
            src="nox.jpg",
            class = "img-fluid", 
            style = "max-height:100%; width:auto; object-fit:contain;"
          )
        ),
        card_footer(
          style="min-height:40px",
          tags$small("Precursores de la lluvia ácida y del ozono superficial.",
                     style="color:#7f8c8d; font-style:italic")
        )
      ),
    ),
    
    
    
    # SO2
    card(
      class = "shadow-sm", style = "border-top: 5px solid #9c27b0;",
      card_header(strong("Dióxido de Azufre (SO2)")),
      card_body(
        style="display:flex; flex-direction:column",
        div(style="min-height:100px; margin-bottom:10px",
            p("Tiene un olor penetrante y sofocante, similar al de un fósforo recién encendido. Proviene de combustibles 'sucios' (con mucho azufre) y es tan fuerte que puede corroer metales y piedras con el paso del tiempo.",
              style="font-size:0.95rem; color: #555;") 
        ),
        
        div(
          class="text-center my-3",
          style= "height:150px;display: flex; align-items:center;justify-content:center; border-radius:8px; overflow:hidden; margin-bottom:15px",
          tags$img(
            src="so2.jpg",
            class = "img-fluid", 
            style = "max-height:100%; width:auto; object-fit:contain;"
          )
        ),
        card_footer(
          style="min-height:40px",
          tags$small("Emitido principalmente por la quema de carbón y diésel pesado.",
                     style="color:#7f8c8d; font-style:italic")
        )
      ),
    
    ),
    # Meteorología
    card(
      class = "shadow-sm", style = "border-top: 5px solid #607d8b;",
      card_header(strong("Variables Meteorológicas")),
      card_body(
        style="display:flex; flex-direction:column",
        div(style="min-height:100px; margin-bottom:10px",
            p("Son los directores de orquesta de la contaminación. El viento puede actuar como una escoba que limpia la ciudad, o la lluvia como una ducha que lava las partículas del aire. Sin ellas, los contaminantes no tendrían hacia dónde ir.",
              style="font-size:0.95rem; color: #555;") 
        ),
        
        div(
          class="text-center my-3",
          style= "height:150px;display: flex; align-items:center;justify-content:center; border-radius:8px; overflow:hidden; margin-bottom:15px",
          tags$img(
            src="meterologico.png",
            class = "img-fluid", 
            style = "max-height:100%; width:auto; object-fit:contain;"
          )
        ),
        card_footer(
          style="min-height:40px",
          tags$small("Velocidad/dirección del viento, humedad y temperatura.",
                     style="color:#7f8c8d; font-style:italic")
        )
      ),
    )
  ),
 ##---------seccion 4: Videos explicativos___________________
 h3("Entiende el aire que respiras", class = "mb-4", 
    style = "font-weight: 700; border-left: 5px solid #2E8B57; padding-left: 15px;"),
 div(
   style = "display: flex; flex-wrap: wrap; gap: 16px; justify-content: center;",
 card(
  style = "flex: 0 0 520px; max-width: 520px; border-radius: 15px; border: none; box-shadow: 0 4px 15px rgba(0,0,0,0.05); overflow: hidden;",
   card_header(
     div(class = "d-flex align-items-center",
         bs_icon("play-circle", size = "1.1rem", class = "me-2"),
         span("Procesos e impactos de la contaminación atmosférica (Ingles)", style = "font-weight: 700; font-size: 1rem;")
     ),
     style = "background-color: #D1E6FF; color: black; border: none; padding: 10px;"
   ),
   card_body(
     style = "padding: 10px; background-color: white;",
     fillable = FALSE,
     tags$iframe(
       src = "https://www.youtube.com/embed/bZhH-Cvpnas",
       style = "width: 100%; aspect-ratio: 16 / 9; border: 0; border-radius: 10px;",
       allow = "accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture",
       referrerpolicy = "strict-origin-when-cross-origin",
       allowfullscreen = NA
     )
   )
 ),
 card(
   style = "flex: 0 0 520px; max-width: 520px; border-radius: 15px; border: none; box-shadow: 0 4px 15px rgba(0,0,0,0.05); overflow: hidden;",
   card_header(
     div(class = "d-flex align-items-center",
         bs_icon("play-circle", size = "1.1rem", class = "me-2"),
         span("Conceptos sobre la calidad del aire: ¿qué es PM 10 y PM 2,5?", style = "font-weight: 700; font-size: 1rem;")
     ),
     style = "background-color: #99D49C; color: black; border: none; padding: 10px;"
   ),
   card_body(
     style = "padding: 10px; background-color: white;",
     fillable = FALSE,
     tags$iframe(
       src = "https://www.youtube.com/embed/CCyUXaUv06k",
       style = "width: 100%; aspect-ratio: 16 / 9; border: 0; border-radius: 10px;",
       allow = "accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture",
       referrerpolicy = "strict-origin-when-cross-origin",
       allowfullscreen = NA
     )
   )
 ),
 card(
   style = "flex: 0 0 520px; max-width: 520px; border-radius: 15px; border: none; box-shadow: 0 4px 15px rgba(0,0,0,0.05); overflow: hidden;",
   card_header(
     div(class = "d-flex align-items-center",
         bs_icon("play-circle", size = "1.1rem", class = "me-2"),
         span("Todo lo que debes saber sobre la calidad del aire", style = "font-weight: 700; font-size: 1rem;")
     ),
     style = "background-color: #A6DDCF; color: black; border: none; padding: 10px;"
   ),
   card_body(
     style = "padding: 10px; background-color: white;",
     fillable = FALSE,
     tags$iframe(
       src = "https://www.youtube.com/embed/FtKg9zJ6oNQ",
       style = "width: 100%; aspect-ratio: 16 / 9; border: 0; border-radius: 10px;",
       allow = "accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture",
       referrerpolicy = "strict-origin-when-cross-origin",
       allowfullscreen = NA
     )
   )
 ),
 card(
   style = "flex: 0 0 520px; max-width: 520px; border-radius: 15px; border: none; box-shadow: 0 4px 15px rgba(0,0,0,0.05); overflow: hidden;",
   card_header(
     div(class = "d-flex align-items-center",
         bs_icon("play-circle", size = "1.1rem", class = "me-2"),
         span("31 minutos - Nota Verde - Contaminación del aire", style = "font-weight: 700; font-size: 1rem;")
     ),
     style = "background-color: #9EB0C9; color: black; border: none; padding: 10px;"
   ),
   card_body(
     style = "padding: 10px; background-color: white;",
     fillable = FALSE,
     tags$iframe(
       src = "https://www.youtube.com/embed/9HHxVhZwXoQ",
       style = "width: 100%; aspect-ratio: 16 / 9; border: 0; border-radius: 10px;",
       allow = "accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture",
       referrerpolicy = "strict-origin-when-cross-origin",
       allowfullscreen = NA
     )
   )
 ),
 card(
   style = "flex: 0 0 520px; max-width: 520px; border-radius: 15px; border: none; box-shadow: 0 4px 15px rgba(0,0,0,0.05); overflow: hidden;",
   card_header(
     div(class = "d-flex align-items-center",
         bs_icon("play-circle", size = "1.1rem", class = "me-2"),
         span("Efectos sobre la salud de las contaminaciones atmosféricas", style = "font-weight: 700; font-size: 1rem;")
     ),
     style = "background-color: #9EB0C9; color: black; border: none; padding: 10px;"
   ),
   card_body(
     style = "padding: 10px; background-color: white;",
     fillable = FALSE,
     tags$iframe(
       src = "https://www.youtube.com/embed/XCFRE6RKOlA",
       style = "width: 100%; aspect-ratio: 16 / 9; border: 0; border-radius: 10px;",
       allow = "accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture",
       referrerpolicy = "strict-origin-when-cross-origin",
       allowfullscreen = NA
     )
   )
 ),
 card(
   style = "flex: 0 0 520px; max-width: 520px; border-radius: 15px; border: none; box-shadow: 0 4px 15px rgba(0,0,0,0.05); overflow: hidden;",
   card_header(
     div(class = "d-flex align-items-center",
         bs_icon("play-circle", size = "1.1rem", class = "me-2"),
         span("¿Sabes cómo se hacen las mediciones de la calidad del aire?", style = "font-weight: 700; font-size: 1rem;")
     ),
     style = "background-color: #2C6031; color: white; border: none; padding: 10px;"
   ),
   card_body(
     style = "padding: 10px; background-color: white;",
     fillable = FALSE,
     tags$iframe(
       src = "https://www.youtube.com/embed/poAPG-Ek_6E",
       style = "width: 100%; aspect-ratio: 16 / 9; border: 0; border-radius: 10px;",
       allow = "accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture",
       referrerpolicy = "strict-origin-when-cross-origin",
       allowfullscreen = NA
     )
   )
 )
 ),
 ##---------seccion 5: Asistente  GEMINI___________________
 h3("Habla con IA y resuelve tus dudas", class = "mb-4", style = "font-weight: 700; border-left: 5px solid #2E8B57; padding-left: 15px;"),
 card(
   style = "border-radius: 15px; border: none; box-shadow: 0 4px 15px rgba(0,0,0,0.05);",
   card_header(
     div(class = "d-flex align-items-center",
         bs_icon("chat-dots", size = "1.2rem", class = "me-2"),
         span("Pregúntale a los documentos", style = "font-weight: 700;")),
     style = "background-color: #2E8B57; color: white; border: none;"
   ),
   card_body(
     textAreaInput("pregunta_docs", NULL, rows = 2, width = "100%",
                   placeholder = "Escribe tu pregunta sobre calidad del aire..."),
     actionButton("btn_preguntar_docs", "Preguntar", icon = bs_icon("send"),
                  style = "background-color: #2E8B57; color: white; border: none; font-weight: 700;"),
     hr(),
     withSpinner(uiOutput("respuesta_docs"), type = 4, color = "#2E8B57", size = 0.7)
   )
 )
)
