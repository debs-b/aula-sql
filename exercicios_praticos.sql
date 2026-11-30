-- ==========================================
-- 8 EXERCÍCIOS DE ENTREVISTA (ESTILO FAANG)
-- ==========================================
-- Este arquivo contém 8 questões clássicas de entrevistas em empresas de tecnologia 
-- (Amazon, Meta, Google, etc.), adaptadas para o nosso banco de dados de RH.
-- Tente resolver antes de olhar as respostas!

-- ---------------------------------------------------------
-- Q1. (Fácil - Estilo Amazon) Filtragem e Junção Básica
-- Pergunta: Liste o nome, sobrenome e nome do departamento de todos os 
-- funcionários que foram contratados após 1º de Janeiro de 2020 e 
-- ganham mais de $100.000.
-- ---------------------------------------------------------
-- Explicação: Testa sua habilidade básica de juntar tabelas e aplicar filtros de data e valor.
/* SUA RESPOSTA AQUI */

-- SOLUÇÃO:
SELECT e.first_name, e.last_name, d.department_name
FROM employees e
JOIN departments d ON e.department_id = d.department_id
WHERE e.hire_date > '2020-01-01' 
  AND e.salary > 100000;


-- ---------------------------------------------------------
-- Q2. (Fácil - Estilo LinkedIn) Identificando Dados Ausentes
-- Pergunta: A empresa quer fechar departamentos que não têm nenhum funcionário 
-- alocado. Escreva uma query para encontrar o nome desses departamentos.
-- ---------------------------------------------------------
-- Explicação: Clássica armadilha de entrevista. Exige um LEFT JOIN ou um NOT IN.
/* SUA RESPOSTA AQUI */

-- SOLUÇÃO:
SELECT d.department_name
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
WHERE e.employee_id IS NULL;


-- ---------------------------------------------------------
-- Q3. (Médio - Estilo Meta/Facebook) Self-Join Clássico
-- Pergunta: Escreva uma query para encontrar funcionários que ganham 
-- um salário MAIOR do que o de seus gerentes diretos.
-- Resultado esperado: NENHUMA linha. Nesta empresa, ninguém ganha mais
-- do que o próprio gerente.
-- ---------------------------------------------------------
-- Explicação: Uma das perguntas mais frequentes. Exige juntar a tabela de funcionários com ela mesma (Self Join).
-- Resultado vazio também é resposta! Para conferir se a sua query funciona,
-- troque o > por < e veja aparecerem os 20 pares funcionário/gerente.
/* SUA RESPOSTA AQUI */

-- SOLUÇÃO:
SELECT e.first_name AS employee_name, e.salary AS employee_salary, 
       m.first_name AS manager_name, m.salary AS manager_salary
FROM employees e
JOIN employees m ON e.manager_id = m.employee_id
WHERE e.salary > m.salary;


-- ---------------------------------------------------------
-- Q4. (Médio - Estilo Uber) Agregação com CTE
-- Pergunta: Qual é a diferença entre o salário de cada funcionário e a 
-- média salarial do seu departamento?
-- ---------------------------------------------------------
-- Explicação: Testa sua capacidade de usar agregações complexas ou Subqueries/CTEs 
-- para comparar um valor individual com uma métrica de grupo.
/* SUA RESPOSTA AQUI */

-- SOLUÇÃO (Usando Window Functions para maior eficiência):
SELECT 
    first_name,
    salary,
    ROUND(AVG(salary) OVER(PARTITION BY department_id), 2) AS dept_avg_salary,
    salary - ROUND(AVG(salary) OVER(PARTITION BY department_id), 2) AS salary_difference
FROM employees;


-- ---------------------------------------------------------
-- Q5. (Médio - Estilo Apple) Agregação Condicional
-- Pergunta: Liste o nome do departamento e o total gasto em salários, mas 
-- APENAS para departamentos onde o gasto total seja superior a $300.000.
-- ---------------------------------------------------------
-- Explicação: Testa se você sabe a diferença entre WHERE (filtra linhas) 
-- e HAVING (filtra grupos após a agregação).
/* SUA RESPOSTA AQUI */

-- SOLUÇÃO:
SELECT d.department_name, SUM(e.salary) AS total_payroll
FROM employees e
JOIN departments d ON e.department_id = d.department_id
GROUP BY d.department_name
HAVING SUM(e.salary) > 300000;


-- ---------------------------------------------------------
-- Q6. (Difícil - Estilo Google) Window Function - Top N por Categoria
-- Pergunta: Escreva uma query para encontrar os 3 funcionários mais bem pagos 
-- em CADA departamento. Inclua empates.
-- ---------------------------------------------------------
-- Explicação: Pergunta "Final Boss" de SQL. Você DEVE usar DENSE_RANK(). 
-- GROUP BY não funciona aqui porque queremos manter os nomes dos funcionários.
-- Nesta base não há salários empatados dentro de um mesmo departamento, então
-- DENSE_RANK(), RANK() e ROW_NUMBER() devolvem as mesmas 13 linhas. Em uma
-- entrevista, espere a pergunta seguinte: "e se dois salários empatarem?"
/* SUA RESPOSTA AQUI */

-- SOLUÇÃO:
WITH RankedSalaries AS (
    SELECT 
        d.department_name,
        e.first_name,
        e.salary,
        DENSE_RANK() OVER(PARTITION BY e.department_id ORDER BY e.salary DESC) AS rank
    FROM employees e
    JOIN departments d ON e.department_id = d.department_id
)
SELECT department_name, first_name, salary
FROM RankedSalaries
WHERE rank <= 3;


-- ---------------------------------------------------------
-- Q7. (Difícil - Estilo Netflix) Proporção Total (Métricas Analíticas)
-- Pergunta: Calcule qual porcentagem da folha de pagamento total da empresa 
-- cada departamento consome.
-- Resultado esperado: 5 departamentos que somam 96,34%, e não 100%.
-- ---------------------------------------------------------
-- Explicação: Exige calcular um total global e cruzá-lo com um total agrupado.
-- Os 3,66% que faltam são da Uma Lopez ($100.000), contratada sem departamento:
-- o JOIN com departments descarta a linha dela, mas o salário dela entra no
-- total da empresa (CompanyTotal).
/* SUA RESPOSTA AQUI */

-- SOLUÇÃO:
WITH DeptTotals AS (
    SELECT department_id, SUM(salary) AS dept_total
    FROM employees
    GROUP BY department_id
),
CompanyTotal AS (
    SELECT SUM(salary) AS global_total FROM employees
)
SELECT 
    d.department_name,
    dt.dept_total,
    ROUND((dt.dept_total / ct.global_total) * 100, 2) AS percentage_of_total
FROM DeptTotals dt
JOIN departments d ON dt.department_id = d.department_id
CROSS JOIN CompanyTotal ct;


-- ---------------------------------------------------------
-- Q8. (Difícil - Estilo Empresa Quant/Finanças) Funções Estatísticas
-- Pergunta: Encontre a MEDIANA do salário por departamento 
-- (não a média, a mediana).
-- ---------------------------------------------------------
-- Explicação: Funções estatísticas avançadas no PostgreSQL. Testa conhecimento 
-- sobre agrupamentos ordenados (WITHIN GROUP).
/* SUA RESPOSTA AQUI */

-- SOLUÇÃO:
SELECT 
    d.department_name,
    PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY e.salary) AS median_salary
FROM employees e
JOIN departments d ON e.department_id = d.department_id
GROUP BY d.department_name;
