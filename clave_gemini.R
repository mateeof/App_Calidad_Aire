# 1. Lee los archivos de docs_aprende y los divide en fragmentos pequeños (chunks)
preparar_fragmentos_docs <- function(carpeta = "docs_aprende", palabras_por_chunk = 400) {
  archivos <- list.files(carpeta, pattern = "\\.(pdf|txt|md)$",
                         full.names = TRUE, ignore.case = TRUE)
  if (length(archivos) == 0) return(list())
  
  lista_chunks <- list()
  for (f in archivos) {
    nombre <- basename(f)
    texto_completo <- tryCatch({
      if (grepl("\\.pdf$", f, ignore.case = TRUE)) {
        paste(suppressWarnings(pdftools::pdf_text(f)), collapse = " ")
      } else {
        paste(readLines(f, warn = FALSE, encoding = "UTF-8"), collapse = " ")
      }
    }, error = function(e) "")
    
    # Limpiar saltos de línea y espacios múltiples
    texto_limpio <- gsub("\\s+", " ", trimws(texto_completo))
    palabras <- unlist(strsplit(texto_limpio, " "))
    if (length(palabras) == 0) next
    
    # Dividir en bloques de ~400 palabras
    indices <- split(seq_along(palabras), ceiling(seq_along(palabras) / palabras_por_chunk))
    for (idx in indices) {
      fragmento <- paste(palabras[idx], collapse = " ")
      lista_chunks[[length(lista_chunks) + 1]] <- list(
        documento = nombre,
        texto = fragmento
      )
    }
  }
  return(lista_chunks)
}

# 2. Selecciona los 4 fragmentos más relevantes y consulta a Gemini (menos de 3,000 tokens)
consultar_docs_gemini <- function(historial, chunks_docs, url_ia, api_key = Sys.getenv("GEMINI_API_KEY")) {
  ultima_pregunta <- historial[[length(historial)]]$text
  
  # Extraer palabras clave de la pregunta (más de 3 letras)
  palabras_q <- unique(tolower(unlist(strsplit(gsub("[[:punct:]]", "", ultima_pregunta), "\\s+"))))
  palabras_q <- palabras_q[nchar(palabras_q) > 3]
  
  # Puntuar cada fragmento según coincidencias con la pregunta
  puntajes <- vapply(chunks_docs, function(ch) {
    txt_lower <- tolower(ch$texto)
    sum(vapply(palabras_q, function(p) grepl(p, txt_lower, fixed = TRUE), logical(1)))
  }, numeric(1))
  
  # Tomar los top 4 fragmentos más relevantes
  top_idx <- order(puntajes, decreasing = TRUE)[seq_len(min(4, length(chunks_docs)))]
  contexto_relevante <- paste(vapply(chunks_docs[top_idx], function(ch) {
    paste0("[Fuente: ", ch$documento, "]\n", ch$texto)
  }, character(1)), collapse = "\n\n---\n\n")
  
  instruccion <- paste0(
    "Responde en español, de forma clara, usando ÚNICAMENTE los siguientes fragmentos de los documentos. ",
    "Si la respuesta no está en ellos, di que no la encuentras en los documentos. ",
    "Menciona el nombre del documento (Fuente) que usas.\n\n",
    contexto_relevante
  )
  
  contents <- lapply(historial, function(turno) {
    list(role = turno$role, parts = list(list(text = turno$text)))
  })
  
  cuerpo <- list(
    system_instruction = list(parts = list(list(text = instruccion))),
    contents = contents
  )
  
  resp <- httr2::request(url_ia) |>
    httr2::req_url_query(key = api_key) |>
    httr2::req_body_json(cuerpo, auto_unbox = TRUE) |>
    httr2::req_method("POST") |>
    httr2::req_error(body = function(resp) httr2::resp_body_string(resp)) |>
    httr2::req_perform()
  
  httr2::resp_body_json(resp)
}