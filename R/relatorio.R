fmt <- function(x, digits=1L) ifelse(is.na(x), "n/d", formatC(x, format="f", digits=digits, decimal.mark=",", big.mark="."))
esc <- function(x) {x <- gsub("&","&amp;",x,fixed=TRUE); x <- gsub("<","&lt;",x,fixed=TRUE); gsub(">","&gt;",x,fixed=TRUE)}
bloco <- function(texto) paste0("<p>",texto,"</p>")
gravar <- function(x,pasta,real,arquivo) {
  dir.create(pasta,showWarnings=FALSE,recursive=TRUE)
  tabelas <- c("resumo","comparacao","qualidade")
  for (n in tabelas) write.csv(x[[n]],file.path(pasta,paste0(n,".csv")),row.names=FALSE,na="")
  modo <- if (real) "Dados declarados como microdados do Inep · 2023" else "DEMONSTRAÇÃO SINTÉTICA · NÃO REPRESENTA ESCOLAS REAIS"
  cmp <- x$comparacao[x$comparacao$indicador=="acumulada",]
  pos <- seq(160, by=60,length.out=nrow(cmp))
  tx <- function(x,y,s,css="") sprintf('<text x="%d" y="%d" class="%s">%s</text>',x,y,css,esc(s))
  largura <- function(p) round(5.4*p)
  svg <- c('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 850 510" role="img" aria-labelledby="t d">',
       '<title id="t">Escolas com duas ou três carências, por região</title>',
       '<desc id="d">Barras para as taxas urbana e rural. A tabela no relatório contém os valores e denominadores.</desc>',
       '<style>text{font:15px system-ui,sans-serif;fill:#183447}.h{font-weight:700;font-size:25px}.k{font-size:13px}</style>',
       '<rect width="850" height="510" rx="16" fill="#f2f7fa"/>',
       tx(25,44,"Onde duas ou três carências se acumulam?","h"),
       tx(25,70,modo,"k"),
       '<rect x="25" y="88" width="16" height="12" fill="#00796b"/>',tx(48,99,"Urbana","k"),
       '<rect x="123" y="88" width="16" height="12" fill="#225ea8"/>',tx(147,99,"Rural","k"))
  for (i in seq_len(nrow(cmp))) {
    svg <- c(svg,tx(25,pos[i]+13,cmp$regiao[i]))
    for (j in 1:2) {
      k <- c("urbana","rural")[j]; y <- pos[i]+(j-1L)*21L; p <- cmp[[k]][i]
      cor <- c("#00796b","#225ea8")[j]
      if (!is.na(p) && p>0) svg <- c(svg,sprintf('<rect x="167" y="%d" width="%d" height="15" rx="3" fill="%s"/>',y,largura(p),cor))
      svg <- c(svg,tx(174+ifelse(is.na(p),0L,largura(p)),y+12,
          ifelse(is.na(p),"n/d",paste0(fmt(p),"%")),"k"))
    }
  }
  writeLines(enc2utf8(c(svg,tx(25,480,"Denominador: escolas com resposta nos três indicadores. n/d: sem dados.","k"),"</svg>")),
             file.path(pasta,"comparacao.svg"),useBytes=TRUE)
  br <- x$resumo[x$resumo$localizacao=="Total" & x$resumo$indicador=="acumulada",]
  # Critérios de triagem explícitos: não ranquear grupos com pouca cobertura ou n pequeno.
  r <- x$resumo[x$resumo$indicador=="acumulada" & x$resumo$localizacao!="Total",]
  apto <- r[r$validos >= 30 & !is.na(r$cobertura) & r$cobertura>=90,]
  maior_pct <- head(apto[order(-apto$percentual,-apto$carencias),],1)
  maior_n <- head(apto[order(-apto$carencias,-apto$percentual),],1)
  sem <- "Nenhum grupo atingiu n ≥ 30 e cobertura ≥ 90%. Não há priorização automática."
  sinal <- function(d) paste0(d$regiao," / ",d$localizacao,": ",fmt(d$percentual),"% (",
          fmt(d$carencias,0)," de ",fmt(d$validos,0)," escolas com resposta).")
  triagem <- if (!real) "Fixture usada em testes. Nenhuma conclusão territorial." else if (!nrow(apto)) sem else
    paste0("Maior proporção: ",sinal(maior_pct)," Maior número de escolas: ",sinal(maior_n),
           " Investigue os dois sinais; volume e intensidade respondem a perguntas diferentes.")
  th <- c("Região","Localização","Indicador","Escolas","Válidas","Carência","Sem info","Taxa (%)","Cobertura (%)")
  tab <- x$resumo
  tab$indicador <- unname(indicadores[tab$indicador])
  tab$percentual <- fmt(tab$percentual); tab$cobertura <- fmt(tab$cobertura)
  trs <- apply(tab,1,function(t) paste0("<tr><th scope=\"row\">",esc(t[1]),"</th><td>",paste(esc(t[-1]),collapse="</td><td>"),"</td></tr>"))
  html <- c('<!doctype html><html lang="pt-BR"><meta charset="utf-8">',
  '<meta name="viewport" content="width=device-width,initial-scale=1"><title>Infraestrutura Escolar em R</title>',
  '<style>body{font:16px/1.55 system-ui;color:#183447;margin:2rem auto;padding:0 1rem;max-width:1050px}header{background:#edf6f8;border-radius:16px;padding:1.3rem}img{max-width:100%}a{color:#18558b}.scroll{overflow:auto}table{border-collapse:collapse;font-size:.9rem}th,td{border:1px solid #b7cbd4;padding:.45rem;text-align:left}thead{background:#edf6f8}</style>',
  '<body><header><h1>Infraestrutura Escolar em R</h1>',bloco(modo),
  bloco("Em quais grupos de escolas públicas as carências de infraestrutura se acumulam?"),"</header>",
  '<main><h2>Resultado</h2>',
  bloco(paste0("No recorte lido: ",fmt(br$escolas,0)," escolas públicas ativas; ",fmt(br$validos,0),
     " com resposta nos três itens. Entre as válidas, ",fmt(br$carencias,0)," acumulam carências.")),
  bloco(triagem),
  '<img src="comparacao.svg" alt="Comparação, por região, do percentual urbano e rural de escolas com duas ou três carências. Valores na tabela abaixo.">',
  '<h2>Indicadores e denominadores</h2><div class="scroll"><table><thead><tr>',
  paste0('<th scope="col">',th,'</th>',collapse=""),"</tr></thead><tbody>",trs,
  '</tbody></table></div><h2>Método e limites</h2>',
  bloco("Carência acumulada = pelo menos duas respostas de ausência nos três itens: água potável, esgotamento sanitário e internet. A taxa composta usa apenas escolas com os três itens respondidos; cada taxa individual usa os válidos daquele item."),
  bloco("A análise é descritiva e histórica. Não mede qualidade da água, velocidade da internet, causalidade nem substitui verificação de campo. Ausência de resposta não é ausência de infraestrutura."),
  bloco(paste0("Arquivo lido: ",esc(arquivo),". ",if(real) paste0('<a href="',fonte,'">Fonte oficial</a>.') else "Base criada para testes.")),
  '<p><a href="resumo.csv">Resumo (CSV)</a> · <a href="comparacao.csv">Comparação (CSV)</a> · <a href="qualidade.csv">Qualidade (CSV)</a></p></main></body></html>')
  writeLines(enc2utf8(html),file.path(pasta,"relatorio.html"),useBytes=TRUE)
}
