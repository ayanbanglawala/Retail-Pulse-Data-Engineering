CREATE TABLE watermark_control (
    source_name VARCHAR(100) PRIMARY KEY,
    table_name VARCHAR(200),
    watermark_column VARCHAR(100),
    last_loaded_ts DATETIME2,
    last_run_rows_loaded INT,
    last_pipeline_run_id VARCHAR(200),
    last_run_status VARCHAR(20),
    updated_at DATETIME2 DEFAULT GETDATE()
);

INSERT INTO watermark_control (
    source_name, table_name, watermark_column, last_loaded_ts, 
    last_run_rows_loaded, last_pipeline_run_id, last_run_status
)
VALUES
('SAP_SALES', 'VBRK JOIN VBRP', 'updated_at', '2025-04-17 23:59:59', NULL, NULL, NULL),
('SALESFORCE_CUSTOMERS', 'Contact', 'LastModifiedDate', '2025-04-17 23:59:59', NULL, NULL, NULL),
('POSTGRES_LOYALTY', 'loyalty_events', 'created_at', '2025-04-17 23:59:59', NULL, NULL, NULL),
('SAP_PRODUCTS', 'MARA JOIN MAKT', 'LAEDA (last change date)', '2025-04-13 23:59:59', NULL, NULL, NULL);

GO

CREATE PROCEDURE sp_update_watermark
    @source_name VARCHAR(100),
    @new_watermark_ts DATETIME2,
    @rows_loaded INT,
    @pipeline_run_id VARCHAR(200),
    @status VARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE watermark_control
    SET 
        last_loaded_ts = @new_watermark_ts,
        last_run_rows_loaded = @rows_loaded,
        last_pipeline_run_id = @pipeline_run_id,
        last_run_status = @status,
        updated_at = GETDATE()
    WHERE source_name = @source_name;
END;

GO

CREATE TABLE incident_log (
    incident_id INT IDENTITY(1,1) PRIMARY KEY,
    pipeline_name VARCHAR(200),
    run_id VARCHAR(200),
    failed_activity VARCHAR(200),
    error_message NVARCHAR(MAX),
    failure_ts DATETIME2,
    resolved_ts DATETIME2 NULL,
    resolution_notes NVARCHAR(500) NULL
);

GO

SELECT 
    source_name,
    table_name,
    watermark_column,
    last_loaded_ts,
    last_run_rows_loaded,
    last_pipeline_run_id,
    last_run_status,
    updated_at
FROM watermark_control;
