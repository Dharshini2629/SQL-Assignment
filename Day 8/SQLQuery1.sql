SELECT
    session_id,
    status,
    open_transaction_count,
    login_name,
    host_name,
    program_name
FROM sys.dm_exec_sessions
WHERE session_id = 60;

DBCC INPUTBUFFER(60);

IF @@TRANCOUNT > 0
BEGIN
    ROLLBACK TRANSACTION;
    PRINT 'Open transaction rolled back';
END