USE master;
GO
;WITH x AS (
 SELECT CAST(t.target_data AS XML) AS xml_data
 FROM sys.dm_xe_sessions s JOIN sys.dm_xe_session_targets t ON s.address=t.event_session_address
 WHERE s.name=N'NS_Actividad_Clinica' AND t.target_name=N'ring_buffer'
)
SELECT event_node.value('@name','sysname') AS Evento,
 event_node.value('@timestamp','datetime2(3)') AS MarcaTiempoUTC,
 TRY_CONVERT(BIGINT,event_node.value('(data[@name="duration"]/value/text())[1]','nvarchar(30)')) AS DuracionMicrosegundos,
 TRY_CONVERT(INT,event_node.value('(data[@name="error_number"]/value/text())[1]','nvarchar(20)')) AS NumeroError,
 event_node.value('(action[@name="database_name"]/value/text())[1]','sysname') AS BaseDatos,
 LEFT(event_node.value('(action[@name="sql_text"]/value/text())[1]','nvarchar(4000)'),300) AS TextoSQL
FROM x CROSS APPLY xml_data.nodes('/RingBufferTarget/event') AS q(event_node)
ORDER BY MarcaTiempoUTC DESC;
/* Tras guardar el resultado, detener la captura: ALTER EVENT SESSION NS_Actividad_Clinica ON SERVER STATE=STOP; */
