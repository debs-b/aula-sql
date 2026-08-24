-- Script de Configuração do Banco de Dados de RH
-- Compatível com PostgreSQL

-- 1. Criação das Tabelas
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS departments CASCADE;

CREATE TABLE departments (
    department_id SERIAL PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    location VARCHAR(100)
);

CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    department_id INT,
    manager_id INT,
    hire_date DATE NOT NULL,
    salary NUMERIC(10, 2),
    CONSTRAINT fk_department FOREIGN KEY (department_id) REFERENCES departments(department_id) ON DELETE SET NULL,
    CONSTRAINT fk_manager FOREIGN KEY (manager_id) REFERENCES employees(employee_id) ON DELETE SET NULL
);

-- 2. Inserção de Dados
-- Departamentos (Nota: 'Operations' não tem funcionários para demonstração de LEFT JOIN)
INSERT INTO departments (department_id, department_name, location) VALUES
(1, 'Executive', 'New York'),
(2, 'Engineering', 'San Francisco'),
(3, 'Data Science', 'San Francisco'),
(4, 'Marketing', 'London'),
(5, 'Human Resources', 'New York'),
(6, 'Operations', 'Chicago'); -- Caso extremo: Sem funcionários neste departamento

-- Funcionários
-- Caso extremo: CEO não tem gerente (manager_id é NULL)
INSERT INTO employees (employee_id, first_name, last_name, department_id, manager_id, hire_date, salary) VALUES
(1, 'Alice', 'Smith', 1, NULL, '2015-01-15', 250000.00), -- CEO
(2, 'Bob', 'Johnson', 2, 1, '2016-03-22', 180000.00),     -- VP Engineering
(3, 'Charlie', 'Williams', 3, 1, '2017-08-10', 190000.00),  -- VP Data
(4, 'Diana', 'Brown', 4, 1, '2018-11-05', 160000.00),       -- VP Marketing
(5, 'Evan', 'Jones', 5, 1, '2019-02-14', 150000.00),        -- VP HR
(6, 'Fiona', 'Garcia', 2, 2, '2019-05-20', 140000.00),      -- Engineering Manager
(7, 'George', 'Martinez', 2, 6, '2020-01-12', 120000.00),   -- Software Engineer
(8, 'Hannah', 'Rodriguez', 2, 6, '2020-06-30', 115000.00),  -- Software Engineer
(9, 'Ian', 'Lee', 2, 6, '2021-09-01', 105000.00),           -- Junior Engineer
(10, 'Julia', 'Perez', 3, 3, '2018-04-18', 160000.00),      -- Lead Data Scientist
(11, 'Kevin', 'White', 3, 10, '2021-11-23', 135000.00),     -- Data Scientist
(12, 'Laura', 'Harris', 3, 10, '2022-02-28', 125000.00),    -- Data Analyst
(13, 'Mike', 'Clark', 4, 4, '2019-10-15', 110000.00),       -- Marketing Manager
(14, 'Nina', 'Lewis', 4, 13, '2021-07-07', 85000.00),       -- Marketing Specialist
(15, 'Oscar', 'Walker', 5, 5, '2020-03-11', 95000.00),      -- HR Manager
(16, 'Paula', 'Hall', 5, 15, '2022-09-19', 75000.00),       -- Recruiter
(17, 'Quinn', 'Allen', 2, 6, '2023-01-05', 95000.00),       -- Junior Engineer
(18, 'Rachel', 'Young', 3, 10, '2023-04-11', 110000.00),    -- Data Analyst
(19, 'Sam', 'King', 4, 13, '2023-08-21', 82000.00),         -- Marketing Specialist
(20, 'Tom', 'Wright', 2, 2, '2018-12-01', 150000.00),       -- Principal Engineer
(21, 'Uma', 'Lopez', NULL, 1, '2024-01-10', 100000.00);     -- Caso extremo: Nova contratação sem departamento ainda

-- Ajustar as sequências para evitar conflitos em futuras inserções
SELECT setval('departments_department_id_seq', (SELECT MAX(department_id) FROM departments));
SELECT setval('employees_employee_id_seq', (SELECT MAX(employee_id) FROM employees));
