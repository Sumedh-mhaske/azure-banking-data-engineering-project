CREATE TABLE dbo.branches (

    branch_id VARCHAR(10) PRIMARY KEY,

    branch_name VARCHAR(80) NOT NULL,

    city VARCHAR(50) NOT NULL,

    region VARCHAR(20) NOT NULL,

    updated_at DATETIME2(0) NOT NULL

);

------------------------------------------------------------


CREATE TABLE dbo.customers (

    customer_id VARCHAR(10) PRIMARY KEY,

    customer_name VARCHAR(80) NOT NULL,

    city VARCHAR(50) NOT NULL,

    created_at DATETIME2(0) NOT NULL,

    updated_at DATETIME2(0) NOT NULL,

    is_deleted BIT NOT NULL DEFAULT 0

);

------------------------------------------------------------

CREATE TABLE dbo.accounts (

    account_id VARCHAR(10) PRIMARY KEY,

    customer_id VARCHAR(10) NOT NULL,

    branch_id VARCHAR(10) NOT NULL,

    account_type VARCHAR(10) NOT NULL,

    account_status VARCHAR(10) NOT NULL,

    opened_date DATE NOT NULL,

    updated_at DATETIME2(0) NOT NULL,

    is_deleted BIT NOT NULL DEFAULT 0,

    FOREIGN KEY (customer_id) REFERENCES dbo.customers(customer_id),

    FOREIGN KEY (branch_id) REFERENCES dbo.branches(branch_id),

    CHECK (account_type IN ('SAVINGS','CURRENT')),

    CHECK (account_status IN ('ACTIVE','CLOSED'))

);

------------------------------------------------------------


CREATE TABLE dbo.kyc_history (

    kyc_version_id VARCHAR(10) PRIMARY KEY,

    customer_id VARCHAR(10) NOT NULL,

    kyc_status VARCHAR(10) NOT NULL,

    risk_level VARCHAR(10) NOT NULL,

    effective_from DATETIME2(0) NOT NULL,

    effective_to DATETIME2(0) NULL,

    updated_at DATETIME2(0) NOT NULL,

    FOREIGN KEY (customer_id) REFERENCES dbo.customers(customer_id),

    CHECK (kyc_status IN ('VERIFIED','PENDING','EXPIRED')),

    CHECK (risk_level IN ('LOW','MEDIUM','HIGH')),

    CHECK (effective_to IS NULL OR effective_to > effective_from)

);

------------------------------------------------------------

CREATE TABLE dbo.business_calendar (

    calendar_date DATE PRIMARY KEY,

    is_business_day BIT NOT NULL,

    day_reason VARCHAR(10) NOT NULL,

    CHECK (day_reason IN ('WORKING','WEEKEND','HOLIDAY'))

);

------------------------------------------------------------

CREATE TABLE dbo.transactions (

    transaction_id VARCHAR(20) PRIMARY KEY,

    account_id VARCHAR(10) NOT NULL,

    transaction_type VARCHAR(20) NOT NULL,

    amount DECIMAL(18,2) NOT NULL,

    currency CHAR(3) NOT NULL,

    transaction_status VARCHAR(10) NOT NULL,

    event_time DATETIME2(0) NOT NULL,

    business_date DATE NOT NULL,

    channel VARCHAR(10) NOT NULL,

    payment_reference VARCHAR(20) NULL,

    processor VARCHAR(20) NULL,

    expected_settlement_date DATE NULL,

    reversal_of_id VARCHAR(20) NULL,

    updated_at DATETIME2(0) NOT NULL,

    is_deleted BIT NOT NULL DEFAULT 0,

FOREIGN KEY (account_id) REFERENCES dbo.accounts(account_id),

    FOREIGN KEY (reversal_of_id) REFERENCES dbo.transactions(transaction_id),

    FOREIGN KEY (business_date) REFERENCES dbo.business_calendar(calendar_date),

    FOREIGN KEY (expected_settlement_date) REFERENCES dbo.business_calendar(calendar_date),

    CHECK (transaction_type IN ('CASH_DEPOSIT','TRANSFER_OUT','REVERSAL')),

    CHECK (transaction_status IN ('POSTED','FAILED')),

    CHECK (amount > 0 AND currency = 'INR'),

    CHECK (channel IN ('BRANCH','MOBILE')),

    CHECK (transaction_type <> 'TRANSFER_OUT' OR

    (payment_reference IS NOT NULL AND processor IS NOT NULL AND processor = 'BANKPAY' AND expected_settlement_date IS NOT NULL)),

    CHECK ((transaction_type = 'REVERSAL' AND reversal_of_id IS NOT NULL)

    OR (transaction_type <> 'REVERSAL' AND reversal_of_id IS NULL))

);
