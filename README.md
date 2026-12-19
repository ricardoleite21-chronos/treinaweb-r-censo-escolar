![Infraestrutura Escolar em R: estudo autoral de ciência de dados](docs/assets/header.svg)

[![Linguagem: R](docs/assets/badge-r.svg)](R/)
[![Fonte: Inep 2023](docs/assets/badge-fonte.svg)](https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/microdados/censo-escolar)
[![Formação: TreinaWeb](docs/assets/badge-treinaweb.svg)](https://www.treinaweb.com.br/certificado/RMMRB84SUXPF)
[![Validação: testes locais](docs/assets/badge-qa.svg)](tests/)
[![Relatório: demonstração](docs/assets/badge-demo.svg)](docs/demo/)

# Infraestrutura Escolar em R

**Quais grupos de escolas públicas concentram duas ou mais carências de infraestrutura, e quanto muda a proporção entre escolas rurais e urbanas da mesma região?**

O estudo compara água potável, esgotamento sanitário e acesso à internet no Censo Escolar 2023. Para priorizar uma investigação, separa **intensidade** (proporção de escolas com carências) de **volume** (número de escolas afetadas). Região com maior taxa não é necessariamente a que concentra mais escolas afetadas.

## Gráfico e resultados

**A execução com os microdados oficiais está pendente.** O portal do Inep lista a base de 2023, mas o servidor de download retornou erro durante a validação. O gráfico abaixo demonstra o formato da entrega com uma base de teste, não resultados sobre as escolas brasileiras.

![Exemplo sintético do gráfico urbano e rural de carências acumuladas; os percentuais não correspondem a escolas reais.](docs/demo/comparacao.svg)

Abra [o relatório de demonstração](docs/demo/relatorio.html) em um navegador após extrair o repositório. A [tabela da demonstração](docs/demo/resumo.csv) mostra numeradores, denominadores e cobertura. A execução oficial gera os mesmos arquivos com o recorte real.

## Como reproduzir

Pré-requisito: **R 4.2+**. Não são necessários pacotes adicionais. Execute na raiz do repositório.

```bash
# Conferir a lógica sem internet ou dados externos:
Rscript tests/test.R
Rscript run.R --teste tests/fixture.csv

# Rodar com o ZIP oficial em disco (também aceita o CSV extraído):
Rscript run.R --inep "caminho/microdados_censo_escolar_2023.zip"

# Ou baixar do Inep e executar em uma etapa:
Rscript run.R --inep baixar
```

Se o download automático falhar, tente o ZIP de 2023 pelo [portal do Inep](https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/microdados/censo-escolar) e use o comando com o caminho local. Abra `saidas/inep/relatorio.html` após a análise. Saídas: gráfico SVG, resumo por recorte, diferença rural–urbana em pontos percentuais e auditoria do volume. Os dados brutos não são versionados.

## Método em um minuto

1. Uma linha por escola pública em atividade, validada pelo código da instituição.
2. Cada indicador usa o total de escolas com resposta naquele item. A métrica combinada exige resposta nos três itens.
3. A comparação rural–urbana é feita **dentro da mesma região**. O relatório mostra o tamanho e a cobertura do grupo antes de sinalizar possíveis prioridades.
4. Resultados são históricos e descritivos. Não atribuem causa, não medem qualidade do serviço e não substituem confirmação local.

[Veja o dicionário mínimo, as regras de qualidade e os critérios de triagem.](docs/metodologia.md)

## Relação com a formação

Projeto **autoral**, inspirado na formação **Cientista de Dados** da TreinaWeb. Não é trabalho oficial do curso e não pressupõe que a grade de 2021 seja igual à atual.

| Competência aplicada | Evidência no projeto |
| --- | --- |
| Lógica de programação e fundamentos de R | Funções, validações e testes |
| Obtenção e tratamento de dados | Leitura do ZIP/CSV e controle de ausências |
| Ciência de dados e análise exploratória | Construção dos indicadores e comparação territorial |
| Visualização e comunicação | Gráfico acessível, tabela e relatório executivo |

Classificação, regressão e agrupamento não entram como obrigação de grade: a pergunta desta versão é descritiva.
