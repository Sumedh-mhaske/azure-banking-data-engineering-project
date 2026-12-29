CREATE OR ALTER PROCEDURE control_schema.record_extract 
    @batch_id varchar(80),
    @table_name varchar(30),
    @copied_rows bigint,
    @read_rows bigint
AS
BEGIN
    	INSERT INTO control_schema.extract_runs
    		(batch_id, table_name, read_rows, copied_rows)
	VALUES
    		(@batch_id, @table_name, @read_rows, @copied_rows);
END;



CREATE OR ALTER PROCEDURE control_schema.commit_batch 
    @batch_id varchar(80),
    @high_watermark datetime2(3),
    @expected_table int
AS 
BEGIN
    UPDATE source_config
    SET last_success=@high_watermark
    FROM control_schema.source_config c
    JOIN control_schema.extract_runs r 
    ON r.table_name=c.table_name
    WHERE r.batch_id=@batch_id
        AND (c.last_success IS NULL OR c.last_success<=@high_watermark);
END;
