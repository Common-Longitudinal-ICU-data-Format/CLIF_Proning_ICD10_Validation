#Example of Creating Pooled Logistic Regression Method for Calculating Sensitivity and Accounting for Clustering
library(lme4)
library(performance)

#Example Input of Hopkins Confusion Matrix, labeled with a 'site' column
hopkins_proned_cf <- data.frame(
  site='hopkins',
  TP=22,
  FN=54,
  TN=195,
  FP=0)

#Northwestern CF
northwestern_proned_cf <- data.frame(
  site='nu',
  TP = 23,
  FN = 20,
  TN= 93,
  FP=0
)

#Michigan CF
#MADE FUP MICHIGAN NUMBERS
michigan_proned_cf <- data.frame (
  site='michigan',
  TP=46,
  FN=51,
  TN = 96,
  FP = 0
)

#Combined_df 
combined_df <- rowbind(hopkins_proned_cf, northwestern_proned_cf, michigan_proned_cf)

#Set up of Model - Use Intercept Only Logistic Regression fit to Aggregate Data from 2x2 Tables

######SENSITIVITY
#This is to estimate the probabilit of being a true positive amongst all positives (i.e. sensitivity)
sensitivity_glm <- 
  glmer(cbind(TP, FN) ~ 1 + (1 | site), #Intercept Only Model with a Site Random Effect; Uses Aggregate Counts of TP/FN
        data = combined_df, family = binomial(link = "logit"))

#Extract Fixed Effects Estimate
logit_est <- fixef(sensitivity_glm)[1]
logit_ci  <- confint(sensitivity_glm, parm = "beta_", method = "profile") #Profile CI used given small number of sites

#Transform from Logit to Probability Scale
pooled_sensitivity <- plogis(logit_est)
sensitivity_ci <- plogis(logit_ci)

c(Sensitivity = pooled_sensitivity, Lower = sensitivity_ci[1], Upper = sensitivity_ci[2])

####CALCULATE THE ICC as a Measure of Across Site Variance 
var_site <- as.data.frame(lme4::VarCorr(sensitivity_glm))$vcov[1]
icc_latent <- var_site / (var_site + (pi^2 / 3))
icc_latent

########SPECIFICITY: Can only calculate if there are non zero false positives.....
specificity_glm <- 
  glmer(cbind(TN, FP) ~ 1 + (1 | site), #Intercept Only Model with a Site Random Effect; Uses Aggregate Counts of TP/FN
        data = combined_df, family = binomial(link = "logit"))

#Extract Fixed Effects Estimate
logit_est <- fixef(specificity_glm)[1]
logit_ci  <- confint(specificity_glm, parm = "beta_", method = "profile") #Profile CI used given small number of sites

#Transform from Logit to Probability Scale
pooled_specificity <- plogis(logit_est)
specificity_ci <- plogis(logit_ci)

c(Sensitivity = pooled_sensitivity, Lower = sensitivity_ci[1], Upper = sensitivity_ci[2])