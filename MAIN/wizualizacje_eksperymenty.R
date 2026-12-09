## ----------------------------------------------------
## GENERATOR WYKRESU
library(dplyr)
library(tidyr)
library(ggplot2)

wykres1.function <- function(moja_tab, eksp_name, x_lab, metryka_name) {
  
  df_long <- as.data.frame(t(moja_tab)) %>% 
    pivot_longer(
      cols = -1,
      names_to = "Metoda",
      values_to = "Wartosc"
    )

  colnames(df_long)[1] <- "Parametr_X"
  
  df_long <- df_long %>%
    mutate(
      Parametr_X = as.numeric(Parametr_X),
      Wartosc    = as.numeric(Wartosc)
    )
  
  wykres <- ggplot(df_long, aes(x = Parametr_X, y = Wartosc, color = Metoda, group = Metoda))
    
  if (tolower(metryka_name) == "bias") {
    wykres <- wykres +
      geom_hline(yintercept = 0, linetype = "dashed", color = "grey50", linewidth = 0.8)
  }
  
  wykres <- wykres +
  geom_line(linewidth = 1) +
    geom_point(size = 2.5) +
    labs(
      title = paste0("Eksperyment ",eksp_name),
      x = x_lab,
      y = metryka_name,
      color = "Metoda"
    ) +
    theme_bw(base_size = 12) +
    theme(
      legend.position = "bottom",
      panel.grid.minor = element_blank()
    )
  
  return(wykres)
}


## ----------------------------------------------------
## EKSPERYMENT A

eksp_A <- readRDS(file="simulation_results/eksperyment_A_wyniki.rds")
# 5min dla 100



w1A_MSE <- wykres1.function(eksp_A$MSE, "A", "ps", "MSE")
w1A_bias <- wykres1.function(eksp_A$Bias, "A", "ps", "Bias")
w1A_R2 <- wykres1.function(eksp_A$R2, "A", "ps", "R2")
w1A_TPR <- wykres1.function(eksp_A$TPR, "A", "ps", "TPR")
w1A_FPR <- wykres1.function(eksp_A$FPR, "A", "ps", "FPR")

ggsave(filename = "figures/eksperyment_A_wykres1_MSE.png", plot=w1A_MSE,
       width = 8, height = 5, units = "in", dpi = 300)
ggsave(filename = "figures/eksperyment_A_wykres1_Bias.png", plot=w1A_bias,
       width = 8, height = 5, units = "in", dpi = 300)
ggsave(filename = "figures/eksperyment_A_wykres1_R2.png", plot=w1A_R2,
       width = 8, height = 5, units = "in", dpi = 300)
ggsave(filename = "figures/eksperyment_A_wykres1_TPR.png", plot=w1A_TPR,
       width = 8, height = 5, units = "in", dpi = 300)
ggsave(filename = "figures/eksperyment_A_wykres1_FPR.png", plot=w1A_FPR,
       width = 8, height = 5, units = "in", dpi = 300)

## ----------------------------------------------------
## EKSPERYMENT B

eksp_B <- readRDS(file="simulation_results/eksperyment_B_wyniki.rds")
# 8min dla 100


w1B_MSE <- wykres1.function(eksp_B$MSE, "B", "ps", "MSE")
w1B_bias <- wykres1.function(eksp_B$Bias, "B", "ps", "Bias")
w1B_R2 <- wykres1.function(eksp_B$R2, "B", "ps", "R2")
w1B_TPR <- wykres1.function(eksp_B$TPR, "B", "ps", "TPR")
w1B_FPR <- wykres1.function(eksp_B$FPR, "B", "ps", "FPR")

ggsave(filename = "figures/eksperyment_B_wykres1_MSE.png", plot=w1B_MSE,
       width = 8, height = 5, units = "in", dpi = 300)
ggsave(filename = "figures/eksperyment_B_wykres1_Bias.png", plot=w1B_bias,
       width = 8, height = 5, units = "in", dpi = 300)
ggsave(filename = "figures/eksperyment_B_wykres1_R2.png", plot=w1B_R2,
       width = 8, height = 5, units = "in", dpi = 300)
ggsave(filename = "figures/eksperyment_B_wykres1_TPR.png", plot=w1B_TPR,
       width = 8, height = 5, units = "in", dpi = 300)
ggsave(filename = "figures/eksperyment_B_wykres1_FPR.png", plot=w1B_FPR,
       width = 8, height = 5, units = "in", dpi = 300)

## ----------------------------------------------------
## EKSPERYMENT C

eksp_C <- readRDS(file="simulation_results/eksperyment_C_wyniki.rds")
# 3min dla 100


w1C_MSE <- wykres1.function(eksp_C$MSE, "C", "rho", "MSE")
w1C_bias <- wykres1.function(eksp_C$Bias, "C", "rho", "Bias")
w1C_R2 <- wykres1.function(eksp_C$R2, "C", "rho", "R2")
w1C_TPR <- wykres1.function(eksp_C$TPR, "C", "rho", "TPR")
w1C_FPR <- wykres1.function(eksp_C$FPR, "C", "rho", "FPR")

ggsave(filename = "figures/eksperyment_C_wykres1_MSE.png", plot=w1C_MSE,
       width = 8, height = 5, units = "in", dpi = 300)
ggsave(filename = "figures/eksperyment_C_wykres1_Bias.png", plot=w1C_bias,
       width = 8, height = 5, units = "in", dpi = 300)
ggsave(filename = "figures/eksperyment_C_wykres1_R2.png", plot=w1C_R2,
       width = 8, height = 5, units = "in", dpi = 300)
ggsave(filename = "figures/eksperyment_C_wykres1_TPR.png", plot=w1C_TPR,
       width = 8, height = 5, units = "in", dpi = 300)
ggsave(filename = "figures/eksperyment_C_wykres1_FPR.png", plot=w1C_FPR,
       width = 8, height = 5, units = "in", dpi = 300)

