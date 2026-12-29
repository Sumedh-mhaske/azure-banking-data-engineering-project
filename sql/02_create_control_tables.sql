CREATE SCHEMA control_schema;

CREATE TABLE control_schema.source_config (
    table_name VARCHAR(30) PRIMARY KEY,
    load_mode VARCHAR(15) NOT NULL,
    last_success DATETIME2(0) NULL
);

INSERT INTO control_schema.source_config(table_name, load_mode) VALUES
('accounts', 'FULL'),
('branches', 'FULL'),
('business_calendar', 'FULL'),
('customers', 'FULL'),
('kyc_history', 'FULL'),
('transactions', 'INCREMENTAL');



CREATE TABLE control_schema.extract_runs (
    batch_id VARCHAR(80) NOT NULL,
    table_name VARCHAR(30) NOT NULL,
    read_rows BIGINT NOT NULL,
    copied_rows BIGINT NOT NULL
);
