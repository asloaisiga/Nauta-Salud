/* Crear sesión en servidor, limitada al DB_ID de NautaSalud. Ring buffer sin rutas. */
USE master;
GO
IF EXISTS (SELECT 1 FROM sys.server_event_sessions WHERE name=N'NS_Actividad_Clinica')
 THROW 51301,'La sesión XE ya existe; no se sobrescribe.',1;
DECLARE @dbid INT=DB_ID(N'NautaSalud');
IF @dbid IS NULL THROW 51302,'NautaSalud no existe.',1;
DECLARE @sql NVARCHAR(MAX)=N'CREATE EVENT SESSION NS_Actividad_Clinica ON SERVER
ADD EVENT sqlserver.sql_statement_completed(
 ACTION(sqlserver.database_name,sqlserver.session_id,sqlserver.sql_text)
 WHERE (duration>1000 AND [sqlserver].[database_id]=('+CONVERT(NVARCHAR(12),@dbid)+N'))),
ADD EVENT sqlserver.error_reported(
 ACTION(sqlserver.database_name,sqlserver.session_id,sqlserver.sql_text)
 WHERE (severity>=11 AND [sqlserver].[database_id]=('+CONVERT(NVARCHAR(12),@dbid)+N')))
ADD TARGET package0.ring_buffer(SET max_events_limit=500,max_memory=2048)
WITH (MAX_DISPATCH_LATENCY=5 SECONDS,EVENT_RETENTION_MODE=ALLOW_SINGLE_EVENT_LOSS);';
EXEC sys.sp_executesql @sql;
GO
ALTER EVENT SESSION NS_Actividad_Clinica ON SERVER STATE=START;
GO
