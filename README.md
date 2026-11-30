# Aulas de SQL — Canal Debs B

Material das aulas de SQL do canal **Debs B**. Cada aula tem os seus próprios arquivos:

| Aula | Onde está | Banco |
|---|---|---|
| 1. Introdução ao SQL para Ciência de Dados | nesta página e na raiz do repositório (`hr_setup.sql`, `live_queries.sql`, `exercicios_praticos.sql`) | PostgreSQL |
| 2. SQL na Prática — Saúde dos Dados | pasta [`qualidade-dados/`](qualidade-dados/) | DuckDB, dentro do Jupyter |

---

## Aula 1 — Introdução ao SQL para Ciência de Dados

Bem-vindo ao repositório de acompanhamento da aula de **SQL para Ciência de Dados**. Aqui você encontrará todos os códigos e o banco de dados de exemplo utilizados no vídeo para que possa praticar em sua própria máquina.

### Pré-requisitos

Para acompanhar esta aula, você precisará de:
1. **PostgreSQL** instalado em sua máquina (ou um container Docker do PostgreSQL).
2. Um cliente SQL como **pgAdmin**, **DBeaver** ou a extensão de SQL do **VS Code**.

### Como Configurar o Banco de Dados

Nesta aula, usamos um banco de dados tradicional de Recursos Humanos (RH) contendo tabelas de `employees` (funcionários) e `departments` (departamentos).

1. Abra seu cliente SQL e conecte-se ao seu servidor PostgreSQL.
2. Crie um novo banco de dados (por exemplo, `rh_empresa`).
3. Abra o arquivo `hr_setup.sql` localizado neste repositório.
4. Execute o script completo. Ele criará as tabelas e inserirá todos os dados falsos (incluindo casos extremos que testaremos na aula).

### Exercícios da Aula

O arquivo `live_queries.sql` contém todo o código que construímos ao vivo durante a aula. Ele é progressivo e cobre:

* **Parte 1:** Fundamentos (SELECT, WHERE)
* **Parte 2:** Agregações (GROUP BY, HAVING)
* **Parte 3:** A Mecânica dos Joins (INNER, LEFT)
* **Parte 4:** Self Joins (Encontrando Gerentes)
* **Parte 5:** Otimização e Legibilidade (CTEs)
* **Parte 6:** Funções de Janela Analíticas (Window Functions)

Recomendo que você tente escrever as consultas no seu cliente SQL antes de olhar as respostas no arquivo!

### Exercícios de Entrevista

O arquivo `exercicios_praticos.sql` traz 8 questões no estilo das entrevistas de empresas de tecnologia, do fácil ao difícil, usando o mesmo banco de RH. Cada questão tem um espaço para a sua resposta e, logo abaixo, a solução comentada.

### Dica de Eficiência

Evite usar `SELECT *` em ambientes de produção com bancos de dados massivos. Sempre especifique as colunas que você precisa para otimizar o tempo de execução e a transferência de dados. Discutimos mais dicas de otimização na última seção do vídeo!

---

## Aula 2 — SQL na Prática: Saúde dos Dados

A continuação da aula 1. Com 582 mil corridas reais de táxi de Nova York, usamos as mesmas ferramentas (`GROUP BY`, `JOIN`, CTE, `CASE WHEN`, funções de janela) para montar checagens diárias de saúde dos dados, achar os seis dias em que a carga deu errado e reprocessar o mês.

Tudo está na pasta [`qualidade-dados/`](qualidade-dados/), com o passo a passo no [README da aula](qualidade-dados/README.md).
