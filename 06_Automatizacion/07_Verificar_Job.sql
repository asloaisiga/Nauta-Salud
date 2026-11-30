USE msdb;
GO
SET NOCOUNT ON;
SELECT j.name AS Job, j.enabled, s.step_id, s.step_name,
       CASE WHEN s.command LIKE N'%51220%' THEN 1 ELSE 0 END AS FalloDidacticoActivo
FROM dbo.sysjobs AS j
JOIN dbo.sysjobsteps AS s ON s.job_id=j.job_id
WHERE j.name=N'NS_Control_Diario'
ORDER BY s.step_id;

SELECT j.name AS Job, h.name AS Horario, h.enabled,
       h.freq_type, h.active_start_time
FROM dbo.sysjobs AS j
JOIN dbo.sysjobschedules AS js ON js.job_id=j.job_id
JOIN dbo.sysschedules AS h ON h.schedule_id=js.schedule_id
WHERE j.name=N'NS_Control_Diario'
ORDER BY h.name;

SELECT TOP (12) h.instance_id, h.step_id, h.step_name, h.run_status,
       h.run_date, h.run_time, LEFT(h.message,250) AS Mensaje
FROM dbo.sysjobhistory AS h
JOIN dbo.sysjobs AS j ON j.job_id=h.job_id
WHERE j.name=N'NS_Control_Diario'
ORDER BY h.instance_id DESC;
GO
