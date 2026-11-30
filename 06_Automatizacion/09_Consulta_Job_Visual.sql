/* Consulta de solo lectura usada para E06_01_JobTresPasosHorario.png. */
USE msdb;
GO
SELECT j.name AS Job, st.step_id, st.step_name,
       sc.name AS Horario, sc.active_start_time
FROM dbo.sysjobs AS j
JOIN dbo.sysjobsteps AS st ON st.job_id = j.job_id
JOIN dbo.sysjobschedules AS js ON js.job_id = j.job_id
JOIN dbo.sysschedules AS sc ON sc.schedule_id = js.schedule_id
WHERE j.name = N'NS_Control_Diario'
ORDER BY st.step_id;
