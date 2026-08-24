-- SQL para Entrevistas de Ciência de Dados: Exercícios Práticos

-- 1. SELECT e WHERE Básico
-- Objetivo: Encontrar todos os engenheiros de software (e funções relacionadas) na Engenharia (department_id = 2) ganhando mais de 110k
SELECT 
    first_name, 
    last_name, 
    salary
FROM employees
WHERE department_id = 2 
  AND salary > 110000;

-- 2. GROUP BY e HAVING
-- Objetivo: Encontrar departamentos com um salário médio superior a 120k
SELECT 
    department_id,
    ROUND(AVG(salary), 2) AS avg_salary,
    COUNT(employee_id) AS num_employees
FROM employees
GROUP BY department_id
HAVING AVG(salary) > 120000
ORDER BY avg_salary DESC;

-- 3. INNER JOIN vs LEFT JOIN
-- Objetivo 1: INNER JOIN para obter nomes de funcionários com os nomes de seus departamentos (ignora funcionários sem departamentos)
SELECT 
    e.first_name, 
    e.last_name, 
    d.department_name
FROM employees e
INNER JOIN departments d ON e.department_id = d.department_id;

-- Objetivo 2: LEFT JOIN para encontrar departamentos SEM funcionários (Operations)
SELECT 
    d.department_name, 
    COUNT(e.employee_id) AS employee_count
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_name
HAVING COUNT(e.employee_id) = 0;

-- 4. Self Joins (Junções na Mesma Tabela)
-- Objetivo: Encontrar os nomes dos funcionários e os nomes de seus gerentes diretos
SELECT 
    e.first_name || ' ' || e.last_name AS employee_name,
    m.first_name || ' ' || m.last_name AS manager_name
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.employee_id;
-- Nota: LEFT JOIN garante que não percamos a CEO, que não tem gerente!

-- 5. CTEs (Common Table Expressions)
-- Objetivo: Encontrar o custo total de compensação para o departamento de Ciência de Dados usando uma CTE
WITH DepartmentCosts AS (
    SELECT 
        d.department_name,
        SUM(e.salary) AS total_salary_cost
    FROM employees e
    JOIN departments d ON e.department_id = d.department_id
    GROUP BY d.department_name
)
SELECT 
    department_name, 
    total_salary_cost
FROM DepartmentCosts
WHERE department_name = 'Data Science';

-- 6. Window Functions (Funções de Janela)
-- Objetivo: Classificar os funcionários por salário dentro de seus respectivos departamentos, encontrando os maiores salários por departamento
SELECT 
    e.first_name,
    e.last_name,
    d.department_name,
    e.salary,
    RANK() OVER(
        PARTITION BY e.department_id 
        ORDER BY e.salary DESC
    ) AS salary_rank
FROM employees e
LEFT JOIN departments d ON e.department_id = d.department_id;

