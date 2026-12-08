read_csv <- function(p) read.csv(p, stringsAsFactors=FALSE, colClasses='character', na.strings=c('', 'NA'))
atomic_csv <- function(x,p) {
  tmp <- tempfile(tmpdir=dirname(p)); on.exit(unlink(tmp)); write.csv(x,tmp,row.names=FALSE,na=''); stopifnot(file.rename(tmp,p))
}
atomic_rds <- function(x,p) {
  tmp <- tempfile(tmpdir=dirname(p)); on.exit(unlink(tmp)); saveRDS(x,tmp); stopifnot(file.rename(tmp,p))
}
fingerprint <- function(input, worker, config) {
  h <- tools::md5sum(c(input,worker,config)); stopifnot(!anyNA(h)); paste(unname(h),collapse=':')
}
valid_output <- function(p,id,key) {
  tryCatch({ x <- readRDS(p); identical(x$task_id,id) && identical(x$fingerprint,key) && isTRUE(validate_payload(x$payload)) },error=function(e) FALSE)
}
validate_payload <- function(x) is.numeric(x) && length(x)==3L && all(is.finite(x)) && identical(names(x),c('n','mean','sd')) && x[['n']]>=2
