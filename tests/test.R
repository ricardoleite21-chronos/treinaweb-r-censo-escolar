source("R/analise.R",encoding="UTF-8")
source("R/relatorio.R",encoding="UTF-8")
d <- ler_censo("tests/fixture.csv")
x <- analisar(d)
f <- function(i) subset(x$resumo,regiao=="Norte" & localizacao=="Rural" & indicador==i)
stopifnot(identical(x$qualidade$n,c(16L,14L,2L,1L)),
          f("agua")$validos==2,f("agua")$carencias==1,f("agua")$sem_info==1,
          f("esgoto")$carencias==3,f("esgoto")$validos==3,
          f("acumulada")$carencias==2,f("acumulada")$validos==2,
          subset(x$comparacao,regiao=="Norte" & indicador=="acumulada")$lacuna_pp==100,
          all(x$resumo$carencias <= x$resumo$validos),
          all(x$resumo$escolas == x$resumo$validos+x$resumo$sem_info))
rejeita <- function(col,v) {z<-d; z[[col]][1]<-v; inherits(try(analisar(z),silent=TRUE),"try-error")}
stopifnot(rejeita("CO_ENTIDADE",d$CO_ENTIDADE[2]),rejeita("NU_ANO_CENSO","2024"),
          rejeita("TP_LOCALIZACAO","9"),rejeita("IN_AGUA_POTAVEL","2"))
tmp <- tempfile(); gravar(x,tmp,FALSE,"fixture.csv")
stopifnot(all(file.exists(file.path(tmp,c("resumo.csv","comparacao.csv","qualidade.csv","comparacao.svg","relatorio.html")))),
          any(grepl("SINTÉTICA",readLines(file.path(tmp,"relatorio.html"),encoding="UTF-8"),fixed=TRUE)))
unlink(tmp,recursive=TRUE)
cat("Testes de filtros, indicadores, denominadores, validação e exportação: OK\n")
