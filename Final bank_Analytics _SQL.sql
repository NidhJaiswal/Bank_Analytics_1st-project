

CREATE DATABASE banking_project;
USE banking_project;         

CREATE TABLE bank_loan (
    id                      INT             PRIMARY KEY,
    loan_amnt               INT             NOT NULL,
    grade                   VARCHAR(2)      NOT NULL,
    sub_grade               VARCHAR(3)      NOT NULL,
    home_ownership          VARCHAR(10)     NOT NULL,
    verification_status     VARCHAR(20)     NOT NULL,
    issue_year_year         INT             NOT NULL,
    loan_status             VARCHAR(20)     NOT NULL,
    addr_state              VARCHAR(5)      NOT NULL,
    revol_bal               INT             NOT NULL,
    total_pymnt             DECIMAL(12,5)   NOT NULL,
    last_pymnt_d_year       INT             NOT NULL,
    last_pymnt_amnt         DECIMAL(12,5)   NOT NULL,
    last_credit_pull_d_year INT             NOT NULL
);

DESCRIBE bank_loan;   -- verify the table structure was created correctly


-- Verify import was successful
SELECT COUNT(*) FROM bank_loan;   -- should return 39717
SELECT * FROM bank_loan LIMIT 5;  -- preview first 5 rows

SELECT COUNT(*) AS total_rows FROM bank_loan;

-- Check for NULLs in key columns

SELECT
    SUM(CASE WHEN loan_amnt            IS NULL THEN 1 ELSE 0 END) AS null_loan_amnt,
    SUM(CASE WHEN grade               IS NULL THEN 1 ELSE 0 END) AS null_grade,
    SUM(CASE WHEN verification_status IS NULL THEN 1 ELSE 0 END) AS null_verif
FROM bank_loan;

-- Distinct values in categorical columns

SELECT DISTINCT grade          FROM bank_loan ORDER BY grade;
SELECT DISTINCT loan_status    FROM bank_loan;
SELECT DISTINCT home_ownership FROM bank_loan;
SELECT DISTINCT verification_status FROM bank_loan;

-- year range check
SELECT MIN(issue_year_year), MAX(issue_year_year) FROM bank_loan;

-- KPI 1 :Year wise loan amount stats
SELECT
    issue_year_year                         AS loan_year,
    COUNT(id)                             AS total_loans,
    SUM(loan_amnt)                        AS total_loan_amount
FROM
    bank_loan
GROUP BY
    issue_year_year
ORDER BY
    issue_year_year ASC;
    
    -- KPI 2 : Grade and sub-grade wise revol_bal
SELECT
    grade,
    sub_grade,
    COUNT(*)          AS borrower_count,
    SUM(revol_bal)     AS total_revol_bal
    FROM
    bank_loan
GROUP BY
    grade, sub_grade
ORDER BY
    grade ASC, sub_grade ASC;
    
    -- KPI 3 : VERIFIERD VS NON VERIFIED TOTAL PAYMENT

SELECT
    verification_status,
    COUNT(id)                             AS total_borrowers,
    ROUND(SUM(total_pymnt), 2)           AS total_payment
 FROM
    bank_loan
GROUP BY
    verification_status
ORDER BY
    total_payment DESC;

-- KPI 4 :STATE And last_credit_pull_d wise loan status

SELECT
    addr_state,
    last_credit_pull_d_year,
    COUNT(id)                                         AS total_loans,
    SUM(CASE WHEN loan_status = 'Fully Paid'
             THEN 1 ELSE 0 END)                     AS fully_paid_count,
    SUM(CASE WHEN loan_status = 'Charged Off'
             THEN 1 ELSE 0 END)                     AS charged_off_count,
    SUM(CASE WHEN loan_status = 'Current'
             THEN 1 ELSE 0 END)                     AS current_count,
    ROUND(
        SUM(CASE WHEN loan_status = 'Charged Off'
                 THEN 1.0 ELSE 0 END) * 100.0
        / COUNT(id), 2
    )                                                   AS charged_off_rate_pct
FROM
    bank_loan
GROUP BY
    addr_state, last_credit_pull_d_year
ORDER BY
    addr_state ASC, last_credit_pull_d_year ASC;
    
    
    -- kpi 5 :home ownership vs last payment date stats
    SELECT
    home_ownership,
    last_pymnt_d_year,
    COUNT(id)                              AS total_loans,
    ROUND(SUM(last_pymnt_amnt),  2)      AS total_last_payment
    FROM
    bank_loan
GROUP BY
    home_ownership, last_pymnt_d_year
ORDER BY
    home_ownership ASC, last_pymnt_d_year ASC;
    





