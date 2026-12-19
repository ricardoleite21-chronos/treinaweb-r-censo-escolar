# Censo Escolar 2023: uma linha por escola; valores vazios não equivalem a "não".
regioes <- c("Norte", "Nordeste", "Sudeste", "Sul", "Centro-Oeste")
indicadores <- c(agua="Sem água potável", esgoto="Sem esgotamento sanitário",
                 internet="Sem acesso à internet", acumulada="2 ou 3 carências")
campos <- c("NU_ANO_CENSO", "CO_ENTIDADE", "CO_REGIAO", "TP_LOCALIZACAO",
            "TP_DEPENDENCIA", "TP_SITUACAO_FUNCIONAMENTO",
            "IN_AGUA_POTAVEL", "IN_ESGOTO_INEXISTENTE", "IN_INTERNET")
fonte <- "https://download.inep.gov.br/dados_abertos/microdados_censo_escolar_2023.zip"

ler_censo <- function(arquivo) {
  if (grepl("\\.zip$", arquivo, ignore.case=TRUE)) {
    itens <- unzip(arquivo, list=TRUE)$Name
    csv <- itens[tolower(basename(itens)) == "microdados_ed_basica_2023.csv"]
    if (length(csv) != 1L || any(grepl("(^/|^[A-Za-z]:|(^|/)\\.\\.(/|$)|\\\\)", csv)))
      stop("O ZIP precisa conter um único CSV oficial em um caminho seguro.")
    pasta <- tempfile("inep-"); dir.create(pasta)
    on.exit(unlink(pasta, recursive=TRUE), add=TRUE)
    arquivo <- unzip(arquivo, files=csv, exdir=pasta)
  }
  if (!file.exists(arquivo)) stop("Arquivo de entrada não encontrado.")
  op <- list(sep=";", fileEncoding="Latin1", quote='"', comment.char="",
             na.strings=c("", "NA"), check.names=FALSE, strip.white=TRUE)
  cab <- names(do.call(read.table, c(list(file=arquivo, header=TRUE, nrows=0L), op)))
  if (anyDuplicated(cab) || !all(campos %in% cab))
    stop("Cabeçalho inválido ou colunas ausentes: ", paste(setdiff(campos, cab), collapse=", "))
  classes <- ifelse(cab %in% campos, "character", "NULL")
  registro <- do.call(read.table, c(list(file=arquivo, header=TRUE, colClasses=classes), op))
  registro[campos]
}

analisar <- function(dados) {
  if (!all(campos %in% names(dados)) || !nrow(dados)) stop("Entrada vazia ou fora do esquema.")
  if (anyNA(dados$NU_ANO_CENSO) || any(dados$NU_ANO_CENSO != "2023")) stop("Esperado apenas 2023.")
  publica <- dados$TP_DEPENDENCIA %in% c("1", "2", "3")
  ativa <- dados$TP_SITUACAO_FUNCIONAMENTO %in% "1"
  elegivel <- publica & ativa
  d <- dados[elegivel, , drop=FALSE]
  if (!nrow(d)) stop("Nenhuma escola pública em atividade.")
  mapa <- setNames(regioes, 1:5)
  if (anyNA(d$CO_ENTIDADE) || any(!grepl("^[0-9]{8}$", d$CO_ENTIDADE)) ||
      anyDuplicated(d$CO_ENTIDADE)) stop("Código de escola vazio, inválido ou duplicado no recorte.")
  if (any(!d$CO_REGIAO %in% names(mapa)) || any(!d$TP_LOCALIZACAO %in% c("1","2")))
    stop("Código de região ou localização fora do dicionário.")
  bin <- function(x, codigo, campo) {
    if (any(!is.na(x) & !x %in% c("0","1"))) stop("Valor fora de 0/1 em ", campo)
    x == codigo
  }
  b <- data.frame(agua=bin(d$IN_AGUA_POTAVEL,"0","IN_AGUA_POTAVEL"),
                  esgoto=bin(d$IN_ESGOTO_INEXISTENTE,"1","IN_ESGOTO_INEXISTENTE"),
                  internet=bin(d$IN_INTERNET,"0","IN_INTERNET"))
  b$acumulada <- rowSums(b) >= 2L
  grupo <- data.frame(regiao=unname(mapa[d$CO_REGIAO]),
                      localizacao=ifelse(d$TP_LOCALIZACAO=="1","Urbana","Rural"))
  resumo <- function(regiao, loc, i) {
    x <- b[i, , drop=FALSE]
    n <- nrow(x)
    validos <- colSums(!is.na(x))
    faltas <- colSums(x, na.rm=TRUE)
    data.frame(regiao=regiao, localizacao=loc, indicador=names(indicadores),
               escolas=n, validos=as.integer(validos), carencias=as.integer(faltas),
               sem_info=as.integer(n-validos),
               percentual=ifelse(validos > 0, 100*faltas/validos, NA_real_),
               cobertura=ifelse(n > 0, 100*validos/n, NA_real_))
  }
  out <- do.call(rbind, c(list(resumo("Brasil","Total",rep(TRUE,nrow(d)))),
          lapply(regioes, function(r) do.call(rbind,lapply(c("Urbana","Rural"), function(l)
               resumo(r,l,grupo$regiao==r & grupo$localizacao==l))))))
  u <- out[out$localizacao=="Urbana", ]
  r <- out[out$localizacao=="Rural", ]
  stopifnot(identical(u$indicador, r$indicador), identical(u$regiao, r$regiao))
  comp <- data.frame(regiao=r$regiao, indicador=r$indicador, n_rural=r$validos,
                     n_urbana=u$validos, rural=r$percentual, urbana=u$percentual,
                     lacuna_pp=r$percentual-u$percentual)
  qualidade <- data.frame(etapa=c("linhas_lidas","publicas_ativas","fora_do_recorte",
                                  "sem_resposta_em_ao_menos_um_item"),
                          n=c(nrow(dados),nrow(d),sum(!elegivel),sum(is.na(b$acumulada))))
  list(resumo=out, comparacao=comp, qualidade=qualidade)
}
