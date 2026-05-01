############# PROYECTO
library("Robyn")
data(package = "Robyn")
?df_curve_reach_freq

data("dt_simulated_weekly")

# Exploracion de los datos
colnames(dt_simulated_weekly) 
colnames(dt_prophet_holidays)


# Valores nulos
nrow(dt_simulated_weekly)
nrow(dt_prophet_holidays)

# Rango de fechas$
range(dt_simulated_weekly$DATE)

# Valores nulos
sum(is.na(dt_simulated_weekly))
sum(is.na(dt_prophet_holidays))


# CARGAR MODELO

robyn_inputs <- robyn_inputs(
  dt_input = dt_simulated_weekly,
  dt_holidays  = dt_prophet_holidays,
  date_var = "DATE",
  dep_var = "revenue",
  dep_var_type = "conversion",
  prophet_vars = c("season", "holiday","trend"),
  prophet_country =  "US",
  context_vars = c("competitor_sales_B", "events"),
  paid_media_spends = c("tv_S", "ooh_S", "print_S","facebook_S", "search_S"),
  paid_media_vars = c("tv_S", "ooh_S", "print_S","facebook_S", "search_S"),
  window_start = "2015-11-23", 
  window_end = "2019-11-11", 
  adstock = "weibull"
)


hyperparameters <- list(
  facebook_S_alphas = c(0.5, 3),
  facebook_S_gammas = c(0.3, 1),
  facebook_S_shapes = c(2, 8),
  facebook_S_scales = c(0.1, 0.4),
  ooh_S_alphas      = c(0.5, 3),
  ooh_S_gammas      = c(0.3, 1),
  ooh_S_shapes      = c(0.1, 1),
  ooh_S_scales      = c(0.3, 0.8),
  print_S_alphas    = c(0.5, 3),
  print_S_gammas    = c(0.3, 1),
  print_S_shapes    = c(0.5, 3),
  print_S_scales    = c(0.1, 0.5),
  search_S_alphas   = c(0.5, 3),
  search_S_gammas   = c(0.3, 1),
  search_S_shapes   = c(3, 10),
  search_S_scales   = c(0.0001, 0.2),
  tv_S_alphas       = c(0.5, 3),
  tv_S_gammas       = c(0.3, 1),
  tv_S_shapes       = c(0.1, 1),
  tv_S_scales       = c(0.3, 0.9),
  train_size        = c(0.5, 0.8)
)

robyn_inputs <- robyn_inputs(
  InputCollect    = robyn_inputs,
  hyperparameters = hyperparameters
)

# PASO 3 — Run
OutputModels <- robyn_run(
  InputCollect       = robyn_inputs,
  cores              = 2,
  iterations         = 2000,
  trials             = 5,
  ts_validation      = TRUE,
  add_penalty_factor = FALSE
)

# PASO 4 — Outputs
OutputCollect <- robyn_outputs(
  InputCollect  = robyn_inputs,
  OutputModels  = OutputModels,
  pareto_fronts = "auto",
  csv_out       = "pareto",
  clusters      = TRUE,
  export        = TRUE,
  plot_folder   = "C:/Users/Jhoan meza/Documents/Proyecto_MMM",
  plot_pareto   = TRUE
)

robyn_inputs <- robyn_inputs(
  InputCollect    = robyn_inputs,
  hyperparameters = hyperparameters
)

OutputModels <- robyn_run(
  InputCollect = robyn_inputs,
  cores = 2,
  iterations =  2000,
  trials = 3,
  ts_validation = TRUE, 
  add_penalty_factor = FALSE
)


OutputCollect <- robyn_outputs(
  InputCollect = robyn_inputs,
  OutputModels = OutputModels,
  pareto_fronts = "auto",
  cvs_out =  "pareto",
  clusters = TRUE,
  export = TRUE,
  plot_pareto = TRUE,
  plot_folder = "~/Desktop/RobynOutput2",
)



robyn_onepagers(
  InputCollect  = robyn_inputs,
  OutputCollect = OutputCollect,
  export        = TRUE,
  plot_folder   = "C:/Users/Jhoan meza/Documents/Robyn_202604300936_init"
)
