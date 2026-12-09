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

p <- 100
ps_list <- c(1,3,5,10,15,20,25,30,35,40,50,60,80,100)

MSE_dla_ps <- c()
bias_dla_ps <- c()
R2_dla_ps <- c()
TPR_dla_ps <- c()
FPR_dla_ps <- c()

for (ps in ps_list) {
  print(ps)
  
  metryki_df <- simulation.function(M, seed=2000, scenario="B", 
                                    n_train, n_test, p, ps)
  
  MSE_dla_ps <- cbind(MSE_dla_ps, metryki_df[,1])
  bias_dla_ps <- cbind(bias_dla_ps, metryki_df[,2])
  R2_dla_ps <- cbind(R2_dla_ps, metryki_df[,3])
  TPR_dla_ps <- cbind(TPR_dla_ps, metryki_df[,4])
  FPR_dla_ps <- cbind(FPR_dla_ps, metryki_df[,5])
  
}

MSE_dla_ps <- rbind(ps_list, MSE_dla_ps)
bias_dla_ps <- rbind(ps_list, bias_dla_ps)
R2_dla_ps <- rbind(ps_list, R2_dla_ps)
TPR_dla_ps <- rbind(ps_list, TPR_dla_ps)
FPR_dla_ps <- rbind(ps_list, FPR_dla_ps)

## ----------------------------------------------------
## ZAPIS WYNIKÓW SYMULACJI

Eksp.B_wyniki <- list(
  M = M,
  n_train = n_train,
  n_test = n_test,
  p = p,
  ps_list = ps_list,
  MSE = MSE_dla_ps,
  Bias = bias_dla_ps,
  R2 = R2_dla_ps,
  TPR = TPR_dla_ps,
  FPR = FPR_dla_ps
)

saveRDS(Eksp.B_wyniki, 
        file = file.path("simulation_results", "eksperyment_B_wyniki.rds"))

## ----------------------------------------------------
## WYŁĄCZENIE TRYBU RÓWNOLEGŁYCH OBLICZEŃ

plan(sequential)