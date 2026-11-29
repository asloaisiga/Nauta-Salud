/* Baseline de sesiones, esperas, lecturas, CPU, bloqueos y actividad de instancia. */
SELECT s.session_id,s.login_name,s.status,s.host_name,s.program_name,
 r.status AS request_status,r.command,r.cpu_time,r.total_elapsed_time,r.logical_reads,
 r.reads,r.writes,r.wait_type,r.wait_time,r.blocking_session_id,
 DB_NAME(r.database_id) AS base_de_datos,
 SUBSTRING(t.text,1,800) AS sql_texto
FROM sys.dm_exec_sessions s LEFT JOIN sys.dm_exec_requests r ON r.session_id=s.session_id
OUTER APPLY sys.dm_exec_sql_text(r.sql_handle) t
WHERE s.is_user_process=1 AND (r.database_id=DB_ID(N'NautaSalud') OR s.session_id=@@SPID)
ORDER BY r.total_elapsed_time DESC;
SELECT TOP (20) wait_type,waiting_tasks_count,wait_time_ms
FROM sys.dm_os_wait_stats WHERE waiting_tasks_count>0 ORDER BY wait_time_ms DESC;
SELECT DB_NAME(database_id) AS BaseDatos,OBJECT_NAME(object_id,database_id) AS Objeto,
 SUM(user_seeks) Seeks,SUM(user_scans) Scans,SUM(user_lookups) Lookups
FROM sys.dm_db_index_usage_stats WHERE database_id=DB_ID(N'NautaSalud')
GROUP BY database_id,object_id ORDER BY Scans DESC;
SELECT mf.name AS Archivo,vfs.num_of_reads,vfs.num_of_writes,
       vfs.io_stall_read_ms,vfs.io_stall_write_ms,
       vfs.num_of_bytes_read,vfs.num_of_bytes_written
FROM sys.dm_io_virtual_file_stats(DB_ID(N'NautaSalud'),NULL) vfs
JOIN sys.master_files mf ON mf.database_id=vfs.database_id AND mf.file_id=vfs.file_id;
/* Requiere VIEW SERVER STATE (SQL 2019) o VIEW SERVER PERFORMANCE STATE (SQL 2022+). */
