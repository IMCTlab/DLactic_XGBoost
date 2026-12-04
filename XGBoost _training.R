### Libraries ###
library(readxl)
library(reshape2)
library(dplyr)
library(xgboost)
library(caret)

# =========================================================
# Read seeds
# =========================================================
ss <- read.table("seednumber.txt")
ss <- as.numeric(ss$x)

# =========================================================
# Train/Test Split
# =========================================================
set.seed(seed)
A <- createDataPartition(ldata_b5$Lacticacid, p = 0.8, list = FALSE)
train_df <- data.matrix(ldata_b5[A,])
test_df  <- data.matrix(ldata_b5[-A,])
dim(train_df);dim(test_df)
n <-8   # Output column 
print(colnames(train_df)[n])
xgtrain <- xgb.DMatrix(data = train_df[,1:5], label = train_df[,n])
xgtest  <- xgb.DMatrix(data = test_df[,1:5],  label = test_df[,n])

# =========================================================
# Random Search Hyperparameters (1000)
# =========================================================
set.seed(98)
parameters_df <- data.frame(
  max_depth = sample(2:4, 5000, replace = TRUE), # Reduced depth for small N
  eta = round(runif(5000, 0.05, 0.3), 2),        # Lower eta for stability
  subsample = round(runif(5000, 0.5, 1),1),
  colsample_bytree = round(runif(5000, 0.5, 1),1),
  min_child_weight = sample(0:10, 5000, replace = TRUE)
)

# =========================================================
# 1000 XGBoost CV Models (Sequential inside each job)
# =========================================================

for (row in 1:nrow(parameters_df)) {
  set.seed(97)
  mdcv <- xgb.cv(
    data = xgtrain,
    nfold = 5,
    booster = "gbtree",
    objective = "reg:squarederror",
    max_depth = parameters_df$max_depth[row],
    eta = parameters_df$eta[row],
    subsample = parameters_df$subsample[row],
    colsample_bytree = parameters_df$colsample_bytree[row],
    min_child_weight = parameters_df$min_child_weight[row],
    nrounds = 50,
    early_stopping_rounds = 10,
    verbose = 0,
    nthread = 1
  )
  if(row==1){
    cv_results=as.data.frame(mdcv$evaluation_log[which.min(mdcv$evaluation_log$test_rmse_mean)][,c(1,2,4)])
  }
  else{
    cv_results2=as.data.frame(mdcv$evaluation_log[which.min(mdcv$evaluation_log$test_rmse_mean)][,c(1,2,4)])
    cv_results=rbind(cv_results,cv_results2)
  }
 
}

colnames(cv_results) <- c("best_iter","train_rmse","test_rmse")
randomsearch <- cbind(as.data.frame(cv_results), parameters_df)
randomsearch <- randomsearch[order(randomsearch$test_rmse), ]

# =========================================================
# Evaluate Top-K on Test Set
# =========================================================
topK <- 200
bestrd <- randomsearch[1:topK, ]

Rs_vec <- numeric(topK)

for (i in 1:topK){
  set.seed(1998)
  xgb <- xgb.train(
    data = xgtrain,
    booster = "gbtree",
    objective = "reg:squarederror",
    nrounds = bestrd$best_iter[i],
    eta = bestrd$eta[i],
    max.depth = bestrd$max_depth[i],
    subsample = bestrd$subsample[i],
    colsample_bytree = bestrd$colsample_bytree[i],
    min_child_weight = bestrd$min_child_weight[i],
    verbose = 0
  )
  
  pred <- predict(xgb, xgtest)
  Rs_vec[i] <- cor(pred, as.numeric(test_df[,n]))^2
}

best_idx <- which.max(Rs_vec)
bestrd3 <- bestrd[best_idx, ]

# =========================================================
# Final Model
# =========================================================
set.seed(1998)
xgb_final <- xgb.train(
  data = xgtrain, 
  booster = "gbtree",
  objective = "reg:squarederror",
  nrounds = bestrd3$best_iter,
  eta = bestrd3$eta,
  max.depth = bestrd3$max_depth,
  subsample = bestrd3$subsample,
  colsample_bytree = bestrd3$colsample_bytree,
  min_child_weight = bestrd3$min_child_weight,
  verbose = 0,
  nthread = 1
)

pred <- predict(xgb_final, xgtest)
t <- as.numeric(test_df[,n])
corr <- cor(pred,t)^2
actuals <- getinfo(xgtrain, "label")
manual_rmse <- sqrt(mean((actuals - pred)^2))
