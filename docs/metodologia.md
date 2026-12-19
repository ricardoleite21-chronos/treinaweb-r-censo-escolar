# Metodologia e controle de qualidade

**Fonte:** [Censo Escolar da Educação Básica 2023, Inep](https://www.gov.br/inep/pt-br/acesso-a-informacao/dados-abertos/microdados/censo-escolar). O arquivo esperado é `microdados_ed_basica_2023.csv`, dentro do ZIP oficial, separado por ponto e vírgula e codificado em Latin-1. A referência de campos é a planilha de dicionário que acompanha a distribuição.

## Recorte e dicionário mínimo

| Campo | Uso |
| --- | --- |
| `NU_ANO_CENSO` | Validação de que todas as observações são de 2023. |
| `CO_ENTIDADE` | Chave de escola; vazio, formato incorreto ou duplicidade no recorte interrompem a execução. |
| `CO_REGIAO` | 1 Norte, 2 Nordeste, 3 Sudeste, 4 Sul, 5 Centro-Oeste. |
| `TP_LOCALIZACAO` | 1 urbana; 2 rural. |
| `TP_DEPENDENCIA` | 1 federal, 2 estadual e 3 municipal; privada fica fora. |
| `TP_SITUACAO_FUNCIONAMENTO` | Apenas código 1, em atividade. |
| `IN_AGUA_POTAVEL` | 0 indica que a escola não fornece água potável. |
| `IN_ESGOTO_INEXISTENTE` | 1 indica que não há esgotamento sanitário. Não confundir com ausência de rede pública. |
| `IN_INTERNET` | 0 indica que a escola não tem acesso à internet. |

## Indicadores e interpretação

- **Por item:** número de ausências registradas dividido pelo número de respostas válidas no item. Exibe também total e sem informação.
- **Carência acumulada:** pelo menos duas ausências entre os três itens, somente entre escolas com os três itens válidos. Não é um índice oficial do Inep. A tabela permite identificar cobertura baixa e viés de seleção.
- **Diferença rural–urbana:** taxa rural menos urbana, em pontos percentuais, para a mesma região e o mesmo indicador. Subtrai-se antes de arredondar. Não é estimativa de efeito causal.
- **Triagem:** no relatório real, a prioridade traz dois sinais separados: maior proporção e maior contagem de carências acumuladas. Para essa ordenação exploratória, só entram grupos com ≥ 30 escolas com resposta e ≥ 90% de cobertura. Esses limiares são operacionais, não testes estatísticos. Percentuais de todos os grupos continuam disponíveis. Escassez de respostas deve motivar uma checagem de qualidade, não uma imputação automática.
- Antes de uma decisão de investimento, confirme dados recentes na gestão local e verifique se os grupos têm composições de rede e contexto comparáveis.

## O que foi verificado

Testes executados em webR sobre uma fixture sintética: recortes, chaves, dicionário, polaridade dos indicadores, ausências, denominadores, diferença em pontos percentuais e geração dos cinco resultados. O workflow automatizado está configurado para R nativo no GitHub, mas nenhum status remoto é reivindicado. O ZIP do Inep não é empacotado com o projeto. Nenhum resultado nacional é inferido da fixture.
