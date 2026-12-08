source('R/common.R'); source('R/lock.R')
finalize <- function(root,run) {
  root <- normalizePath(root); lock <- file.path(root,'.controller_lock'); id <- paste0('finalize_',Sys.getpid(),'_',format(Sys.time(),'%Y%m%d%H%M%S'))
  acquire_lock(lock,id); on.exit(release_lock(lock,id),add=TRUE)
  m <- read_csv(file.path(root,'manifest.csv')); s <- read_csv(file.path(run,'run_summary.csv')); p <- read_csv(file.path(run,'pending_input.csv'))
  stopifnot(!anyDuplicated(m$task_id),!anyDuplicated(s$task_id),setequal(s$task_id,p$task_id),setequal(p$task_id,m$task_id[m$include=='YES']))
  for(i in seq_len(nrow(s))) {
    r <- s[i,]; j <- match(r$task_id,m$task_id); stopifnot(!is.na(j),m$include[j]=='YES')
    if(!r$status %in% c('success','existing_verified')) { m$output_path[j] <- NA_character_; next }
    dest <- file.path(root,'outputs',paste0(r$task_id,'.rds')); key <- fingerprint(file.path(root,m$input_path[j]),normalizePath('R/worker.R'),file.path(root,'config.txt'))
    stopifnot(identical(r$fingerprint,key),identical(r$output_path,dest),valid_output(dest,r$task_id,key))
    stopifnot(is.na(m$output_path[j]) || identical(m$output_path[j],dest)); m$output_path[j] <- dest
  }
  target <- file.path(root,paste0('manifest_finalized_',id,'.csv')); stopifnot(!file.exists(target)); atomic_csv(m,target); cat(target,'\n')
}
a <- commandArgs(TRUE); finalize(a[1],a[2])
