/*
Project: Retail Banking Transaction Analysis
Database: PostgreSQL
Sprint: 2 - Database Setup
Description: Database and table creation with primary
             keys, foreign keys and constraints.
*/
create database retail_banking_db;

-- 1. Parent Table: branches
CREATE TABLE branches (
    branch_id VARCHAR(10) PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(30) NOT NULL,
    region VARCHAR(30) NOT NULL,
    opening_date DATE NOT NULL,
    employee_count INT NOT NULL CHECK (employee_count > 0)
);

-- 2. Parent Table: customers
CREATE TABLE customers (
    customer_id VARCHAR(20) PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender VARCHAR(20) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(30) NOT NULL,
    customer_since DATE NOT NULL,
    kyc_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    segment VARCHAR(30) NOT NULL,
    annual_income DECIMAL(12, 2) NOT NULL,
    credit_score INT NOT NULL CHECK (credit_score BETWEEN 300 AND 900),
    is_active VARCHAR(5) NOT NULL DEFAULT 'Yes'
);

-- 3. Child Table: accounts
CREATE TABLE accounts (
    account_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL REFERENCES customers(customer_id),
    branch_id VARCHAR(10) NOT NULL REFERENCES branches(branch_id),
    account_type VARCHAR(30) NOT NULL,
    open_date DATE NOT NULL,
    close_date DATE,
    current_balance DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    interest_rate DECIMAL(5, 2) NOT NULL DEFAULT 0.00,
    overdraft_limit DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    status VARCHAR(20) NOT NULL DEFAULT 'Active'
);

-- 4. Child Table: loans
CREATE TABLE loans (
    loan_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL REFERENCES customers(customer_id),
    branch_id VARCHAR(10) NOT NULL REFERENCES branches(branch_id),
    loan_type VARCHAR(30) NOT NULL,
    principal_amount DECIMAL(15, 2) NOT NULL,
    interest_rate DECIMAL(5, 2) NOT NULL,
    tenure_months INT NOT NULL,
    disbursement_date DATE NOT NULL,
    maturity_date DATE NOT NULL,
    emi_amount DECIMAL(12, 2) NOT NULL,
    outstanding_balance DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    loan_status VARCHAR(20) NOT NULL DEFAULT 'Active',
    purpose VARCHAR(50) NOT NULL
);

-- 5. Child Table: loan_payments
CREATE TABLE loan_payments (
    payment_id VARCHAR(20) PRIMARY KEY,
    loan_id VARCHAR(20) NOT NULL REFERENCES loans(loan_id),
    payment_date DATE NOT NULL,
    scheduled_amount DECIMAL(12, 2) NOT NULL,
    paid_amount DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    principal_paid DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    interest_paid DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    penalty DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    days_late INT NOT NULL DEFAULT 0,
    payment_method VARCHAR(30) NOT NULL,
    status VARCHAR(20) NOT NULL
);

-- 6. Child Table: cards
CREATE TABLE cards (
    card_id VARCHAR(20) PRIMARY KEY,
    account_id VARCHAR(20) NOT NULL REFERENCES accounts(account_id),
    card_type VARCHAR(20) NOT NULL,
    issue_date DATE NOT NULL,
    expiry_date DATE NOT NULL,
    credit_limit DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    outstanding_balance DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    reward_points INT NOT NULL DEFAULT 0,
    is_active VARCHAR(5) NOT NULL DEFAULT 'Yes',
    network VARCHAR(30) NOT NULL
);

-- 7. Child Table: transactions
CREATE TABLE transactions (
    transaction_id VARCHAR(20) PRIMARY KEY,
    account_id VARCHAR(20) NOT NULL REFERENCES accounts(account_id),
    transaction_date DATE NOT NULL,
    transaction_time TIME NOT NULL,
    transaction_type VARCHAR(30) NOT NULL,
    amount DECIMAL(15, 2) NOT NULL,
    channel VARCHAR(30) NOT NULL,
    description VARCHAR(50),
    balance_after DECIMAL(15, 2) NOT NULL,
    status VARCHAR(20) NOT NULL
);
