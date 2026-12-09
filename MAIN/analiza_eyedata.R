## ----------------------------------------------------
## WCZYTANIE FUNKCJI
source("funkcje_real_data.R")


metody_list <- list(
  OLS   = OLS.beta,
  Lasso = Lasso.beta,
  Ridge = Ridge.beta,
  ElNet = ElNet.beta,
  SCAD  = SCAD.beta,
  MCP   = MCP.beta,
  DS    = DS.beta
)


## ----------------------------------------------------
## URUCHOMIENIE TRYBU RÓWNOLEGŁYCH OBLICZEŃ

n_cores <- max(1, parallel::detectCores() - 1)
plan(multisession, workers = n_cores)

## ----------------------------------------------------
## WYWOŁANIE SYMULACJI

M <- 1000
n_folds <- 5

## ZBIÓR - eyedata

eye_data <- read.csv(file = file.path("data", "eyedata.csv"))

X_eyedata <- as.matrix(eye_data[, -1])
Y_eyedata <- as.numeric(eye_data[, 1])

wyniki_eyedata <- real.data.analizing.function(n_folds, X_eyedata, Y_eyedata, 
                                               metody_list, 1000, M)

## ----------------------------------------------------
## ZAPIS WYNIKÓW SYMULACJI

saveRDS(wyniki_eyedata, 
        file = file.path("simulation_results", "wyniki_eyedata.rds"))

## ----------------------------------------------------
## WYŁĄCZENIE TRYBU RÓWNOLEGŁYCH OBLICZEŃ
plan(sequential)