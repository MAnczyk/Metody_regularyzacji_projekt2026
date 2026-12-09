## -----------------------------------------------------------
## METODY REGULARYZACJI
library(glmnet)
library(ncvreg)
library(flare)

OLS.beta <- function(x, y, foldid = NULL) {
  fit <- lm.fit(x = cbind(1, x), y = y)
  beta_hat <- as.numeric(fit$coefficients)
  beta_hat[!is.finite(beta_hat)] <- 0
  return(beta_hat)
}

Lasso.beta <- function(x, y, foldid = NULL) {
  fit <- glmnet::cv.glmnet(x = x, y = y, alpha = 1, foldid = foldid, intercept = TRUE)
  as.numeric(coef(fit, s = "lambda.min"))
}

Ridge.beta <- function(x, y, foldid = NULL) {
  fit <- glmnet::cv.glmnet(x = x, y = y, alpha = 0, foldid = foldid, intercept = TRUE)
  as.numeric(coef(fit, s = "lambda.min"))
}

ElNet.beta <- function(x, y, alpha = 0.5, foldid = NULL) {
  fit <- glmnet::cv.glmnet(x = x, y = y, alpha = alpha, foldid = foldid, intercept = TRUE)
  as.numeric(coef(fit, s = "lambda.min"))
}

SCAD.beta <- function(x, y, foldid = NULL) {
  fit <- suppressWarnings(
    cv.ncvreg(X = x, y = y, penalty = "SCAD", fold = foldid, lambda.min = 0.01, max.iter = 20000)
  )
  as.numeric(coef(fit))
}

MCP.beta <- function(x, y, foldid = NULL) {
  fit <- suppressWarnings(
    cv.ncvreg(X = x, y = y, penalty = "MCP", fold = foldid, lambda.min = 0.01, max.iter = 20000)
  )
  as.numeric(coef(fit))
}

DS.beta <- function(x, y, n_folds = 5, nlambda = 15, foldid = NULL) {
  n <- nrow(x)
  
  # 1. Szybsza ścieżka ADMM: 15 punktów, wyższy dolny próg lambdy, 3000 iteracji
  fit_full <- flare::slim(
    X = x, Y = y, method = "dantzig",
    nlambda = nlambda, lambda.min.ratio = 0.05,
    prec = 5e-4, max.ite = 3000, verbose = FALSE
  )
  lambda_grid <- fit_full$lambda
  
  # 2. Walidacja krzyżowa
  if (is.null(foldid)) {
    foldid <- sample(rep(1:n_folds, length.out = n))
  } else {
    n_folds <- length(unique(foldid))
  }
  
  cv_errors <- matrix(Inf, nrow = n_folds, ncol = length(lambda_grid))
  
  for (k in 1:n_folds) {
    idx_val <- (foldid == k)
    n_train_k <- sum(!idx_val)
    
    fit_k <- flare::slim(
      X = x[!idx_val, , drop = FALSE], Y = y[!idx_val],
      method = "dantzig", lambda = lambda_grid * (n_train_k / n),
      prec = 5e-4, max.ite = 3000, verbose = FALSE
    )
    
    n_val <- sum(idx_val)
    L_k <- ncol(fit_k$beta)
    b0_vec <- as.numeric(fit_k$intercept)[seq_len(L_k)]
    preds <- (x[idx_val, , drop = FALSE] %*% fit_k$beta) + rep(b0_vec, each = n_val)
    cv_errors[k, seq_len(L_k)] <- colMeans((y[idx_val] - preds)^2)
  }
  
  best_idx <- which.min(colMeans(cv_errors, na.rm = TRUE))
  beta_hat <- c(fit_full$intercept[best_idx], as.numeric(fit_full$beta[, best_idx]))
  beta_hat[!is.finite(beta_hat)] <- 0
  return(beta_hat)
}
## -----------------------------------------------------------
## METRYKI

Metryki.function <- function(b_hat, x_true, y_true) {
  
  y_pred <- as.numeric(cbind(1, x_true) %*% b_hat)
  
  MSE  <- mean((y_pred - y_true)^2)
  bias <- mean(y_pred - y_true)
  
  tss <- sum((y_true - mean(y_true))^2)
  R2  <- if (tss > 0) 1 - sum((y_true - y_pred)^2) / tss else NA_real_
  
  return(c(MSE = MSE, Bias = bias, R2 = R2))
}

## -----------------------------------------------------------
## SYMULACJE
library(future.apply)

one.iter.function <- function(n_folds, X, Y, metody_list, train_ratio = 0.7) {
  
  # Podział na zbiór treningowy i testowy w każdej iteracji Monte Carlo
  n <- length(Y)
  idx_train <- sample(seq_len(n), size = floor(train_ratio * n))
  
  X_train <- X[idx_train, , drop = FALSE]
  Y_train <- Y[idx_train]
  X_test  <- X[-idx_train, , drop = FALSE]
  Y_test  <- Y[-idx_train]
  
  # Wspólne foldy CV na zbiorze treningowym
  foldid <- sample(rep(1:n_folds, length.out = length(Y_train)))
  
  metryki_list <- lapply(metody_list, function(metoda.beta) {
    b_hat <- metoda.beta(X_train, Y_train, foldid = foldid)
    Metryki.function(b_hat, X_test, Y_test)
  })
  
  return(do.call(rbind, metryki_list))
}

real.data.analizing.function <- function(n_folds, X, Y, metody_list, seed, M) {
  set.seed(seed)
  
  wyniki_mc <- suppressPackageStartupMessages(
    future_replicate(
      n = M,
      expr = one.iter.function(n_folds, X, Y, metody_list),
      simplify = "array",
      future.seed = seed,
      future.packages = c("glmnet", "ncvreg", "flare")
    )
  )
  
  return(wyniki_mc)
}