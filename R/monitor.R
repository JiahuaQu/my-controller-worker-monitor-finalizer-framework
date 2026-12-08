source('R/common.R'); source('R/lock.R')
monitor <- function(root) {
  runs <- list.dirs(file.path(root,'runs'),recursive=FALSE,full.names=TRUE)
  if(!length(runs)) return(invisible(NULL))
  run <- tail(sort(runs),1); print(lock_owner(file.path(root,'.controller_lock')))
  p <- file.path(run,'pending_input.csv'); s <- file.path(run,'run_summary.csv')
  if(!all(file.exists(c(p,s)))) {cat('Waiting for summary\n'); return(invisible(NULL))}
  m <- read_csv(p); x <- read_csv(s); stopifnot(!anyDuplicated(x$task_id),all(x$task_id %in% m$task_id))
  cat('Run:',run,'\nAttempted:',nrow(x),'/',nrow(m),'\n'); print(table(x$status)); print(x[!x$status %in% c('success','existing_verified'),c('task_id','error')]); invisible(x)
}
if(sys.nframe()==0L) monitor(commandArgs(TRUE)[1])
