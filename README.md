# D-lactic acid_XGBoost

## Description 
This repository represents the machine learning (ML) scripts used in the publication titled
"Iterative Machine Learning-Assisted Medium Optimization for Enhanced D-Lactic Acid Production by Engineered Saccharomyces cerevisiae in a Fed-Batch Microplate System" 


Overall, we used XGBoost to train the ML model for predicting D-lactic acid (D-LA) productions including D-LA titer, Ysp, and specific growth rate using medium formulations.
XGBoost was used for comprehensive model training with random search strategy and 5-fold cross validation. 
Input data were divided into 80% training and 20% testing sets, data splitting were randomly repeated 100 times for each ML iteration.

All analyses were performed under R version 4.5.2

## Data availability
Raw data required for analysis are deposited in this repository and can be found in the publication.

## R Packages used in the analysis
* [caret](https://topepo.github.io/caret/)
* [xgboost](https://xgboost.readthedocs.io/en/stable/)
* [ggplot2](https://ggplot2.tidyverse.org/)
* [ggpubr](https://cran.r-project.org/web/packages/ggpubr/index.html)
* [reshape2](https://cran.r-project.org/web/packages/reshape2/index.html)
* [dplyr](https://github.com/tidyverse/dplyr)
* [readxl](https://readxl.tidyverse.org/)
* [ComplexHeatmap](https://github.com/jokergoo/ComplexHeatmap)
* [Circlize](https://cran.r-project.org/web/packages/circlize/index.html)
