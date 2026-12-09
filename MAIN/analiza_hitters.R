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

## ZBIÓR - Hitters

Hitters_data <- read.csv(file = file.path("data", "Hitters.csv"))

X_Hitters_data <- as.matrix(Hitters_data[, -1])
Y_Hitters_data <- as.numeric(Hitters_data[, 1])

wyniki_hitters <- real.data.analizing.function(n_folds, X_Hitters_data, Y_Hitters_data, 
                                               metody_list, 2000, M)

## ----------------------------------------------------
## ZAPIS WYNIKÓW SYMULACJI

saveRDS(wyniki_hitters, 
        file = file.path("simulation_results", "wyniki_hitters.rds"))

## ----------------------------------------------------
## WYŁĄCZENIE TRYBU RÓWNOLEGŁYCH OBLICZEŃ
plan(sequential)