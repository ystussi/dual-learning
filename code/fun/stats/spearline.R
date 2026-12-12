####################################################################################
## SPEARMAN TRENDLINE FUNCTION
####################################################################################
spearline <- function(x,y) {
  ### MISSING DATA CHECK
  data <- data.frame(x,y)
  if(sum(complete.cases(data))!=nrow(data)) {
    cat(sum(!complete.cases(data)),"cases with missing values removed\n\n")
    flush.console()
    data <- data[complete.cases(data),]
  }
  ### MODEL
  rdata <- data.frame(apply(data,2,rank))
  model <- lm(y~x,data=rdata)
  newx <- seq(1,nrow(data),length.out=nrow(data))
  yout <- quantile(data$y,predict(model,newdata=data.frame(x=newx))/nrow(data))
  xout <- quantile(data$x,newx/nrow(data))
  ### OUTPUT
  invisible(list(x=xout[order(xout)],y=yout[order(xout)]))
}
####################################################################################

# script written by Ben Meuleman (2025-11-27)