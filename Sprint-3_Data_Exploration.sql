/*
Project: Retail Banking Transaction Analysis
Database: PostgreSQL
Sprint: 3 - Data Exploration
Description: Data verification and initial exploration
*/
--verifying imported data
SELECT 'branches' AS table_name, COUNT(*) AS row_count,
       (SELECT COUNT(*) FROM information_schema.columns WHERE table_name = 'branches' AND table_schema = 'public') AS col_count
FROM branches
UNION ALL
SELECT 'customers', COUNT(*),
       (SELECT COUNT(*) FROM information_schema.columns WHERE table_name = 'customers' AND table_schema = 'public')
FROM customers
UNION ALL
SELECT 'accounts', COUNT(*),
       (SELECT COUNT(*) FROM information_schema.columns WHERE table_name = 'accounts' AND table_schema = 'public')
FROM accounts
UNION ALL
SELECT 'loans', COUNT(*),
       (SELECT COUNT(*) FROM information_schema.columns WHERE table_name = 'loans' AND table_schema = 'public')
FROM loans
UNION ALL
SELECT 'loan_payments', COUNT(*),
       (SELECT COUNT(*) FROM information_schema.columns WHERE table_name = 'loan_payments' AND table_schema = 'public')
FROM loan_payments
UNION ALL
SELECT 'cards', COUNT(*),
       (SELECT COUNT(*) FROM information_schema.columns WHERE table_name = 'cards' AND table_schema = 'public')
FROM cards
UNION ALL
SELECT 'transactions', COUNT(*),
       (SELECT COUNT(*) FROM information_schema.columns WHERE table_name = 'transactions' AND table_schema = 'public')
FROM transactions;

select * from customers;
select * from branches;
select * from accounts;
select * from loans;
select * from loan_payments;
select * from cards;
select * from transactions;

--SPRINT 3
--What is the total number of customers?
select count(*) as total_customers from customers;

--What is the total number of accounts?
select count(*) as total_accounts from accounts;

--What are the different account types available?
select distinct account_type from accounts;

--How many customers are currently active?
select count(*) as no_of_active_customers from customers where is_active = 'Yes';

--What are the different transaction types available?
select distinct transaction_type from transactions;

--What is the total amount of completed transactions?
select count(*) as completed_transactions, sum(amount) as total_completed_amount from transactions where status ='Completed';

--What are the different loan types available?
select distinct loan_type from loans;

--What is the total number of loans?
select count(*) as total_loans from loans;

--What are the different card types available?
select card_type from cards group by card_type;

--What is the total outstanding loan balance?
select sum(outstanding_balance) as total_outstanding_loan_balance from loans;

