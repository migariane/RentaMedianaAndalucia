source("global.R")

# ── UI ──
ui <- page_navbar(
  title = tags$span(
    bsicons::bs_icon("people", size = "1.2em"),
    " Desigualdades Sociales en Andalucia"
  ),
  theme = app_theme,
  header = tags$head(tags$link(rel = "stylesheet", href = "custom.css")),
  fillable = TRUE,

  # ── TAB 1: Explorar ──
  nav_panel(
    title = tags$span(bsicons::bs_icon("map"), " Explorar"),
    layout_sidebar(
      sidebar = sidebar(
        width = 300,
        selectInput("prov", "Provincia:", provincias_disponibles),
        selectInput("ind", "Indicador:", indicadores_completos, selected = "Renta_Mediana_UC"),
        sliderInput("year", "Ano:", min = 2015, max = 2022, value = 2022, sep = "",
                    animate = animationOptions(interval = 2500, loop = FALSE)),
        hr(),
        accordion(
          accordion_panel("Informacion", icon = bsicons::bs_icon("info-circle"),
            p(strong("Datos:"), "Secciones censales de Andalucia, 2015-2022."),
            p(strong("Fuente Renta y Demografia:"), "INE, Atlas de Distribucion de Renta de los Hogares."),
            p(strong("Fuente Esperanza de Vida:"), "BDLPA, Base de Datos Longitudinal de Poblacion de Andalucia (Estadisticas Longitudinales de Supervivencia y Longevidad, cohorte censal 2011, seguimiento hasta 2023). Instituto de Estadistica y Cartografia de Andalucia (IECA) y Universidad de Granada."),
            p(strong("Cartografia:"), "Shapefiles por ano (INE)."),
            hr(),
            p(strong("Autores:"), "Gustavo Rivas Gervilla, Paloma Masso Guijarro, Maja Nikšić, Mario Rivera Izquierdo, Miguel Angel Montero Alonso, Juan Manuel Melchor Rodriguez y Miguel Angel Luque-Fernandez.", tags$a(href="https://migariane.github.io", target="_blank", "migariane.github.io")),
            hr(),
            div(style="text-align: center;", tags$img(src="logo_ugr.png", height="50px", style="margin-bottom: 10px;")),
            p(style="font-size: 0.85em; color: #5d6d7e;", strong("Financiacion:"), "Plan Propio de Investigacion y Transferencia de la Universidad de Granada. 2025. Programa 21. Programa de estimulacion a la investigacion.")
          ),
          accordion_panel("Ayuda", icon = bsicons::bs_icon("question-circle"),
            tags$ul(
              tags$li("Selecciona provincia e indicador para actualizar el mapa."),
              tags$li("Mueve el slider para ver la evolucion temporal."),
              tags$li("Pasa el cursor sobre las secciones para ver detalles."),
              tags$li("Pulsa ▶ para animar la evolucion anual."),
              tags$li("La pestana 'Relaciones' explora la correlacion entre renta y esperanza de vida."),
              tags$li("La pestana 'Series Temporales' muestra la evolucion anual de un indicador para una seccion censal concreta.")
            )
          )
        )
      ),

      layout_columns(
        col_widths = c(2, 2, 2, 3, 3), fill = FALSE,
        value_box("Poblacion", textOutput("total_pob"),
                  showcase = bsicons::bs_icon("people-fill"), theme = "primary"),
        value_box("Renta Mediana", textOutput("renta_media"),
                  showcase = bsicons::bs_icon("currency-euro"), theme = "success"),
        value_box("Edad Media", textOutput("edad_prom"),
                  showcase = bsicons::bs_icon("person"), theme = "info"),
        value_box("Esperanza Vida", textOutput("ev_prom"),
                  showcase = bsicons::bs_icon("heart-pulse"), theme = "danger"),
        value_box("Brecha P90/P10", textOutput("brecha"),
                  showcase = bsicons::bs_icon("arrow-left-right"), theme = "warning")
      ),

      div(class = "narrative-card",
        div(class = "narrative-title",
          tags$span(class = "narrative-icon", bsicons::bs_icon("chat-quote")),
          "Contexto social"
        ),
        div(class = "narrative-text", textOutput("narrativa"))
      ),

      card(
        full_screen = TRUE,
        card_header(
          class = "d-flex justify-content-between align-items-center",
          div(strong("Mapa por seccion censal"), textOutput("map_title", inline = TRUE))
        ),
        card_body(leafletOutput("map", height = "550px"))
      ),

      div(class = "app-footer",
        HTML("Fuente: INE &middot; Atlas de Distribucion de Renta de los Hogares &middot; BDLPA (IECA-UGR) &middot; Secciones censales 2015-2022 <br> Autores: Gustavo Rivas Gervilla, Paloma Masso Guijarro, Maja Nikšić, Mario Rivera Izquierdo, Miguel Angel Montero Alonso, Juan Manuel Melchor Rodriguez y Miguel Angel Luque-Fernandez")
      )
    )
  ),

  # ── TAB 2: Series Temporales ──
  nav_panel(
    title = tags$span(bsicons::bs_icon("graph-up"), " Series Temporales"),
    layout_sidebar(
      sidebar = sidebar(
        width = 300,
        selectInput("ts_prov", "Provincia:", choices = provincias_disponibles, selected = "Granada"),
        selectInput("ts_ind", "Indicador:",
          choices = c(
            "Renta Mediana (€)" = "Renta_Mediana_UC",
            "Brecha P90/P10" = "brecha_p90p10",
            "Brecha Q1 vs Q5" = "brecha_q1_q5",
            "Renta media Q1 (mas pobre)" = "q1_renta",
            "Renta media Q5 (mas rico)" = "q5_renta",
            "Edad Media" = "edad_media",
            "% Menores de 18 anos" = "menor_18",
            "% Mayores de 65 anos" = "mayor_65",
            "Tamano Medio del Hogar" = "tam_hogar",
            "% Hogares Unipersonales" = "hogares_uni",
            "% Poblacion Espanola" = "pob_esp",
            "% Poblacion Extranjera" = "pob_extranjera",
            "Esperanza Vida (Hombres)" = "EV_Hombres",
            "Esperanza Vida (Mujeres)" = "EV_Mujeres",
            "Esperanza Vida (Media)" = "EV_Media"
          ),
          selected = "Renta_Mediana_UC"),
        hr(),
        p(strong("Estadisticos descriptivos"), style = "color:#1a5276; font-weight:600;"),
        div(style = "background:#eaf2f8; border-radius:8px; padding:12px; margin-top:6px;",
          textOutput("ts_stats")
        ),
        hr(),
        p(style = "font-size:0.85em; color:#5d6d7e;",
          "Evolucion temporal del indicador seleccionado a nivel de provincia (2015–2022)."),
        p(style = "font-size:0.85em; color:#5d6d7e;",
          "La EV no varia anualmente porque se calcula sobre todo el periodo de seguimiento de la BDLPA (2011–2023).")
      ),
      card(
        full_screen = TRUE,
        card_header(
          class = "d-flex justify-content-between align-items-center",
          div(strong("Evolucion temporal por provincia"), textOutput("ts_title", inline = TRUE))
        ),
        card_body(plotlyOutput("ts_plot", height = "500px"))
      )
    )
  ),

  # ── TAB 4: Relaciones ──
  nav_panel(
    title = tags$span(bsicons::bs_icon("graph-up"), " Relaciones"),
    layout_sidebar(
      sidebar = sidebar(
        width = 300,
        selectInput("prov_rel", "Provincia (resaltar):",
                    choices = c("Ninguna", sort(unique(renta_provincia$Provincia))),
                    selected = "Ninguna"),
        hr(),
        p(strong("Correlacion Renta vs Esperanza de Vida"),
          style = "color:#1a5276; font-weight:600;"),
        div(class = "correlation-card",
          style = "background:#eaf2f8; border-radius:8px; padding:12px; margin-top:6px;",
          textOutput("correlacion_text")
        ),
        hr(),
        p(style = "font-size:0.85em; color:#5d6d7e;",
          "Cada punto representa una provincia andaluza. La linea muestra la tendencia lineal (minimos cuadrados).")
      ),
      layout_columns(
        col_widths = c(6, 6),
        card(
          full_screen = TRUE,
          card_header(
            class = "d-flex justify-content-between align-items-center",
            div(strong("Renta media vs Esperanza de Vida por provincia"))
          ),
          card_body(plotlyOutput("renta_ev_scatter", height = "450px"))
        ),
        card(
          full_screen = TRUE,
          card_header(
            class = "d-flex justify-content-between align-items-center",
            div(strong("Esperanza de Vida por provincia y sexo"))
          ),
          card_body(plotlyOutput("ev_provincia_sexo_bars", height = "450px"))
        )
      )
    )
  ),

  # ── TAB 4: Causas de Mortalidad ──
  nav_panel(
    title = tags$span(bsicons::bs_icon("heart-pulse"), " Causas Mortalidad"),
    layout_sidebar(
      sidebar = sidebar(
        width = 280,
        radioButtons("causa_sexo", "Sexo:",
                     choices = c("Hombres" = "Hombres", "Mujeres" = "Mujeres"),
                     selected = "Hombres", inline = TRUE),
        hr(),
        p(strong("Esperanza de Vida al nacer observada:"),
          style = "color:#1a5276; font-weight:600;"),
        div(class = "ev-observada-card",
          style = "background:#eaf2f8; border-radius:8px; padding:12px; text-align:center;",
          h2(textOutput("ev_observada_valor"), style = "color:#1a5276; margin:0;"),
          p(textOutput("ev_observada_sexo"), style = "color:#5d6d7e; margin:2px 0 0 0;")
        ),
        hr(),
        p(style = "font-size:0.85em; color:#5d6d7e;",
          "Las tablas de vida se construyen con el metodo de Chiang (1968) aplicado a la BDLPA (cohorte censal 2011, seguimiento 2011-2023, ~637.000 personas)."),
        p(style = "font-size:0.85em; color:#5d6d7e;",
          "La 'ganancia' representa los anos que ganaria la esperanza de vida al nacer si esa causa de muerte se eliminara por completo.")
      ),
      navset_card_underline(
        title = "Analisis de mortalidad por causas",

        nav_panel("Ganancia por causa",
          layout_columns(
            col_widths = c(7, 5),
            card(
              full_screen = TRUE,
              card_header("Anos ganados al eliminar cada causa (tumores: primera causa)"),
              card_body(plotlyOutput("causas_ganancia_plot", height = "450px"))
            ),
            card(
              full_screen = TRUE,
              card_header("Tabla de ganancias"),
              card_body(DT::dataTableOutput("causas_tabla", height = "450px"))
            )
          )
        ),

        nav_panel("EV por banda de edad",
          layout_columns(
            col_widths = c(12),
            card(
              full_screen = TRUE,
              card_header("Esperanza de Vida por banda de edad"),
              card_body(plotlyOutput("causas_ev_bandas", height = "450px"))
            )
          )
        )
      )
    )
  ),

  # ── TAB 5: Metodologia ──
  nav_panel(
    title = tags$span(bsicons::bs_icon("book"), " Metodologia"),
    div(class = "about-section",
      h2("Renta Mediana por Unidad de Consumo"),
      div(class = "definition-card",
        p("Segun el INE, es la renta mediana por unidad de consumo de los hogares,
           calculada dividiendo los ingresos totales del hogar entre las unidades de consumo."),
        p(strong("Escala OCDE modificada:")),
        tags$ul(
          tags$li(strong("1,0"), " — primer adulto del hogar"),
          tags$li(strong("0,5"), " — cada adulto adicional (≥14 anos)"),
          tags$li(strong("0,3"), " — cada menor de 14 anos")
        ),
        p("Permite comparar la capacidad economica de hogares con distinto tamano y composicion.")
      ),

      h2("Indicadores demograficos"),
      div(class = "definition-card",
        tags$ul(
          tags$li(strong("Edad Media:"), " media de la edad de todos los residentes."),
          tags$li(strong("% Menores / Mayores:"), " proporcion de poblacion menor de 18 o mayor de 65."),
          tags$li(strong("Hogares unipersonales:"), " porcentaje de hogares con un solo residente."),
          tags$li(strong("Poblacion extranjera:"), " porcentaje de residentes sin nacionalidad espanola.")
        )
      ),

      h2("Brecha de desigualdad"),
      div(class = "definition-card",
        p("El ratio P90/P10 compara la renta mediana del percentil 90 con la del percentil 10.
           Valores mas altos indican mayor desigualdad territorial dentro de la zona seleccionada.")
      ),

      h2("Esperanza de Vida"),
      div(class = "definition-card",
        p("Numero medio de anos que le quedaria por vivir a una persona recien nacida si las tasas de mortalidad observadas durante el periodo de seguimiento (2011-2023) se mantuvieran constantes."),
        p("Se calcula mediante tablas de vida (metodo de Chiang, 1968) a partir de los microdatos de la BDLPA (Muestra del Censo de 2011, ~637.000 personas con seguimiento hasta 2023)."),
        p(strong("Desagregacion geografica:"), " Los valores estan calculados a nivel de provincia, no de seccion censal. Todas las secciones dentro de una provincia reciben el mismo valor porque el ID de persona en la BDLPA es un numero secuencial de 6 digitos que no contiene informacion geografica mas alla de la provincia."),
        p("Ver el pipeline ", tags$code("pipeline_esperanza_vida_por_causa.R"), " para mas detalles metodologicos.")
      ),

      h2("Fuente de datos"),
      div(class = "definition-card",
        p("Instituto Nacional de Estadistica (INE)."),
        p(tags$a(href = "https://www.ine.es/dyngs/INEbase/es/operacion.htm?c=Estadistica_C&cid=1254736177088&menu=ultiDatos&idp=1254735976608",
                 target = "_blank", "Atlas de Distribucion de Renta de los Hogares (ADRH)")),
        p("BDLPA, Base de Datos Longitudinal de Poblacion de Andalucia (Estadisticas Longitudinales de Supervivencia y Longevidad en Andalucia, cohorte censal 2011, seguimiento hasta 2023). Instituto de Estadistica y Cartografia de Andalucia (IECA) y Universidad de Granada.")
      ),

      h2("Como citar"),
      div(class = "definition-card",
        p(style = "font-size:0.9em;",
          "Si utilizas esta aplicacion en una publicacion, por favor citala como:"),
        p(style = "font-size:0.85em; background:#eaf2f8; padding:12px; border-radius:6px; font-style:italic;",
          "Luque-Fernandez MA, Masso Guijarro P, Rivas Gervilla G, Nikšić M, Rivera Izquierdo M, ",
          "Montero Alonso MA, Melchor Rodriguez JM. ",
          "RENTASALUD: A Web-Based Interactive Atlas of Social Inequalities and Life Expectancy ",
          "in Andalusia (Southern Spain). University of Granada; 2025. DOI: 10.5281/zenodo.21237758"),
        p(style = "margin-top:10px;",
          tags$img(src = "https://zenodo.org/badge/DOI/10.5281/zenodo.21237758.svg",
                   height = "20", style = "vertical-align:middle;"),
          HTML("&nbsp;"),
          tags$a(href = "https://doi.org/10.5281/zenodo.21237758",
                 target = "_blank", "https://doi.org/10.5281/zenodo.21237758"))
      ),

      h2("Autoria y Financiacion"),
      div(class = "definition-card",
        p(strong("Autores:"), " Gustavo Rivas Gervilla, Paloma Masso Guijarro, Maja Nikšić, Mario Rivera Izquierdo, Miguel Angel Montero Alonso, Juan Manuel Melchor Rodriguez y Miguel Angel Luque-Fernandez.", tags$a(href="https://migariane.github.io", target="_blank", "migariane.github.io")),
        hr(),
        div(style="margin-bottom: 15px;", tags$img(src="logo_ugr.png", height="60px")),
        p(strong("Agradecimientos / Financiacion:"), "Plan Propio de Investigacion y Transferencia de la Universidad de Granada. 2025. Programa 21. Programa de estimulacion a la investigacion.")
      )
    )
  )
)

# ── SERVER ──
server <- function(input, output, session) {

  # Diccionario de nombres para indicadores de series temporales
  ts_ind_names <- c(
    "Renta_Mediana_UC" = "Renta Mediana",
    "brecha_p90p10" = "Brecha P90/P10",
    "brecha_q1_q5" = "Brecha Q1 vs Q5",
    "q1_renta" = "Renta media Q1",
    "q5_renta" = "Renta media Q5",
    "edad_media" = "Edad Media",
    "pob" = "Poblacion Total",
    "menor_18" = "% Menores 18",
    "mayor_65" = "% Mayores 65",
    "tam_hogar" = "Tamano Hogar",
    "hogares_uni" = "% Hogares Unip.",
    "pob_esp" = "% Poblacion Espanola",
    "pob_extranjera" = "% Poblacion Extranjera",
    "EV_Hombres" = "EV Hombres",
    "EV_Mujeres" = "EV Mujeres",
    "EV_Media" = "EV Media"
  )

  # Debounce slider to avoid excessive reactivity
  year_debounced <- reactive(input$year) %>% debounce(500)

  # Cache year-filtered data once (biggest dataset)
  datos_por_anio <- reactive({
    req(year_debounced())
    datos %>% filter(anio == year_debounced())
  })

  # Map loading with optimized filtering
  mapa_shp <- reactive({
    req(input$prov, year_debounced())
    archivo <- paste0("SHP_opt/seccionado_", year_debounced(), ".rds")

    # Try multiple paths: current dir, app dir, and deployed dir
    paths_to_try <- c(
      archivo,
      paste0("app/RENTA/", archivo),
      paste0("/srv/shiny-server/RENTA/", archivo)
    )

    file_path <- NULL
    for (p in paths_to_try) {
      if (file.exists(p)) {
        file_path <- p
        break
      }
    }

    if (is.null(file_path)) return(NULL)

    tryCatch({
      m <- readRDS(file_path)
      if (input$prov == "Toda Andalucia") m
      else {
        cod <- provincia_codes %>% filter(Provincia == input$prov) %>% pull(codigo)
        m %>% filter(CPRO == cod)
      }
    }, error = function(e) NULL)
  })

  mapa_final <- reactive({
    req(mapa_shp())
    left_join(mapa_shp(), datos_por_anio(), by = c("CUSEC" = "id"))
  })

  datos_filtrados <- reactive({
    req(input$prov, year_debounced())
    df <- datos_por_anio()
    if (input$prov == "Toda Andalucia") df
    else df %>% filter(Provincia == input$prov)
  })

  # Value boxes
  output$total_pob <- renderText({
    df <- datos_filtrados()
    if (nrow(df) == 0) return("N/A")
    format(sum(df$pob, na.rm = TRUE), big.mark = ".", decimal.mark = ",")
  })

  output$renta_media <- renderText({
    df <- datos_filtrados()
    media <- mean(df$Renta_Mediana_UC, na.rm = TRUE)
    if (is.na(media)) return("—")
    paste0(format(round(media), big.mark = ".", decimal.mark = ","), " €")
  })

  output$edad_prom <- renderText({
    df <- datos_filtrados()
    edad <- mean(df$edad_media, na.rm = TRUE)
    if (is.na(edad)) return("—")
    paste0(round(edad, 1), " anos")
  })

  output$ev_prom <- renderText({
    df <- datos_filtrados()
    ev <- mean(df$EV_Media, na.rm = TRUE)
    if (is.na(ev)) return("—")
    paste0(round(ev, 1), " anos")
  })

  output$brecha <- renderText({
    df <- datos_filtrados()
    if (nrow(df) < 10) return("—")
    q1 <- quantile(df$Renta_Mediana_UC, 0.1, na.rm = TRUE)
    q9 <- quantile(df$Renta_Mediana_UC, 0.9, na.rm = TRUE)
    if (is.na(q1) || q1 == 0) return("—")
    paste0(round(q9 / q1, 1), "x")
  })

  # ── Series Temporales: datos agregados por provincia ──
  ts_data <- reactive({
    req(input$ts_prov)
    df <- if (input$ts_prov == "Toda Andalucia") datos else datos %>% filter(Provincia == input$ts_prov)

    # Vectorized aggregation (faster than lapply loop)
    df %>%
      group_by(anio) %>%
      summarise(
        Renta_Mediana_UC = mean(Renta_Mediana_UC, na.rm = TRUE),
        edad_media = mean(edad_media, na.rm = TRUE),
        menor_18 = mean(menor_18, na.rm = TRUE),
        mayor_65 = mean(mayor_65, na.rm = TRUE),
        tam_hogar = mean(tam_hogar, na.rm = TRUE),
        hogares_uni = mean(hogares_uni, na.rm = TRUE),
        pob_esp = mean(pob_esp, na.rm = TRUE),
        pob_extranjera = mean(pob_extranjera, na.rm = TRUE),
        EV_Hombres = mean(EV_Hombres, na.rm = TRUE),
        EV_Mujeres = mean(EV_Mujeres, na.rm = TRUE),
        EV_Media = mean(EV_Media, na.rm = TRUE),
        brecha_p90p10 = {
          q1 <- quantile(Renta_Mediana_UC, 0.1, na.rm = TRUE)
          q9 <- quantile(Renta_Mediana_UC, 0.9, na.rm = TRUE)
          if (is.na(q1) || q1 == 0) NA_real_ else round(q9 / q1, 2)
        },
        q1_renta = mean(Renta_Mediana_UC[ntile(Renta_Mediana_UC, 5) == 1], na.rm = TRUE),
        q5_renta = mean(Renta_Mediana_UC[ntile(Renta_Mediana_UC, 5) == 5], na.rm = TRUE),
        .groups = "drop"
      ) %>%
      mutate(brecha_q1_q5 = round(q5_renta / q1_renta, 2))
  })

  # ── Series Temporales: titulo ──
  output$ts_title <- renderText({
    ind_name <- ts_ind_names[input$ts_ind]
    if (is.na(ind_name)) ind_name <- input$ts_ind
    paste0(input$ts_prov, ": ", ind_name)
  })

  # ── Series Temporales: grafico de evolucion ──
  output$ts_plot <- renderPlotly({
    req(ts_data(), input$ts_ind)
    df <- ts_data()
    val <- df[[input$ts_ind]]
    ind_name <- ts_ind_names[input$ts_ind]
    if (is.na(ind_name)) ind_name <- input$ts_ind

    if (all(is.na(val))) {
      return(plot_ly() %>% layout(title = "Sin datos disponibles"))
    }

    hover_text <- sapply(seq_len(nrow(df)), function(i) {
      v <- df[[input$ts_ind]][i]
      if (is.na(v)) return(paste0(df$anio[i], ": Sin datos"))
      paste0(df$anio[i], ": ", format_value(v, input$ts_ind))
    })

    # Formato del eje Y segun el indicador
    y_tickformat <- switch(input$ts_ind,
      "Renta_Mediana_UC" = ".,0f",
      "q1_renta" = ".,0f",
      "q5_renta" = ".,0f",
      ".1f"
    )

    plot_ly(df,
      x = ~anio, y = ~val,
      type = "scatter", mode = "lines+markers",
      line = list(color = "#1a5276", width = 3),
      marker = list(color = "#1a5276", size = 10,
                    line = list(color = "#ffffff", width = 2)),
      text = hover_text,
      hovertemplate = "%{text}<extra></extra>",
      showlegend = FALSE
    ) %>%
      layout(
        xaxis = list(title = "Ano", dtick = 1, gridcolor = "#e8e8e8"),
        yaxis = list(title = ind_name, gridcolor = "#e8e8e8", tickformat = y_tickformat),
        plot_bgcolor = "rgba(0,0,0,0)",
        paper_bgcolor = "rgba(0,0,0,0)",
        margin = list(l = 60, r = 20, t = 10, b = 50),
        hovermode = "x"
      )
  })

  # ── Series Temporales: estadisticos ──
  output$ts_stats <- renderText({
    req(ts_data(), input$ts_ind)
    df <- ts_data()
    val <- df[[input$ts_ind]]
    val <- val[!is.na(val)]

    if (length(val) == 0) return("Sin datos disponibles")
    if (length(val) < 2) {
      return(paste0("Valor (", df$anio[1], "): ", format_value(val[1], input$ts_ind)))
    }

    cambio <- val[length(val)] - val[1]
    cambio_pct <- round(cambio / val[1] * 100, 1)

    paste0(
      "Media: ", format_value(mean(val), input$ts_ind), "\n",
      "Min: ", format_value(min(val), input$ts_ind), " (", df$anio[which.min(val)], ")\n",
      "Max: ", format_value(max(val), input$ts_ind), " (", df$anio[which.max(val)], ")\n",
      "Cambio ", df$anio[1], "–", df$anio[length(val)], ": ",
      ifelse(cambio >= 0, "+", ""), format_value(abs(cambio), input$ts_ind),
      " (", ifelse(cambio_pct >= 0, "+", ""), cambio_pct, "%)"
    )
  })

  # ── Renta vs EV scatter plot (con recta de regresion) ──
  output$renta_ev_scatter <- renderPlotly({
    df <- renta_provincia
    prov_sel <- input$prov_rel

    # Regresion: todos (10 provincias)
    lm_all <- lm(EV_Media ~ Renta_Media, data = df)
    r2_all <- summary(lm_all)$r.squared
    coefs_all <- coef(lm_all)

    # Regresion: solo Andalucia (8 provincias, sin Ceuta ni Melilla)
    df_and <- renta_provincia_and
    lm_and <- lm(EV_Media ~ Renta_Media, data = df_and)
    r2_and <- summary(lm_and)$r.squared
    coefs_and <- coef(lm_and)

    # Lineas de regresion
    x_all <- seq(min(df$Renta_Media, na.rm = TRUE),
                 max(df$Renta_Media, na.rm = TRUE), length.out = 100)
    y_all <- coefs_all[1] + coefs_all[2] * x_all
    y_and <- coefs_and[1] + coefs_and[2] * x_all

    # Colores: resaltar provincia seleccionada
    df$color <- ifelse(df$Provincia == prov_sel, "#e74c3c", "#1a5276")
    df$size <- ifelse(df$Provincia == prov_sel, 20, 14)
    df$alpha <- ifelse(df$Provincia == prov_sel, 1, 0.7)

    p <- plot_ly() %>%
      add_trace(
        x = ~x_all, y = ~y_all,
        type = "scatter", mode = "lines",
        line = list(color = "rgba(231, 76, 60, 0.4)", width = 2, dash = "dash"),
        name = paste0("10 prov. (R² = ", round(r2_all, 3), ")"),
        hovertemplate = "10 provincias<extra></extra>"
      ) %>%
      add_trace(
        x = ~x_all, y = ~y_and,
        type = "scatter", mode = "lines",
        line = list(color = "rgba(26, 82, 118, 0.6)", width = 2, dash = "solid"),
        name = paste0("8 prov. Andalucia (R² = ", round(r2_and, 3), ")"),
        hovertemplate = "8 provincias (sin Ceuta/Melilla)<extra></extra>"
      ) %>%
      add_trace(
        data = df,
        x = ~Renta_Media, y = ~EV_Media,
        type = "scatter", mode = "markers+text",
        text = ~Provincia,
        textposition = "top center",
        textfont = list(size = 10, color = ~color),
        marker = list(
          size = ~size,
          color = ~color,
          opacity = ~alpha,
          line = list(color = "#ffffff", width = 2)
        ),
        hovertemplate = paste0(
          "<b>%{text}</b><br>",
          "Renta media: %{x:,.0f} €<br>",
          "EV media: %{y:.1f} anos<extra></extra>"
        ),
        showlegend = FALSE
      ) %>%
      layout(
        xaxis = list(title = "Renta mediana (€)", gridcolor = "#e8e8e8"),
        yaxis = list(title = "Esperanza de vida (anos)", gridcolor = "#e8e8e8"),
        legend = list(orientation = "h", y = -0.3, x = 0.05,
                      font = list(size = 10)),
        plot_bgcolor = "rgba(0,0,0,0)",
        paper_bgcolor = "rgba(0,0,0,0)",
        margin = list(l = 50, r = 20, t = 10, b = 70),
        hovermode = "closest"
      )
    p
  })

  # ── EV por provincia y sexo (barras agrupadas) ──
  output$ev_provincia_sexo_bars <- renderPlotly({
    df <- datos %>%
      filter(anio == 2022) %>%
      select(Provincia, EV_Hombres, EV_Mujeres) %>%
      distinct() %>%
      tidyr::pivot_longer(cols = c(EV_Hombres, EV_Mujeres),
                           names_to = "Sexo", values_to = "EV") %>%
      mutate(Sexo = recode(Sexo,
                           EV_Hombres = "Hombres",
                           EV_Mujeres = "Mujeres"))

    plot_ly(df,
      x = ~Provincia, y = ~EV, color = ~Sexo,
      type = "bar",
      colors = c(Hombres = "#1a5276", Mujeres = "#e74c3c"),
      barmode = "group",
      hovertemplate = paste0(
        "<b>%{x}</b><br>",
        "%{meta}: %{y:.1f} anos<extra></extra>"
      )
    ) %>%
      layout(
        xaxis = list(title = "", tickangle = -30, gridcolor = "#e8e8e8"),
        yaxis = list(title = "Esperanza de vida (anos)", gridcolor = "#e8e8e8"),
        legend = list(orientation = "h", y = -0.25, x = 0.3),
        plot_bgcolor = "rgba(0,0,0,0)",
        paper_bgcolor = "rgba(0,0,0,0)",
        margin = list(l = 50, r = 20, t = 10, b = 80)
      )
  })

  # ── Coeficiente de correlacion ──
  output$correlacion_text <- renderText({
    r_all  <- round(corr_all$estimate, 4)
    p_all  <- round(corr_all$p.value, 4)
    r_and  <- round(corr_and$estimate, 4)
    p_and  <- round(corr_and$p.value, 4)
    paste0(
      "10 provincias (incl. Ceuta y Melilla):\n",
      "  r = ", r_all, "  R² = ", round(r_all^2, 4),
      "  P = ", p_all, "\n",
      "  → correlacion ",
      ifelse(abs(r_all) > 0.8, "muy fuerte",
             ifelse(abs(r_all) > 0.6, "fuerte",
                    ifelse(abs(r_all) > 0.4, "moderada",
                           ifelse(abs(r_all) > 0.2, "debil", "muy debil")))),
      "\n\n",
      "8 provincias andaluzas (sin Ceuta ni Melilla):\n",
      "  r = ", r_and, "  R² = ", round(r_and^2, 4),
      "  P = ", p_and, "\n",
      "  → correlacion ",
      ifelse(abs(r_and) > 0.8, "muy fuerte",
             ifelse(abs(r_and) > 0.6, "fuerte",
                    ifelse(abs(r_and) > 0.4, "moderada",
                           ifelse(abs(r_and) > 0.2, "debil", "muy debil")))),
      "\n\nCeuta y Melilla son outliers de renta (economia fronteriza)\nque atenuan la asociacion renta–EV."
    )
  })

  # ── Causas Mortalidad: EV observada ──
  output$ev_observada_valor <- renderText({
    df <- if (input$causa_sexo == "Hombres") tabla_vida_hombres else tabla_vida_mujeres
    paste0(df$esperanza_vida[1], " anos")
  })
  output$ev_observada_sexo <- renderText({
    paste0("EV al nacer, ", input$causa_sexo)
  })

  # ── Causas Mortalidad: Ganancia por causa (barras) ──
  output$causas_ganancia_plot <- renderPlotly({
    df <- ganancia_causas %>% filter(sexo == input$causa_sexo) %>% arrange(desc(ganancia_anos))
    df$causa <- factor(df$causa, levels = df$causa[order(df$ganancia_anos)])

    plot_ly(df,
      x = ~ganancia_anos,
      y = ~causa,
      type = "bar",
      orientation = "h",
      marker = list(
        color = ~colores_causas[causa],
        line = list(color = "#ffffff", width = 1)
      ),
      hovertemplate = paste0(
        "<b>%{y}</b><br>",
        "Ganancia: %{x:.2f} anos<br>",
        "EV sin causa: %{customdata:.1f} anos<extra></extra>"
      ),
      customdata = ~esperanza_vida_sin_causa
    ) %>%
      layout(
        xaxis = list(title = "Anos ganados", gridcolor = "#e8e8e8"),
        yaxis = list(title = "", automargin = TRUE),
        plot_bgcolor = "rgba(0,0,0,0)",
        paper_bgcolor = "rgba(0,0,0,0)",
        margin = list(l = 200, r = 20, t = 10, b = 50)
      )
  })

  # ── Causas Mortalidad: Tabla de ganancias ──
  output$causas_tabla <- DT::renderDataTable({
    df <- ganancia_causas %>% filter(sexo == input$causa_sexo) %>%
      arrange(desc(ganancia_anos)) %>%
      select(Causa = causa,
             `EV observada` = esperanza_vida_observada,
             `EV sin causa` = esperanza_vida_sin_causa,
             `Ganancia (anos)` = ganancia_anos)
    DT::datatable(df, rownames = FALSE,
      options = list(pageLength = 10, dom = "t",
                     columnDefs = list(
                       list(className = "dt-right", targets = 1:3)
                     )),
      class = "cell-border stripe hover"
    ) %>%
      DT::formatRound(columns = 2:3, digits = 2) %>%
      DT::formatRound(columns = 4, digits = 2)
  })

  # ── Causas Mortalidad: EV por banda de edad ──
  output$causas_ev_bandas <- renderPlotly({
    df <- if (input$causa_sexo == "Hombres") tabla_vida_hombres else tabla_vida_mujeres

    # Forzar orden correcto de bandas de edad (evitar orden alfabetico)
    orden_bandas <- c("0-4", "5-9", "10-14", "15-19", "20-24", "25-29", "30-34",
                      "35-39", "40-44", "45-49", "50-54", "55-59", "60-64",
                      "65-69", "70-74", "75-79", "80-84", "85-89", "90+")
    df$banda <- factor(df$banda, levels = orden_bandas, ordered = TRUE)

    # Causa con mayor ganancia para mostrar la linea "sin causa"
    causa_top <- ganancia_causas %>%
      filter(sexo == input$causa_sexo) %>%
      slice_max(ganancia_anos, n = 1) %>%
      pull(causa)

    plot_ly() %>%
      add_trace(
        data = df,
        x = ~banda, y = ~esperanza_vida,
        type = "scatter", mode = "lines+markers",
        name = "EV observada",
        line = list(color = "#1a5276", width = 3),
        marker = list(color = "#1a5276", size = 8),
        hovertemplate = paste0(
          "Banda: %{x}<br>",
          "EV observada: %{y:.1f} anos<extra></extra>"
        )
      ) %>%
      add_trace(
        data = df,
        x = ~banda, y = ~esperanza_vida_sin_causa,
        type = "scatter", mode = "lines+markers",
        name = paste0("Sin: ", causa_top),
        line = list(color = "#e74c3c", width = 3, dash = "dash"),
        marker = list(color = "#e74c3c", size = 8),
        hovertemplate = paste0(
          "Banda: %{x}<br>",
          "EV sin ", causa_top, ": %{y:.1f} anos<extra></extra>"
        )
      ) %>%
      layout(
        xaxis = list(title = "Banda de edad", tickangle = -45, gridcolor = "#e8e8e8",
                     categoryorder = "array", categoryarray = orden_bandas),
        yaxis = list(title = "Esperanza de vida (anos)", gridcolor = "#e8e8e8"),
        legend = list(orientation = "h", y = -0.3, x = 0.1),
        plot_bgcolor = "rgba(0,0,0,0)",
        paper_bgcolor = "rgba(0,0,0,0)",
        margin = list(l = 50, r = 20, t = 10, b = 100)
      )
  })

  # Narrative
  output$narrativa <- renderText({
    generate_narrative(datos_filtrados(), input$prov, input$year, datos)
  })

  output$map_title <- renderText({
    req(input$prov, input$year)
    ind_name <- names(indicadores_completos)[indicadores_completos == input$ind]
    paste0(input$prov, ": ", ind_name, " (", input$year, ")")
  })

  # Map
  output$map <- renderLeaflet({
    if (is.null(mapa_final()) || nrow(mapa_final()) == 0) {
      leaflet() %>%
        addProviderTiles(providers$CartoDB.Positron) %>%
        addControl(
          html = "<div style='background:white;padding:20px;border-radius:8px;text-align:center;'>
                   <strong style='color:#c0392b;'>Mapa no disponible</strong><br/>
                   <span style='font-size:0.9em;'>Los datos geograficos no se encuentran cargados.<br/>
                   Por favor recarga la pagina.</span></div>",
          position = "center"
        )
    } else {
      req(input$ind)
      res <- mapa_final()
      val <- res[[input$ind]]

      paleta <- get_palette(input$ind)
      rev <- input$ind %in% c("mayor_65", "edad_media")

      pal <- colorBin(paleta, domain = val, bins = 7, na.color = "#e0e0e0", reverse = rev)
      ind_name <- names(indicadores_completos)[indicadores_completos == input$ind]
      etiquetas <- build_tooltip(res, val, ind_name, input$ind)

      leaflet(res) %>%
        addProviderTiles(providers$CartoDB.PositronNoLabels) %>%
        addProviderTiles(providers$CartoDB.PositronOnlyLabels,
                         options = providerTileOptions(zIndex = 1000)) %>%
        addPolygons(
          fillColor = ~pal(val), color = "#ffffff", weight = 0.5,
          fillOpacity = 0.85, opacity = 1, label = etiquetas,
          labelOptions = labelOptions(
            style = list("padding" = "8px 12px", "background-color" = "rgba(255,255,255,0.96)",
                         "border" = "1px solid #ccc", "border-radius" = "8px",
                         "box-shadow" = "0 3px 10px rgba(0,0,0,0.15)"),
            textsize = "13px", direction = "auto"
          ),
          highlightOptions = highlightOptions(weight = 3, color = "#e67e22",
                                              fillOpacity = 0.95, bringToFront = TRUE)
        ) %>%
        addLegend(
          pal = pal, values = val, position = "bottomright", na.label = "Sin datos",
          title = HTML(paste0("<strong>", ind_name, "</strong>")),
          opacity = 1, labFormat = labelFormat(digits = 0, big.mark = ".", between = " – ")
        )
    }
  })
}

shinyApp(ui, server)
