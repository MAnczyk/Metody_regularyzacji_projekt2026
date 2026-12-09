## ----------------------------------------------------
## GENERATOR WYKRESU
library(ggplot2)

przygotuj_df_boxplot <- function(wyniki_array, nazwa_zbioru = "") {
  
  df <- as.data.frame.table(wyniki_array, responseName = "Wartosc")
  colnames(df) <- c("Metoda", "Metryka", "Iteracja", "Wartosc")
  
  kolejnosc <- c("OLS", "Lasso", "Ridge", "ElNet", "SCAD", "MCP", "DS")
  obecne <- kolejnosc[kolejnosc %in% unique(df$Metoda)]
  df$Metoda <- factor(df$Metoda, levels = obecne)
  df$Zbior  <- nazwa_zbioru
  return(df)
}


rysuj_boxplot_metryki <- function(wyniki_array, metryka = "MSE", tytul = "Zbiór Hitters - Test MSE") {
  
  df <- przygotuj_df_boxplot(wyniki_array)
  df_sub <- subset(df, Metryka == metryka)
  
  ggplot(df_sub, aes(x = Metoda, y = Wartosc, fill = Metoda)) +
    geom_boxplot(alpha = 0.85, outlier.size = 1.8, width = 0.6) +
    #czarny romb: średnia z powtórzeń MC
    stat_summary(fun = mean, geom = "point", shape = 18, size = 3, color = "black") +
    theme_bw(base_size = 13) +
    labs(
      title = tytul,
      x = "Metoda",
      y = metryka
    ) +
    theme(
      legend.position = "none",
      plot.title = element_text(face = "bold", size = 15),
      panel.grid.minor = element_blank()
    )
}

## ----------------------------------------------------
## GENERATOR TABELI

tabela.function <- function(wyniki) {
  
  srednie <- rowMeans(wyniki, dims = 2, na.rm = TRUE)
  mediany  <- apply(wyniki, c(1, 2), median, na.rm = TRUE)
  
  # Format: "średnia (mediana)"
  tabela <- matrix(
    sprintf("%.4f (%.4f)", srednie, mediany),
    nrow = nrow(srednie),
    ncol = ncol(srednie),
    dimnames = dimnames(srednie)
  )
  return(tabela)
}

## ----------------------------------------------------
## ZBIÓR - eyedata

wyniki_eyedata <- readRDS("simulation_results/wyniki_eyedata.rds")

p_eye_mse   <- rysuj_boxplot_metryki(wyniki_eyedata[-1,,], metryka = "MSE",  tytul = "Zbiór eyedata – Test MSE")
p_eye_r2    <- rysuj_boxplot_metryki(wyniki_eyedata[-1,,], metryka = "R2",   tytul = "Zbiór eyedata – Test R2")
p_eye_bias  <- rysuj_boxplot_metryki(wyniki_eyedata[-1,,], metryka = "Bias", tytul = "Zbiór eyedata – Bias predykcji")

tabela_eyedata <- tabela.function(wyniki_eyedata)


ggsave(filename = "figures/eyedata_boxplot_MSE.png",   plot = p_eye_mse,       
       width = 9, height = 5.5, dpi = 300)
ggsave(filename = "figures/eyedata_boxplot_Bias.png", plot = p_eye_bias,     
       width = 9, height = 5.5, dpi = 300)
ggsave(filename = "figures/eyedata_boxplot_R2.png", plot = p_eye_r2,     
       width = 9, height = 5.5, dpi = 300)

saveRDS(tabela_eyedata, file = file.path("tables", "tabela_eyedata.rds"))

## ----------------------------------------------------
## ZBIÓR - Hitters

wyniki_hitters <- readRDS("simulation_results/wyniki_hitters.rds")

p_hitters_mse   <- rysuj_boxplot_metryki(wyniki_hitters, metryka = "MSE",  tytul = "Zbiór Hitters – Test MSE")
p_hitters_r2    <- rysuj_boxplot_metryki(wyniki_hitters, metryka = "R2",   tytul = "Zbiór Hitters – Test R2")
p_hitters_bias  <- rysuj_boxplot_metryki(wyniki_hitters, metryka = "Bias", tytul = "Zbiór Hitters – Bias predykcji")

tabela_hitters <- tabela.function(wyniki_hitters)


ggsave(filename = "figures/hitters_boxplot_MSE.png",   plot = p_hitters_mse, 
       width = 9, height = 5.5, dpi = 300)
ggsave(filename = "figures/hitters_boxplot_Bias.png",   plot = p_hitters_bias, 
       width = 9, height = 5.5, dpi = 300)
ggsave(filename = "figures/hitters_boxplot_R2.png",   plot = p_hitters_r2, 
       width = 9, height = 5.5, dpi = 300)

saveRDS(tabela_hitters, file = file.path("tables", "tabela_hitters.rds"))
