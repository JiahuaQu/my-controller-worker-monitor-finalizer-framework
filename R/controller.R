# Run from repository root: Rscript R/controller.R examples/demo
source('R/common.R'); source('R/lock.R')
main <- function(root) {
  root <- normalizePath(root); worker <- normalizePath('R/worker.R'); config <- file.path(root,'config.txt')
  m <- read_csv(file.path(root,'manifest.csv'))
  stopifnot(all(c('task_id','input_path','include','output_path') %in% names(m)), !anyNA(m$task_id), !anyDuplicated(m$task_id), all(grepl('^[A-Za-z0-9][A-Za-z0-9._-]*$',m$task_id)), all(m$include %in% c('YES','NO')))
  lock <- file.path(root,'.controller_lock'); id <- paste0(format(Sys.time(),'%Y%m%d_%H%M%S'),'_',Sys.getpid())
  acquire_lock(lock,id); on.exit(release_lock(lock,id),add=TRUE)
  run <- file.path(root,'runs',id); stopifnot(dir.create(run,recursive=TRUE)); stopifnot(file.copy(file.path(lock,'owner.tsv'),run))
  out <- file.path(root,'outputs'); dir.create(out,showWarnings=FALSE)
  m <- m[m$include=='YES',,drop=FALSE]; m$input_path <- file.path(root,m$input_path)
  # All included tasks are checked for valid cache; only stale/missing tasks compute.
  atomic_csv(m,file.path(run,'pending_input.csv'))
  s <- data.frame(task_id=character(),status=character(),error=character(),output_path=character(),fingerprint=character(),elapsed_sec=numeric())
  atomic_csv(s,file.path(run,'run_summary.csv'))
  for(i in seq_len(nrow(m))) {
    t <- m[i,]; start <- Sys.time(); dest <- file.path(out,paste0(t$task_id,'.rds')); key <- NA_character_
    ans <- tryCatch({
      key <- fingerprint(t$input_path,worker,config)
      if(valid_output(dest,t$task_id,key)) 'existing_verified' else {
        if(file.exists(dest)) stop('Existing output invalid or stale; archive manually before recomputing')
        inp <- file.path(run,paste0(t$task_id,'.input.rds')); res <- file.path(run,paste0(t$task_id,'.result.rds')); log <- file.path(run,paste0(t$task_id,'.log'))
        atomic_rds(list(task_id=t$task_id,input_path=t$input_path,output_path=dest,fingerprint=key,config=config),inp)
        code <- system2(file.path(R.home('bin'),'Rscript'),shQuote(c(worker,inp,res)),stdout=log,stderr=log,timeout=3600)
        if(code!=0L || !file.exists(res)) stop(sprintf('Worker exit %s or missing result; see %s',code,log))
        r <- readRDS(res); stopifnot(identical(r$task_id,t$task_id)); if(!identical(r$status,'success')) stop(r$error)
        stopifnot(identical(key,fingerprint(t$input_path,worker,config)),valid_output(dest,t$task_id,key)); 'success'
      }
    },error=function(e) e)
    s <- rbind(s,data.frame(task_id=t$task_id,status=if(inherits(ans,'error')) 'failed' else ans,error=if(inherits(ans,'error')) conditionMessage(ans) else '',output_path=dest,fingerprint=key,elapsed_sec=as.numeric(difftime(Sys.time(),start,units='secs'))))
    atomic_csv(s,file.path(run,'run_summary.csv')); print(tail(s,1))
  }
  atomic_csv(s[s$status %in% c('success','existing_verified'),],file.path(run,'successful.csv'))
  atomic_csv(s[!s$status %in% c('success','existing_verified'),],file.path(run,'failed.csv'))
  cat('Run:',run,'\n')
}
main(commandArgs(TRUE)[1])
