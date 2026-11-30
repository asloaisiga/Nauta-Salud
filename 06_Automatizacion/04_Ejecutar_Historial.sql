USE msdb;
GO
EXEC dbo.sp_start_job @job_name=N'NS_Control_Diario';
/* Volver a ejecutar la siguiente consulta después de que finalice la ejecución asíncrona del Agent. */
SELECT TOP(30) j.name AS Job,h.step_id,h.step_name,h.run_date,h.run_time,
 h.run_duration,h.run_status,h.message
FROM dbo.sysjobhistory h JOIN dbo.sysjobs j ON j.job_id=h.job_id
WHERE j.name=N'NS_Control_Diario' ORDER BY h.instance_id DESC;
SELECT TOP(20) sent_date,subject,recipients FROM msdb.dbo.sysmail_sentitems ORDER BY sent_date DESC;
SELECT TOP(20) log_date,description FROM msdb.dbo.sysmail_event_log ORDER BY log_date DESC;
GO
