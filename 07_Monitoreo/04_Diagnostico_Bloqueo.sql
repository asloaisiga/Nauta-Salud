/* Tercera ventana, mientras la B está esperando. */
SELECT r.session_id AS Bloqueada,r.blocking_session_id AS Bloqueadora,
 r.wait_type,r.wait_time,r.wait_resource,r.status,r.command,
 SUBSTRING(t.text,1,500) AS Instruccion
FROM sys.dm_exec_requests r CROSS APPLY sys.dm_exec_sql_text(r.sql_handle) t
WHERE r.blocking_session_id<>0;
SELECT request_session_id,resource_type,request_mode,request_status,resource_description
FROM sys.dm_tran_locks WHERE resource_database_id=DB_ID(N'NautaSalud') ORDER BY request_session_id;
/* Después, en ventana A: ROLLBACK;  En B: verificar resultado.
 La causa es un bloqueo de escritura (X) mantenido por la transacción de A;
 normalmente se observa LCK_M_U o LCK_M_X, según plan/etapa. */
