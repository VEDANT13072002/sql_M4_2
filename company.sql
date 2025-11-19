
CREATE DATABASE company;
USE company;

CREATE TABLE employees (
    employee_id INT AUTO_INCREMENT PRIMARY KEY, 
    name VARCHAR(100),
    position VARCHAR(100), 
    salary DECIMAL(10, 2), 
    hire_date DATE
);

CREATE TABLE employees_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT,
    name VARCHAR(100),
    position VARCHAR(100),
    salary DECIMAL(10,2),
    hire_date DATE,
    action_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE action_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    employee_id INT,
    action_type VARCHAR(50),
    action_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //
CREATE TRIGGER trg_insert_audit
AFTER INSERT ON employees
FOR EACH ROW
BEGIN
    INSERT INTO employees_audit (employee_id, name, position, salary, hire_date)
    VALUES (NEW.employee_id, NEW.name, NEW.position, NEW.salary, NEW.hire_date);
END //
DELIMITER ;

DELIMITER //
CREATE TRIGGER trg_log_insert
AFTER INSERT ON employees
FOR EACH ROW
BEGIN
    INSERT INTO action_log (employee_id, action_type)
    VALUES (NEW.employee_id, 'INSERT');
END //
DELIMITER ;

DELIMITER //
CREATE PROCEDURE add_employee(
    IN p_name VARCHAR(100),
    IN p_position VARCHAR(100),
    IN p_salary DECIMAL(10,2),
    IN p_hire_date DATE
)
BEGIN
    INSERT INTO employees (name, position, salary, hire_date)
    VALUES (p_name, p_position, p_salary, p_hire_date);

    INSERT INTO action_log (employee_id, action_type)
    VALUES (LAST_INSERT_ID(), 'INSERT');
END //
DELIMITER ;

INSERT INTO employees (name, position, salary, hire_date) VALUES 
('John Doe','Software Engineer',80000,'2022-01-15'),
('Jane Smith','Project Manager',90000,'2021-05-22'),
('Alice Johnson','UX Designer',75000,'2023-03-01');

CALL add_employee('Rahul Verma', 'Data Analyst', 65000.00, '2024-02-10');
