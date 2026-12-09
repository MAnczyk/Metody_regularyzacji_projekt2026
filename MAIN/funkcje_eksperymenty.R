## -----------------------------------------------------------
## METODY REGULARYZACJI
library(glmnet)
library(ncvreg)
library(flare)

OLS.beta <- function(x, y, foldid = NULL) {
  fit <- lm.fit(x = x, y = y)
  beta_hat <- as.numeric(fit$coefficients)
  beta_hat[!is.finite(beta_hat)] <- 0
  return(beta_hat)
}

Lasso.beta <- function(x, y, foldid = NULL) {
  fit <- cv.glmnet(x = x, y = y, alpha = 1, foldid = foldid, intercept = FALSE)
  as.numeric(coef(fit, s = "lambda.min")[-1])
}

Ridge.beta <- function(x, y, foldid = NULL) {
  fit <- cv.glmnet(x = x, y = y, alpha = 0, foldid = foldid, intercept = FALSE)
  as.numeric(coef(fit, s = "lambda.min")[-1])
}

ElNet.beta <- function(x, y, alpha = 0.5, foldid = NULL) {
  fit <- cv.glmnet(x = x, y = y, alpha = alpha, foldid = foldid, intercept = FALSE)
  as.numeric(coef(fit, s = "lambda.min")[-1])
}

SCAD.beta <- function(x, y, foldid = NULL) {
  fit <- suppressWarnings(
    cv.ncvreg(X = x, y = y, penalty = "SCAD", fold = foldid, lambda.min = 0.01, max.iter = 20000)
  )
  as.numeric(coef(fit)[-1])
}

MCP.beta <- function(x, y, foldid = NULL) {
  fit <- suppressWarnings(
    cv.ncvreg(X = x, y = y, penalty = "MCP", fold = foldid, lambda.min = 0.01, max.iter = 20000)
  )
  as.numeric(coef(fit)[-1])
}

DS.beta <- function(x, y, n_folds = 5, nlambda = 15, foldid = NULL) {
  
  n <- nrow(x)
  
  fit_full <- flare::slim(
    X = x, Y = y, method = "dantzig",
    nlambda = nlambda, lambda.min.ratio = 0.05,
    prec = 5e-4, max.ite = 3000, verbose = FALSE
  )
  lambda_grid <- fit_full$lambda
  
  # CV
  if (is.null(foldid)) {
    foldid <- sample(rep(1:n_folds, length.out = n))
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
  beta_hat <- as.numeric(fit_full$beta[, best_idx])
  beta_hat[!is.finite(beta_hat)] <- 0
  return(beta_hat)
}


## -----------------------------------------------------------
## GENERACJA DANYCH
library(MASS)
library(clusterGeneration)

Eksp.A.gen.X <- function(row, col, rho=NA) {
  
  x <- matrix(rnorm(row*col, 0, 1), row, col)
  
  return(x)
}

Eksp.B.gen.X <- function(row, col, rho=NA) {
  
  Sigma <- rcorrmatrix(col) # losowa macierz korelacji zmiennych Xi
  x <- matrix(mvrnorm(n=row, mu=numeric(col), Sigma=Sigma), row, col)
  
  return(x)
}

Eksp.C.gen.X <- function(row, col, rho) {
  # rho - siła korelacji z [0,1]
  Sigma <- matrix(rho, col, col)
  diag(Sigma) <- 1
  
  x <- matrix(mvrnorm(n=row, mu=numeric(col), Sigma=Sigma), row, col)
  
  return(x)
}

gen.wektor.beta <- function(p, ps) {
  # ps istotnych bet
  beta_ist <- runif(ps, 1, 3)
  beta_nist <- rep(0, p-ps)
  beta <- c(beta_ist, beta_nist)
  
  return(beta)
}

zmienna.Y.true <- function(x, b, sigma) {

  Y <- x %*% b + rnorm(nrow(x), mean=0, sd=sigma)
  
  return(Y)
}


## -----------------------------------------------------------
## METRYKI

Conf.matrix <- function(b_hat, b_true, tol = 1e-6) {
  b_hat[!is.finite(b_hat)] <- 0
  true_istot <- abs(b_true) > tol
  pred_istot <- abs(b_hat) > tol
  
  TP <- sum(pred_istot & true_istot)
  TN <- sum(!pred_istot & !true_istot)
  FP <- sum(pred_istot & !true_istot)
  FN <- sum(!pred_istot & true_istot)
  
  c(TP, TN, FP, FN)
}

Metryki.function <- function(b_hat, b_true, x_test, y_test, tol = 1e-6) {
  b_hat[!is.finite(b_hat)] <- 0
  y_pred <- as.numeric(x_test %*% b_hat)
  
  MSE  <- mean((y_pred - y_test)^2)
  bias <- mean(y_pred - y_test)
  
  tss <- sum((y_test - mean(y_test))^2)
  R2  <- if (tss > 0) 1 - sum((y_test - y_pred)^2) / tss else NA_real_
  
  cm  <- Conf.matrix(b_hat, b_true, tol = tol)
  TPR <- if ((cm[1] + cm[4]) > 0) cm[1] / (cm[1] + cm[4]) else NA_real_
  FPR <- if ((cm[3] + cm[2]) > 0) cm[3] / (cm[3] + cm[2]) else NA_real_
  
  return(c(MSE = MSE, Bias = bias, R2 = R2, TPR = TPR, FPR = FPR))
}


## -----------------------------------------------------------
## SYMULACJE
library(future.apply)

one.iter.function <- function(n_train, n_test, p, ps, gen.macierz.X = Eksp.A.gen.X, rho = NA) {
  
  X_all   <- gen.macierz.X(n_train + n_test, p, rho)
  X_train <- X_all[1:n_train, , drop = FALSE]
  X_test  <- X_all[(n_train + 1):(n_train + n_test), , drop = FALSE]
  
  beta_true <- gen.wektor.beta(p, ps)

  # dynamiczna wariancja szumu
  snr   <- 5
  sigma <- sqrt(var(as.numeric(X_train %*% beta_true)) / snr)
  Y_train <- as.numeric(zmienna.Y.true(X_train, beta_true, sigma))
  Y_test  <- as.numeric(zmienna.Y.true(X_test, beta_true, sigma))
  
  foldid <- sample(rep(1:5, length.out = n_train))
  
  metody_list <- list(
    OLS   = OLS.beta,
    Lasso = Lasso.beta,
    Ridge = Ridge.beta,
    ElNet = ElNet.beta,
    SCAD  = SCAD.beta,
    MCP   = MCP.beta,
    DS    = DS.beta
  )
  
  Metryki_list <- lapply(metody_list, function(metoda.beta) {
    b_hat <- metoda.beta(X_train, Y_train, foldid = foldid)
    Metryki.function(b_hat, beta_true, X_test, Y_test, tol=0)
  })
  
  do.call(rbind, Metryki_list)
}

simulation.function <- function(M, seed = 123, scenario = c("A", "B", "C"),
                                n_train, n_test, p, ps, rho = NA) {
  
  scenario <- match.arg(scenario)
  gen.macierz.X <- switch(scenario,
                          A = Eksp.A.gen.X,
                          B = Eksp.B.gen.X,
                          C = Eksp.C.gen.X)
  
  wyniki_mc <- suppressPackageStartupMessages(
    future_replicate(
      n = M,
      expr = one.iter.function(n_train, n_test, p, ps, gen.macierz.X, rho),
      simplify = "array",
      future.seed = seed
    )
  )
  
  
  rowMeans(wyniki_mc, dims = 2, na.rm = TRUE)
}

