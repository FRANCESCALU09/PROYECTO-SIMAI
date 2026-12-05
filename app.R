library(shiny)
library(ggplot2)

# --- 1. DATOS INICIALES (5 PACIENTES CON DIAGNÓSTICO Y RECOMENDACIÓN COINCIDENTES) ---
datos_iniciales <- data.frame(
  DNI = c("74829102", "75930281", "71293847", "78294012", "73456189"),
  Paciente = c(
    "Mateo Quispe Ramos",
    "Lucía Fernández Vega",
    "Carlos Mendoza Ruiz",
    "Ana Gómez Flores",
    "Valeria Torres Campos"
  ),
  Edad_Meses = c(11, 8, 18, 14, 24),
  Hemoglobina = c(9.2, 6.8, 11.5, 10.1, 12.2),
  Fecha = as.Date(c("2026-10-12", "2026-10-15", "2026-10-18", "2026-10-20", "2026-10-22")),
  stringsAsFactors = FALSE
)

clasificar_oms <- function(hb) {
  ifelse(hb < 7.0,  "Anemia Severa",
         ifelse(hb < 10.0, "Anemia Moderada",
                ifelse(hb < 11.0, "Anemia Leve", "Normal")))
}

accion_clinica <- function(estado) {
  ifelse(estado == "Anemia Severa",   "Derivación prioritaria a pediatría",
         ifelse(estado == "Anemia Moderada", "Tratamiento con sulfato ferroso y control",
                ifelse(estado == "Anemia Leve",     "Suplementación con hierro y guía nutricional",
                       "Control de rutina en 3 meses")))
}

datos_iniciales$Diagnostico <- clasificar_oms(datos_iniciales$Hemoglobina)
datos_iniciales$Recomendacion <- accion_clinica(datos_iniciales$Diagnostico)

# --- 2. INTERFAZ (UI) ---
ui <- fluidPage(
  tags$head(
    tags$style(HTML("
      body {
        background-color: #FBF9F8;
        color: #2F2A29;
        font-family: 'Segoe UI', Arial, sans-serif;
      }
      .top-header {
        background-color: #FFFFFF;
        border-bottom: 2px solid #F2DDD7;
        padding: 14px 24px;
        margin-bottom: 18px;
        display: flex;
        align-items: center;
        justify-content: space-between;
      }
      .brand-box {
        display: flex;
        align-items: center;
        gap: 14px;
      }
      .brand-title {
        font-size: 20px;
        font-weight: 700;
        color: #8A534C;
        margin: 0;
      }
      .brand-sub {
        font-size: 13px;
        color: #6E6260;
        margin: 0;
      }
      .card-box {
        background-color: #FFFFFF;
        border: 1px solid #EDE0DC;
        border-radius: 12px;
        padding: 18px 20px;
        margin-bottom: 16px;
      }
      .kpi-box {
        background-color: #FFFFFF;
        border: 1px solid #EDE0DC;
        border-left: 5px solid #D98A7E;
        border-radius: 10px;
        padding: 12px 16px;
        margin-bottom: 14px;
      }
      .kpi-label {
        font-size: 12px;
        color: #6E6260;
        font-weight: 600;
      }
      .kpi-num {
        font-size: 24px;
        font-weight: 700;
        color: #2F2A29;
      }
      .btn-enviar {
        background-color: #C97A6E;
        color: #FFFFFF;
        border: none;
        padding: 9px 18px;
        border-radius: 8px;
        font-weight: 600;
      }
      .btn-enviar:hover {
        background-color: #B06458;
        color: #FFFFFF;
      }
      .aviso-ok {
        margin-top: 12px;
        padding: 10px 14px;
        background-color: #EAF6F0;
        color: #256345;
        border-radius: 8px;
        font-weight: 500;
      }
      .aviso-err {
        margin-top: 12px;
        padding: 10px 14px;
        background-color: #FDECEA;
        color: #9B2C2C;
        border-radius: 8px;
        font-weight: 500;
      }
    "))
  ),
  
  # Encabezado con el logo
  div(
    class = "top-header",
    div(
      class = "brand-box",
      tags$img(
        src = "logo_simai.png",
        height = "52px",
        style = "border-radius: 50%; object-fit: cover;",
        onerror = "this.style.display='none'"
      ),
      div(
        p(class = "brand-title", "SIMAI — Sistema de Monitoreo de la Anemia Infantil"),
        p(class = "brand-sub", "Análisis y Diseño de Sistemas | Seguimiento de Hemoglobina (g/dL) y Umbral OMS")
      )
    )
  ),
  
  # Pestañas principales
  tabsetPanel(
    id = "pestanas",
    type = "pills",
    
    # Pestaña 1: Ingresar datos
    tabPanel(
      "1. Ingresar Datos",
      br(),
      fluidRow(
        column(
          6,
          div(
            class = "card-box",
            h4("Registro de Evaluación Infantil", style = "margin-top:0; font-weight:700; color:#8A534C;"),
            hr(),
            textInput("dni", "DNI del niño:", placeholder = "Ej. 70112233"),
            textInput("paciente", "Nombres y apellidos:", placeholder = "Ej. Sofía Paredes León"),
            fluidRow(
              column(6, numericInput("edad", "Edad (meses):", value = 12, min = 1, max = 59)),
              column(6, numericInput("hb", "Hemoglobina (g/dL):", value = 10.5, min = 2.0, max = 22.0, step = 0.1))
            ),
            dateInput("fecha", "Fecha de evaluación:", value = Sys.Date()),
            actionButton("agregar", "Registrar y Enviar", class = "btn-enviar"),
            uiOutput("mensaje_estado")
          )
        ),
        column(
          6,
          div(
            class = "card-box",
            h4("Criterios de Clasificación OMS", style = "margin-top:0; font-weight:700; color:#8A534C;"),
            hr(),
            p(tags$b("Normal:"), " >= 11.0 g/dL — Control de rutina en 3 meses"),
            p(tags$b("Anemia Leve:"), " 10.0 - 10.9 g/dL — Suplementación con hierro y guía nutricional"),
            p(tags$b("Anemia Moderada:"), " 7.0 - 9.9 g/dL — Tratamiento con sulfato ferroso y control"),
            p(tags$b("Anemia Severa:"), " < 7.0 g/dL — Derivación prioritaria a pediatría")
          )
        )
      )
    ),
    
    # Pestaña 2: Gráficos y KPIs
    tabPanel(
      "2. Gráficos y KPIs",
      br(),
      fluidRow(
        column(3, div(class = "kpi-box",
                      div(class = "kpi-label", "Total Evaluados"),
                      div(class = "kpi-num", textOutput("kpi_total", inline = TRUE)))),
        column(3, div(class = "kpi-box", style = "border-left-color:#88C9A1;",
                      div(class = "kpi-label", "Normal (>= 11.0)"),
                      div(class = "kpi-num", textOutput("kpi_normal", inline = TRUE)))),
        column(3, div(class = "kpi-box", style = "border-left-color:#F2C166;",
                      div(class = "kpi-label", "Leve / Moderada"),
                      div(class = "kpi-num", textOutput("kpi_leves_mod", inline = TRUE)))),
        column(3, div(class = "kpi-box", style = "border-left-color:#E58A8A;",
                      div(class = "kpi-label", "Anemia Severa"),
                      div(class = "kpi-num", textOutput("kpi_severa", inline = TRUE))))
      ),
      fluidRow(
        column(
          4,
          div(
            class = "card-box",
            h4("Filtros y Exportación", style = "margin-top:0; font-weight:700; color:#8A534C;"),
            hr(),
            selectInput("filtro_estado", "Filtrar por diagnóstico:",
                        choices = c("Todos", "Normal", "Anemia Leve", "Anemia Moderada", "Anemia Severa")),
            br(),
            downloadButton("descargar_csv", "Exportar CSV")
          )
        ),
        column(
          8,
          div(
            class = "card-box",
            plotOutput("grafico_hb", height = "380px")
          )
        )
      )
    ),
    
    # Pestaña 3: Tabla de registros
    tabPanel(
      "3. Registro y Conducta Clínica",
      br(),
      div(
        class = "card-box",
        h4("Consolidado de Pacientes Evaluados", style = "margin-top:0; font-weight:700; color:#8A534C;"),
        hr(),
        tableOutput("tabla_pacientes")
      )
    )
  )
)

# --- 3. SERVIDOR ---
server <- function(input, output, session) {
  rv <- reactiveValues(
    data = datos_iniciales,
    estado = NULL
  )
  
  observeEvent(input$agregar, {
    dni_val <- trimws(input$dni)
    nom_val <- trimws(input$paciente)
    hb_val <- suppressWarnings(as.numeric(input$hb))
    
    if (nchar(dni_val) == 0 || nchar(nom_val) == 0 || is.na(hb_val)) {
      rv$estado <- div(class = "aviso-err", "Por favor ingrese DNI, nombres completos y nivel de hemoglobina.")
      return()
    }
    if (hb_val < 2.0 || hb_val > 22.0) {
      rv$estado <- div(class = "aviso-err", "El valor de hemoglobina debe estar entre 2.0 y 22.0 g/dL.")
      return()
    }
    
    hb_redondeada <- round(hb_val, 1)
    diag_val <- clasificar_oms(hb_redondeada)
    nueva_fila <- data.frame(
      DNI = dni_val,
      Paciente = nom_val,
      Edad_Meses = as.integer(input$edad),
      Hemoglobina = hb_redondeada,
      Fecha = as.Date(input$fecha),
      Diagnostico = diag_val,
      Recomendacion = accion_clinica(diag_val),
      stringsAsFactors = FALSE
    )
    
    rv$data <- rbind(rv$data, nueva_fila)
    rv$estado <- div(
      class = "aviso-ok",
      paste0("Registro guardado: ", nom_val, " (", hb_redondeada, " g/dL — ", diag_val, ").")
    )
    
    updateTextInput(session, "dni", value = "")
    updateTextInput(session, "paciente", value = "")
  })
  
  output$mensaje_estado <- renderUI({
    rv$estado
  })
  
  datos_filtrados <- reactive({
    df <- rv$data
    df$Diagnostico <- clasificar_oms(df$Hemoglobina)
    df$Recomendacion <- accion_clinica(df$Diagnostico)
    if (input$filtro_estado == "Todos") df
    else df[df$Diagnostico == input$filtro_estado, , drop = FALSE]
  })
  
  output$kpi_total <- renderText({ nrow(rv$data) })
  output$kpi_normal <- renderText({ sum(clasificar_oms(rv$data$Hemoglobina) == "Normal") })
  output$kpi_leves_mod <- renderText({
    sum(clasificar_oms(rv$data$Hemoglobina) %in% c("Anemia Leve", "Anemia Moderada"))
  })
  output$kpi_severa <- renderText({ sum(clasificar_oms(rv$data$Hemoglobina) == "Anemia Severa") })
  
  output$grafico_hb <- renderPlot({
    df <- datos_filtrados()
    validate(need(nrow(df) > 0, "No hay registros para el filtro seleccionado."))
    
    df$ColorPastel <- ifelse(df$Hemoglobina < 7.0,  "#F29B9B",
                             ifelse(df$Hemoglobina < 10.0, "#F6BE88",
                                    ifelse(df$Hemoglobina < 11.0, "#F9E08D", "#95D5B2")))
    
    max_y <- max(15, ceiling(max(df$Hemoglobina, na.rm = TRUE) + 1.5))
    
    ggplot(df, aes(x = reorder(Paciente, -Hemoglobina), y = Hemoglobina, fill = ColorPastel)) +
      geom_col(width = 0.55, color = "#6E6260", linewidth = 0.3) +
      geom_hline(yintercept = 11.0, linetype = "dashed", color = "#3B6998", linewidth = 1) +
      annotate("text", x = Inf, y = 11.4, label = "Umbral OMS (11.0 g/dL)",
               hjust = 1.05, vjust = 0, color = "#3B6998", fontface = "bold", size = 3.8) +
      scale_fill_identity() +
      scale_y_continuous(limits = c(0, max_y), breaks = seq(0, max_y, 2.5)) +
      labs(
        title = "Niveles de Hemoglobina por Paciente vs. Umbral OMS",
        x = NULL,
        y = "Hemoglobina (g/dL)"
      ) +
      theme_minimal(base_size = 12) +
      theme(
        plot.title = element_text(face = "bold", color = "#8A534C", size = 14, margin = margin(b = 12)),
        axis.text.x = element_text(angle = 20, hjust = 1, color = "#2F2A29", size = 10.5),
        axis.text.y = element_text(color = "#2F2A29"),
        panel.grid.minor = element_blank()
      )
  })
  
  output$tabla_pacientes <- renderTable({
    df <- datos_filtrados()
    df$Fecha <- as.character(df$Fecha)
    df
  }, striped = TRUE, hover = TRUE)
  
  output$descargar_csv <- downloadHandler(
    filename = function() { paste0("reporte_simai_", Sys.Date(), ".csv") },
    content = function(file) { write.csv(datos_filtrados(), file, row.names = FALSE) }
  )
}


# Iniciar aplicación SIMAI
shinyApp(ui = ui, server = server)


