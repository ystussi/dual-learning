################################################################################
#                                                                              #
#                    FUNCTION FOR COMPUTING BINOMIAL TEST                      #
#                                                                              #
################################################################################

#-------------------------------------------------------------------------------
# INPUTS ARGUMENTS:
#-------------------------------------------------------------------------------
# n_trial - number of trials
# p_acc   - probability of correct response 
# p_alpha - statistical threshold
#-------------------------------------------------------------------------------
# created on 2026-02-10 by YS
# last updated on 2026-02-10 by YS

# BINOMIAL TEST
# compute number of correct response to be above chance level at alpha
binomial_test <- function(n_trial, p_acc, p_alpha) {
  
  for (x in 1:n_trial) {
    binom_test <- binom.test(
      x,
      n = n_trial,
      p = p_acc,
      alternative = "greater"
    )
    
    if (binom_test$p.value <= p_alpha) {
      # print number of correct responses
      print(
        sprintf(
          "number of correct responses to be above chance level: %i",
          x
        )
      )
      # print % correct responses
      chance_level = x/n_trial
      print(
        sprintf(
          "percentage of correct responses to be above chance level: %.2f",
          chance_level*100
        )
      )
      return(chance_level)
      break
    }
  }
}