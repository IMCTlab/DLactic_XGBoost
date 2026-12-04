### XGBoost ###
library(xgboost)
library(caret)

#mpt4 is hyperparameter and seednumber from training

  set.seed(mpt4$seednumber[c])
  #caret
  A <- createDataPartition(ldata_b5$Lacticacid, p = 0.8, list = FALSE)
  train_df <- data.matrix(ldata_b5[A,])
  test_df  <- data.matrix(ldata_b5[-A,])
  dim(train_df);dim(test_df)
  
  n <-11  # Output column 
  print(colnames(train_df)[n])
  xgtrain <- xgb.DMatrix(data = train_df[,1:5], label = train_df[,n])
  xgtest  <- xgb.DMatrix(data = test_df[,1:5],  label = test_df[,n])
  
  
  #edited parameters according to tuning 
  set.seed(1998)
  xgb=xgb.train(data=xgtrain,
              booster= "gbtree",
              objective= "reg:squarederror",
              nrounds = mpt4$iteration[c],
              eta= mpt4$eta[c],
              max.depth= mpt4$maxdepth[c],
              subsample = mpt4$subsample[c],
              colsample_bytree = mpt4$colbytree[c],
              min_child_weight = mpt4$minchidw[c],
              verbose = 0,
              nthread = 1)
  
  
  #prediction using test data
  pred=predict(xgb, xgtest)
  t=as.numeric(test_df[,n])
  corr=cor(pred,t)^2 #correlation ^2 = Rsquare
  print(paste("************",corr,"*************"))
  
  #cb is formulation combinations
  xgcom=xgb.DMatrix(data.matrix(cb))
  pred_com=predict(xgb, xgcom)

