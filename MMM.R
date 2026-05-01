# ══════════════════════════════════════════════
# ROBYN MMM - CÓDIGO COMPLETO DÍA 3
# NIQ Preparation - Jhoan Sebastian Meza
# ══════════════════════════════════════════════

# PASO 1 — Cargar librería
# Sin esto R no reconoce ninguna función de Robyn
library(Robyn)

# PASO 2 — Cargar datos
# dt_simulated_weekly: 208 semanas de ventas y spend FMCG
# dt_prophet_holidays: calendario de festivos para separar
#                      efecto de temporada del efecto de medios
data("dt_simulated_weekly")
data("dt_prophet_holidays")

# PASO 3 — Definir estructura del modelo
# robyn_inputs() es el arquitecto — no corre nada todavía,
# solo define qué variables entran y cómo
InputCollect <- robyn_inputs(
  dt_input          = dt_simulated_weekly,   # Tu dataset principal
  dt_holidays       = dt_prophet            _holidays,   # Calendario de festivos
  date_var          = "DATE",                # Columna de fecha
  dep_var           = "revenue",             # Variable a explicar
  dep_var_type      = "conversion",          # Tipo de variable dependiente
  
  # Prophet descompone las ventas en 3 componentes ANTES
  # de estimar el efecto de los medios:
  # trend   = crecimiento estructural a largo plazo
  # season  = patrones que se repiten cada año
  # holiday = picos por festivos (Navidad, Black Friday)
  # Sin esto el modelo le atribuiría a TV ventas que
  # en realidad fueron por temporada navideña
  prophet_vars      = c("trend", "season", "holiday"),
  prophet_country   = "US",                 # Calendario de festivos US
  
  # Variables de control — afectan ventas pero NO son medios
  # No tienen adstock ni saturación — entran linealmente
  context_vars      = c("competitor_sales_B", "events"),
  
  # Canales de medios con inversión en $
  # paid_media_spends: columnas de gasto — para calcular ROI
  # paid_media_vars:   columnas que entran al modelo
  # Son iguales porque usamos spend para todo
  paid_media_spends = c("tv_S", "ooh_S", "print_S",
                        "facebook_S", "search_S"),
  paid_media_vars   = c("tv_S", "ooh_S", "print_S",
                        "facebook_S", "search_S"),
  
  window_start      = "2015-11-23",          # Inicio del período
  window_end        = "2018-08-22",          # Fin del período
  
  # Tipo de función de decay para adstock
  # geometric = decay constante semana a semana (más simple)
  # weibull   = decay flexible (más preciso, más complejo)
  adstock           = "geometric"
)

# PASO 4 — Definir hiperparámetros
# Robyn no adivina los valores de adstock y saturación —
# tú defines los rangos y Nevergrad busca los mejores
# valores dentro de esos rangos

# Cada canal tiene 3 hiperparámetros:
# _thetas: decay del adstock (0=sin memoria, 1=memoria infinita)
# _alphas: forma de la curva S de saturación
# _gammas: punto donde empieza la saturación

hyperparameters <- list(
  # Facebook — canal digital, efecto corto
  facebook_S_alphas = c(0.5, 3),    # Forma de curva S
  facebook_S_gammas = c(0.3, 1),    # Punto de saturación
  facebook_S_thetas = c(0,   0.3),  # Decay bajo — digital
  
  # OOH (vallas) — algo de recordación visual
  ooh_S_alphas = c(0.5, 3),
  ooh_S_gammas = c(0.3, 1),
  ooh_S_thetas = c(0.1, 0.4),       # Decay medio-bajo
  
  # Print — similar a OOH
  print_S_alphas = c(0.5, 3),
  print_S_gammas = c(0.3, 1),
  print_S_thetas = c(0.1, 0.4),
  
  # Search — captura intención inmediata
  search_S_alphas = c(0.5, 3),
  search_S_gammas = c(0.3, 1),
  search_S_thetas = c(0,   0.2),    # Decay muy bajo — casi instantáneo
  
  # TV — memoria de marca larga
  tv_S_alphas = c(0.5, 3),
  tv_S_gammas = c(0.3, 1),
  tv_S_thetas = c(0.3, 0.8)         # Decay alto — efecto dura semanas
)

# Agregar hiperparámetros al InputCollect existente
InputCollect <- robyn_inputs(
  InputCollect    = InputCollect,
  hyperparameters = hyperparameters
)

# PASO 5 — Correr el modelo
# Aquí ocurre todo — Nevergrad prueba miles de combinaciones
# de hiperparámetros y construye el Pareto front

OutputModels <- robyn_run(
  InputCollect       = InputCollect,
  cores              = 2,      # Núcleos del procesador a usar
  # No uses más de la mitad de los que tienes
  iterations         = 2000,   # Combinaciones por trial
  trials             = 5,      # Repeticiones del proceso
  # Total: 2000 x 5 = 10,000 modelos
  ts_validation      = TRUE,   # Reserva últimas semanas para validar
  # fuera de muestra
  add_penalty_factor = FALSE   # Sin penalización adicional
  # Configuración estándar para empezar
)

OutputCollect <- robyn_outputs(
  InputCollect  = InputCollect,
  OutputModels  = OutputModels,
  pareto_fronts = "auto",
  csv_out       = "pareto",
  clusters      = TRUE,
  export        = TRUE,
  plot_folder   = robyn_object <- "~/Desktop/RobynOutput",
  plot_pareto   = TRUE
)





















#################### DIA 3 #####################33


library(Robyn)
data("dt_simulated_weekly")
data("dt_prophet_holidays")

InputCollect <- robyn_inputs(
  dt_input          = dt_simulated_weekly,
  dt_holidays       = dt_prophet_holidays,
  date_var          = "DATE",
  dep_var           = "revenue",
  dep_var_type      = "conversion",
  prophet_vars      = c("trend", "season", "holiday"),
  prophet_country   = "US",
  context_vars      = c("competitor_sales_B", "events"),
  paid_media_spends = c("tv_S", "ooh_S", "print_S",
                        "facebook_S", "search_S"),
  paid_media_vars   = c("tv_S", "ooh_S", "print_S",
                        "facebook_S", "search_S"),
  window_start      = "2015-11-23",
  window_end        = "2018-08-22",
  adstock           = "geometric"
)

hyperparameters <- list(
  facebook_S_alphas = c(0.5, 3),
  facebook_S_gammas = c(0.3, 1),
  facebook_S_thetas = c(0, 0.3),
  ooh_S_alphas      = c(0.5, 3),
  ooh_S_gammas      = c(0.3, 1),
  ooh_S_thetas      = c(0.1, 0.4),
  print_S_alphas    = c(0.5, 3),
  print_S_gammas    = c(0.3, 1),
  print_S_thetas    = c(0.1, 0.4),
  search_S_alphas   = c(0.5, 3),
  search_S_gammas   = c(0.3, 1),
  search_S_thetas   = c(0, 0.2),
  tv_S_alphas       = c(0.5, 3),
  tv_S_gammas       = c(0.3, 1),
  tv_S_thetas       = c(0.3, 0.8)
)

InputCollect <- robyn_inputs(
  InputCollect    = InputCollect,
  hyperparameters = hyperparameters
)

OutputModels <- robyn_run(
  InputCollect       = InputCollect,
  cores              = 2,
  iterations         = 2000,
  trials             = 5,
  ts_validation      = TRUE,
  add_penalty_factor = FALSE
)

OutputCollect <- robyn_outputs(
  InputCollect  = InputCollect,
  OutputModels  = OutputModels,
  pareto_fronts = "auto",
  clusters      = TRUE,
  export        = TRUE,
  plot_folder   = "~/Desktop/RobynOutput",
  plot_pareto   = TRUE
)


# Usar la carpeta que Robyn ya creó anteriormente
AllocatorCollect <- robyn_allocator(
  InputCollect  = InputCollect,
  OutputCollect = OutputCollect,
  select_model  = "2_994_1",
  scenario      = "max_response",
  total_budget  = NULL,
  date_range    = NULL,
  export        = TRUE,
  plot_folder   = "C:/Users/Jhoan meza/Documents/Robyn_202604291530_init"
)
