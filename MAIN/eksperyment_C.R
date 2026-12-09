## ----------------------------------------------------
## WCZYTANIE FUNKCJI
source("funkcje_eksperymenty.R")


## ----------------------------------------------------
## URUCHOMIENIE TRYBU RÓWNOLEGŁYCH OBLICZEŃ

n_cores <- max(1, parallel::detectCores() - 1)
plan(multisession, workers = n_cores)


## ----------------------------------------------------
## WYWOŁANIE SYMULACJI

M <- 500
n_train <- 200
n_test <- n_train

p <- 50
ps <- 20

# niemożliwe jest, że 50 zmiennych są ze sobą silnie ujemnie skorelowane
# dlatego skala siły korelacji [0,1]
rho_list <- c(0, 0.2, 0.4, 0.5, 0.6, 0.65, 0.7, 0.75, 0.8, 0.85, 0.9, 0.95, 0.99)

MSE_dla_rho <- c()
bias_dla_rho <- c()
R2_dla_rho <- c()
TPR_dla_rho <- c()
FPR_dla_rho <- c()


for (rho in rho_list) {
  print(rho)
  
  metryki_df <- simulation.function(M, seed=3000, scenario="C", 
                                    n_train, n_test, p, ps, rho)
  
  MSE_dla_rho <- cbind(MSE_dla_rho, metryki_df[,1])
  bias_dla_rho <- cbind(bias_dla_rho, metryki_df[,2])
  R2_dla_rho <- cbind(R2_dla_rho, metryki_df[,3])
  TPR_dla_rho <- cbind(TPR_dla_rho, metryki_df[,4])
  FPR_dla_rho <- cbind(FPR_dla_rho, metryki_df[,5])
  
}

MSE_dla_rho <- rbind(rho_list, MSE_dla_rho)
bias_dla_rho <- rbind(rho_list, bias_dla_rho)
R2_dla_rho <- rbind(rho_list, R2_dla_rho)
TPR_dla_rho <- rbind(rho_list, TPR_dla_rho)
FPR_dla_rho <- rbind(rho_list, FPR_dla_rho)


## ----------------------------------------------------
## ZAPIS WYNIKÓW SYMULACJI

Eksp.C_wyniki <- list(
  M = M,
  n_train = n_train,
  n_test = n_test,
  p = p,
  ps = ps,
  rho_list = rho_list,
  MSE = MSE_dla_rho,
  Bias = bias_dla_rho,
  R2 = R2_dla_rho,
  TPR = TPR_dla_rho,
  FPR = FPR_dla_rho
)

saveRDS(Eksp.C_wyniki, 
        file = file.path("simulation_results", "eksperyment_C_wyniki.rds"))

## ----------------------------------------------------
## WYŁĄCZENIE TRYBU RÓWNOLEGŁYCH OBLICZEŃ

plan(sequential)