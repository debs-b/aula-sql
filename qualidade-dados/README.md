# SQL na Prática — Saúde dos Dados

Material da aula prática de **SQL** do canal **Debs B**, a continuação de *Banco de Dados e
SQL* (a [aula 1](../README.md), na raiz deste repositório). Lá aprendemos a escrever consultas; aqui usamos as mesmas ferramentas (`GROUP BY`,
`JOIN`, CTE, `CASE WHEN`, funções de janela) para responder a uma pergunta que todo time de
dados escuta um dia: **"esse número está certo?"**

**O cenário:** um job carrega todo dia, às 6h, o arquivo com as corridas de táxi do dia
anterior, e um dashboard de receita se atualiza sozinho. Num mês, **seis dias** dão errado.
Com SQL, montamos checagens diárias de saúde dos dados, uma tabela de resultados, um painel
e um relatório de plantão — e depois consertamos a carga e reprocessamos o mês.

**Dataset:** [nyc-taxi-green-dec-2016](https://www.openml.org/d/42729) (OpenML 42729) — 582
mil corridas reais dos táxis verdes de Nova York em dezembro de 2016, publicadas pela
[TLC](https://www.nyc.gov/site/tlc/about/tlc-trip-record-data.page). O ambiente em volta
(arquivos diários, job de carga e incidentes) é simulado pelo `simulation.py`.

Duração: cerca de 1h30, com quatro exercícios.

## Estrutura da pasta

Todos os arquivos desta aula ficam em `qualidade-dados/`:

| Arquivo | O que é |
|---|---|
| `qualidade_dados_completo.ipynb` | o notebook finalizado, com todo o código e saídas |
| `qualidade_dados_aula.ipynb` | a versão estudante: sem saídas e com os exercícios em branco |
| `simulation.py` | o sistema de origem e o agendador simulados. **Não abra antes da aula**: os incidentes estão escritos nele |
| `sql/` | as duas consultas "de produção" (métricas diárias e checagens), lidas pelo notebook no reprocessamento |

## Como usar (VSCode)

Na raiz do repositório:

```bash
pip install -r qualidade-dados/requirements.txt
```

1. Abra a pasta do repositório (`aula-sql`) no VSCode e aceite as extensões recomendadas
   (Python, Jupyter e Rainbow CSV, para ler os arquivos diários).
2. Abra `qualidade-dados/qualidade_dados_aula.ipynb`, escolha o kernel do Python onde
   instalou os pacotes e rode célula por célula.

Nenhum dado fica no repositório. Na primeira execução, o notebook baixa o dataset do OpenML
(uns 6 MB, cerca de um minuto; depois fica em cache) e cria a pasta `qualidade-dados/data/`
com os arquivos diários (`data/deliveries/`) e o banco (`data/warehouse.duckdb`). A pasta é
recriada a cada execução e fica fora do git.

## O banco: DuckDB

O **DuckDB** é um banco analítico que instala com `pip` e roda dentro do notebook, sem
servidor. O dialeto é muito parecido com o PostgreSQL usado na aula de SQL: todas as
consultas de análise e de checagem do notebook rodam sem mudança no PostgreSQL 16 e dão os
mesmos resultados (conferimos uma a uma). O que é exclusivo do DuckDB está avisado no
notebook: `read_csv` no job de carga (no PostgreSQL, `COPY ... FROM`) e a leitura de um
DataFrame do pandas como tabela.

## Cola: padrões de SQL para saúde dos dados

| Pergunta | Padrão |
|---|---|
| O dia sem dados sumiu do `GROUP BY` | calendário (`generate_series`) + `LEFT JOIN` + `COUNT(coluna)` |
| Tem linha duplicada? | `COUNT(*) - COUNT(DISTINCT id)`; `GROUP BY id HAVING COUNT(*) > 1` |
| Quantos % de nulos? | `100.0 * AVG(CASE WHEN col IS NULL THEN 1 ELSE 0 END)` |
| Algum valor impossível? | `SUM(CASE WHEN <regra violada> THEN 1 ELSE 0 END)`, com tolerância |
| O dia chegou inteiro? | `COUNT(DISTINCT EXTRACT(HOUR FROM ts))` |
| O que é normal para hoje? | *self-join* com os 7 dias anteriores + `percentile_cont(0.5) WITHIN GROUP (ORDER BY ...)` (mediana) |
| Quem é a cópia extra? | `ROW_NUMBER() OVER (PARTITION BY id ORDER BY loaded_at)` |
| Como recarregar sem duplicar? | `BEGIN; DELETE` do dia; `INSERT` do arquivo; `COMMIT` (carga idempotente) |

## Para ir além

- [Documentação do DuckDB](https://duckdb.org/docs/stable/)
- [Funções de agregação do PostgreSQL 16](https://www.postgresql.org/docs/16/functions-aggregate.html),
  incluindo `percentile_cont`
- [dbt: data tests](https://docs.getdbt.com/docs/build/data-tests) (`unique`, `not_null`,
  `accepted_values`, `relationships`) e
  [`dbt source freshness`](https://docs.getdbt.com/reference/commands/source)
- [Jupyter no VSCode](https://code.visualstudio.com/docs/datascience/jupyter-notebooks)
