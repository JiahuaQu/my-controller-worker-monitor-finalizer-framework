# Directory lock for cooperating processes on a shared filesystem.
lock_owner <- function(lock) {
  p <- file.path(lock, 'owner.tsv')
  if (!file.exists(p)) return(NULL)
  tryCatch(read.delim(p, colClasses='character', check.names=FALSE), error=function(e) NULL)
}
acquire_lock <- function(lock, run_id) {
  if (!dir.create(lock, showWarnings=FALSE)) {
    owner <- lock_owner(lock)
    if (!is.null(owner)) print(owner, row.names=FALSE)
    stop('Controller lock exists or cannot be created; verify owner and workers before manual removal.')
  }
  ok <- FALSE
  on.exit(if (!ok) unlink(lock, recursive=TRUE), add=TRUE)
  env <- function(k) Sys.getenv(k, unset='')
  owner <- data.frame(run_id=run_id, pid=Sys.getpid(), hostname=Sys.info()[['nodename']],
    user=Sys.info()[['user']], started_utc=format(Sys.time(), '%Y-%m-%dT%H:%M:%SZ', tz='UTC'),
    slurm_job_id=env('SLURM_JOB_ID'), slurm_array_task_id=env('SLURM_ARRAY_TASK_ID'),
    lsf_job_id=env('LSB_JOBID'), pbs_job_id=env('PBS_JOBID'), sge_job_id=env('JOB_ID'),
    working_directory=getwd(), stringsAsFactors=FALSE)
  tmp <- file.path(lock,'owner.tmp')
  write.table(owner,tmp,sep='\t',row.names=FALSE,quote=TRUE)
  stopifnot(file.rename(tmp,file.path(lock,'owner.tsv')))
  ok <- TRUE
  invisible(run_id)
}
release_lock <- function(lock, run_id) {
  owner <- lock_owner(lock)
  if (!is.null(owner) && nrow(owner)==1L && identical(owner$run_id,run_id)) {
    unlink(lock,recursive=TRUE)
  } else warning('Lock ownership cannot be confirmed; leaving lock untouched.')
}
