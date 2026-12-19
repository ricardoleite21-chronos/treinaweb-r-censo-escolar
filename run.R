source("R/analise.R", encoding="UTF-8")
source("R/relatorio.R", encoding="UTF-8")
args <- commandArgs(trailingOnly=TRUE)
if (length(args) < 2L || length(args) > 3L || !args[1] %in% c("--inep","--teste"))
  stop("Uso na raiz: Rscript run.R --inep <ZIP|CSV|baixar> [destino] ou --teste <CSV> [destino]")
real <- args[1]=="--inep"
arq <- args[2]
if (real && arq=="baixar") {
  dir.create("dados", showWarnings=FALSE)
  arq <- file.path("dados",basename(fonte)); tmp <- paste0(arq,".part")
  options(timeout=max(240,getOption("timeout")))
  status <- tryCatch(download.file(fonte,tmp,mode="wb",method="libcurl"), error=identity)
  if (!identical(as.integer(if(is.numeric(status)) status else 1),0L)) {
    unlink(tmp); stop("Download falhou. Baixe pelo portal do Inep e passe o caminho local ao comando.")
  }
  if (!file.rename(tmp,arq)) stop("Não foi possível gravar o ZIP.")
}
destino <- if(length(args)==3L) args[3] else if(real) "saidas/inep" else "saidas/teste"
dados <- ler_censo(arq)
resultado <- analisar(dados)
gravar(resultado,destino,real,basename(arq))
message("Relatório gerado em ", file.path(destino,"relatorio.html"))
