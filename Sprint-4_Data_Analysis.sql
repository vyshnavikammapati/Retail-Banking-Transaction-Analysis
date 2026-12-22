--SPRINT 4
--4.1

--how many customers are in each segment, plus their average annual_income and average credit_score
select segment,count(*) as total_customers,
			round(avg(annual_income),2) as avg_annual_income, 
			round(avg(credit_score),2) as avg_credit_score 
	from customers group by segment
	order by total_customers desc; 

--Find out which age groups and genders make up the bank's customer base.
WITH reference_date AS (
    SELECT MAX(transaction_date) AS as_of_date FROM transactions),
customer_age AS (SELECT customer_id,gender,EXTRACT(YEAR FROM AGE(r.as_of_date, c.date_of_birth))::INT AS age
    FROM customers c
    CROSS JOIN reference_date r
)
SELECT
    CASE
		WHEN age BETWEEN 18 AND 25 THEN '18-25'
        WHEN age BETWEEN 26 AND 35 THEN '26-35'
        WHEN age BETWEEN 36 AND 45 THEN '36-45'
        WHEN age BETWEEN 46 AND 60 THEN '46-60'
        WHEN age > 60 THEN 'Above 60' 
		ELSE 'Under 18'
    END AS age_group,
    gender,
    COUNT(*) AS total_customers
FROM customer_age
GROUP BY age_group, gender
ORDER BY age_group, gender;


--Customer state and city.
SELECT
    state,
    city,
    COUNT(*) AS city_customers,
    SUM(COUNT(*)) OVER (PARTITION BY state) AS state_total_customers
FROM customers
GROUP BY state, city
ORDER BY state_total_customers DESC, city_customers DESC;

--customer activity and kyc status
SELECT 
    segment,
    kyc_status,
    is_active,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY segment), 2) AS pct_within_segment
FROM customers
GROUP BY segment, kyc_status, is_active
ORDER BY segment, customer_count DESC;

--customer tenure
WITH reference_date AS (
    SELECT MAX(transaction_date) AS as_of_date FROM transactions
),
customer_tenure AS (
    SELECT 
        c.customer_id,
        c.annual_income,
        c.credit_score,
        c.is_active,
        EXTRACT(YEAR FROM AGE(r.as_of_date, c.customer_since))::INT AS tenure_years
    FROM customers c
    CROSS JOIN reference_date r
)
SELECT 
    CASE 
        WHEN tenure_years BETWEEN 0 AND 2 THEN '0-2 Years (New)'
        WHEN tenure_years BETWEEN 3 AND 5 THEN '3-5 Years (Growing)'
        WHEN tenure_years BETWEEN 6 AND 10 THEN '6-10 Years (Established)'
        ELSE 'Above 10 Years (Loyal)'
    END AS tenure_group,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN is_active = 'Yes' THEN 1 ELSE 0 END) AS active_customers,
    ROUND(AVG(annual_income), 2) AS avg_annual_income,
    ROUND(AVG(credit_score), 0) AS avg_credit_score
FROM customer_tenure
GROUP BY tenure_group
ORDER BY MIN(tenure_years);

------4.2 Understand Account Usage and Branch Activity-----

--Account Types, Statuses, Balances & Interest Rates
select account_type,status,count(*) as total_accounts ,
				sum(current_balance) as total_balance ,
				round(avg(current_balance),2) as avg_balance,
				round(avg(interest_rate),2) as avg_interest_rate from accounts
				group by account_type,status order by account_type,total_balance desc;

--Multi-Account Ownership Across Customers
with customers_accounts as (select c.customer_id,c.is_active,count(a.account_id) as account_count,
									 coalesce(sum(a.current_balance),0) as total_customer_balance
									 from customers c
									 left join accounts a
									 on c.customer_id=a.customer_id
									 group by c.customer_id,c.is_active)
SELECT 
    account_count AS accounts_held,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN is_active = 'Yes' THEN 1 ELSE 0 END) AS active_customers,
    ROUND(AVG(total_customer_balance), 2) AS avg_total_balance
FROM customers_accounts
GROUP BY account_count
ORDER BY account_count;

--Branch Performance & Efficiency Ranking
select * from branches;
select b.branch_id,b.branch_name,b.city,b.region,b.employee_count,count(a.account_id) as total_accounts,
		sum(case when a.status='Active' then 1 else 0 end) as active_accounts,
		coalesce(sum(a.current_balance),0) as total_deposits,
		round(coalesce(sum(a.current_balance),0)/b.employee_count,2) as avg_employee_deposit,
		rank()over(order by coalesce(sum(a.current_balance),0) desc) as deposit_rank
from branches b
left join accounts a on b.branch_id=a.branch_id
group by b.branch_id,b.branch_name,b.city,b.region,b.employee_count
order by deposit_rank;

--Regional Rollup
SELECT 
    b.region,
    COUNT(DISTINCT b.branch_id) AS total_branches,
    COUNT(a.account_id) AS total_accounts,
    COALESCE(SUM(a.current_balance), 0) AS total_deposits,
    ROUND(AVG(a.current_balance), 2) AS avg_account_balance
FROM branches b
LEFT JOIN accounts a ON b.branch_id = a.branch_id
GROUP BY b.region
ORDER BY total_deposits DESC;

---4.3 Analyze Transaction Patterns---

--Transaction Types, Statuses & Amounts
select transaction_type,status,count(*) as total_transactions,
			sum(count(*)) over(partition by transaction_type) as total_tranx_type_transactions,
			sum(amount) as total_amount,
			round(avg(amount),2) as avg_amount,
			max(amount) as max_ammount 
			from transactions group by transaction_type,status 
			order by transaction_type, total_transactions desc;

--Channel Performance Breakdown
select channel,status, count(*) as total_transactions, 
		sum(count(*)) over(partition by channel) as total_channel_transactions,
		sum(amount) as total_amount ,
		ROUND(AVG(amount), 2) AS avg_amount
from transactions
group by channel,status 
order by channel,total_transactions desc;

-- Common Transaction Descriptions (Completed Transactions)
SELECT 
    description,
    transaction_type,
    COUNT(*) AS txn_count,
    SUM(amount) AS total_amount,
    ROUND(AVG(amount), 2) AS avg_amount
FROM transactions
WHERE status = 'Completed'
GROUP BY description, transaction_type
ORDER BY txn_count DESC;

--Transaction Activity Over Time
SELECT 
    DATE_TRUNC('month', transaction_date)::DATE AS txn_month,
    COUNT(*) AS total_txns,
    SUM(CASE WHEN status = 'Completed' THEN 1 ELSE 0 END) AS completed_txns,
    SUM(CASE WHEN status = 'Completed' THEN amount ELSE 0 END) AS completed_amount
FROM transactions
GROUP BY txn_month
ORDER BY txn_month;

--Transaction Activity by Customer Segment & Impact on Account Balances
WITH account_balances AS (
    SELECT
        c.segment,
        AVG(a.current_balance) AS avg_account_balance
    FROM customers c
    JOIN accounts a ON c.customer_id = a.customer_id
    GROUP BY c.segment
)
SELECT 
    c.segment,
    COUNT(DISTINCT CASE 
        WHEN t.transaction_id IS NOT NULL THEN a.account_id 
    END) AS transacting_accounts,
    COUNT(t.transaction_id) AS total_txns,
    SUM(CASE 
        WHEN t.status = 'Completed' 
        AND t.transaction_type IN ('Credit', 'Interest') 
        THEN t.amount ELSE 0 
    END) AS completed_inflows,
    SUM(CASE 
        WHEN t.status = 'Completed' 
        AND t.transaction_type IN ('Debit', 'ATM Withdrawal', 'Fee') 
        THEN t.amount ELSE 0 
    END) AS completed_outflows,
    SUM(CASE 
        WHEN t.status = 'Completed' 
        AND t.transaction_type = 'Transfer' 
        THEN t.amount ELSE 0 
    END) AS completed_transfers,
    ROUND(ab.avg_account_balance, 2) AS avg_account_balance
FROM customers c
JOIN accounts a ON c.customer_id = a.customer_id
LEFT JOIN transactions t ON a.account_id = t.account_id
LEFT JOIN account_balances ab ON c.segment = ab.segment
GROUP BY c.segment, ab.avg_account_balance
ORDER BY total_txns DESC;

--4.4 Loan Performance and Repayment Behaviour
--Loan Types, Statuses, Principal & Outstanding Balances
SELECT 
    loan_type,
    loan_status,
    COUNT(*) AS total_loans,
    SUM(principal_amount) AS total_principal,
    SUM(outstanding_balance) AS total_outstanding,
    ROUND(AVG(interest_rate), 2) AS avg_interest_rate
FROM loans
GROUP BY loan_type, loan_status
ORDER BY loan_type, total_loans DESC;

--Loans by Purpose
SELECT 
    purpose,
    COUNT(*) AS total_loans,
    SUM(CASE WHEN loan_status IN ('Defaulted', 'In Arrears') THEN 1 ELSE 0 END) AS distressed_loans,
    SUM(principal_amount) AS total_principal,
    SUM(outstanding_balance) AS total_outstanding,
    ROUND(AVG(interest_rate), 2) AS avg_interest_rate
FROM loans
GROUP BY purpose
ORDER BY total_outstanding DESC;

--Repayment Delays, Penalties & Late Payments by Loan Type
SELECT 
    l.loan_type,
    COUNT(lp.payment_id) AS total_installments,
    SUM(CASE WHEN lp.status = 'Late' THEN 1 ELSE 0 END) AS late_payments,
    ROUND(SUM(CASE WHEN lp.status = 'Late' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(lp.payment_id), 0), 2) AS late_payment_pct,
    ROUND(AVG(CASE WHEN lp.status = 'Late' THEN lp.days_late END), 1) AS avg_days_late,
    COALESCE(SUM(lp.penalty), 0) AS total_penalties,
    SUM(lp.paid_amount) AS total_paid
FROM loans l
LEFT JOIN loan_payments lp ON l.loan_id = lp.loan_id
GROUP BY l.loan_type
ORDER BY total_penalties DESC;

--Payment Methods Breakdown (loan_payments)
SELECT 
    payment_method,
    status,
    COUNT(*) AS total_payments,
    SUM(paid_amount) AS total_paid,
    COALESCE(SUM(penalty), 0) AS total_penalties,
    ROUND(AVG(CASE WHEN status = 'Late' THEN days_late END), 1) AS avg_days_late
FROM loan_payments
GROUP BY payment_method, status
ORDER BY payment_method, total_payments DESC;

--Top 10 Branches by Loan Collection & Penalty Exposure
SELECT 
    b.branch_id,
    b.branch_name,
    b.region,
    COUNT(DISTINCT l.loan_id) AS total_loans,
    SUM(lp.paid_amount) AS total_collected,
    COALESCE(SUM(lp.penalty), 0) AS total_penalties,
    ROUND(SUM(CASE WHEN lp.status = 'Late' THEN 1 ELSE 0 END) * 100.0 / NULLIF(COUNT(lp.payment_id), 0), 2) AS late_pct
FROM branches b
JOIN loans l ON b.branch_id = l.branch_id
LEFT JOIN loan_payments lp ON l.loan_id = lp.loan_id
GROUP BY b.branch_id, b.branch_name, b.region
ORDER BY total_collected DESC
LIMIT 10;

--4.5: Understand Card Usage and Product Engagement--
SELECT * FROM cards LIMIT 5;

--Card Types, Networks, Active Status & Credit Utilization
SELECT 
    card_type,
    network,
    is_active,
    COUNT(*) AS total_cards,
    ROUND(AVG(credit_limit), 2) AS avg_credit_limit,
    SUM(outstanding_balance) AS total_outstanding,
    ROUND(SUM(outstanding_balance) * 100.0 / NULLIF(SUM(credit_limit), 0), 2) AS credit_utilization_pct,
    ROUND(AVG(reward_points), 0) AS avg_reward_points
FROM cards
GROUP BY card_type, network, is_active
ORDER BY card_type, network, is_active DESC;

--Card Ownership & Engagement Across Customer Segments
SELECT 
    c.segment,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    COUNT(cd.card_id) AS total_cards,
    SUM(CASE WHEN cd.card_type = 'Credit' THEN 1 ELSE 0 END) AS credit_cards,
    SUM(CASE WHEN cd.card_type = 'Debit' THEN 1 ELSE 0 END) AS debit_cards,
    SUM(CASE WHEN cd.is_active = 'Yes' THEN 1 ELSE 0 END) AS active_cards,
    COALESCE(SUM(cd.outstanding_balance), 0) AS total_card_debt,
    ROUND(AVG(cd.reward_points), 0) AS avg_reward_points
FROM customers c
LEFT JOIN accounts a ON c.customer_id = a.customer_id
LEFT JOIN cards cd ON a.account_id = cd.account_id
GROUP BY c.segment
ORDER BY total_cards DESC;

--Multi-Product Engagement Across Customers
WITH customer_products AS (
    SELECT 
        c.customer_id,
        c.segment,
        CASE WHEN COUNT(DISTINCT a.account_id) > 0 THEN 1 ELSE 0 END AS has_account,
        CASE WHEN COUNT(DISTINCT cd.card_id) > 0 THEN 1 ELSE 0 END AS has_card,
        CASE WHEN COUNT(DISTINCT l.loan_id) > 0 THEN 1 ELSE 0 END AS has_loan
    FROM customers c
    LEFT JOIN accounts a ON c.customer_id = a.customer_id
    LEFT JOIN cards cd ON a.account_id = cd.account_id
    LEFT JOIN loans l ON c.customer_id = l.customer_id
    GROUP BY c.customer_id, c.segment
)
SELECT 
    segment,
    COUNT(*) AS total_customers,
    SUM(has_account) AS customers_with_account,
    SUM(has_card) AS customers_with_card,
    SUM(has_loan) AS customers_with_loan,
    SUM(CASE WHEN has_account = 1 AND has_card = 1 AND has_loan = 1 THEN 1 ELSE 0 END) AS all_three_products
FROM customer_products
GROUP BY segment
ORDER BY all_three_products DESC, total_customers DESC;

