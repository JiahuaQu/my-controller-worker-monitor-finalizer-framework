source('R/common.R')
a <- commandArgs(TRUE); t <- readRDS(a[1])
r <- tryCatch({
  x <- scan(t$input_path,quiet=TRUE); stopifnot(length(x)>=2L,all(is.finite(x)))
  payload <- c(n=length(x),mean=mean(x),sd=sd(x)); stopifnot(validate_payload(payload))
  atomic_rds(list(task_id=t$task_id,fingerprint=t$fingerprint,payload=payload),t$output_path)
  list(task_id=t$task_id,status='success',error='')
},error=function(e) list(task_id=t$task_id,status='failed',error=conditionMessage(e)))
atomic_rds(r,a[2])
