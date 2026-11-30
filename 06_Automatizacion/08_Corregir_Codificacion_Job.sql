/* Ejecutar con sqlcmd -I -f 65001 -b. Conserva el Job, pasos, horario e historial. */
USE msdb;
GO
IF NOT EXISTS (SELECT 1 FROM dbo.sysjobs WHERE name=N'NS_Control_Diario')
 THROW 51221,'No existe NS_Control_Diario.',1;
GO
EXEC dbo.sp_update_job @job_name=N'NS_Control_Diario',
 @description=N'Valida integridad de agenda, actualiza estadísticas, notifica resumen.';
EXEC dbo.sp_update_jobstep @job_name=N'NS_Control_Diario',@step_id=2,
 @step_name=N'Actualizar estadísticas';
EXEC dbo.sp_update_jobstep @job_name=N'NS_Control_Diario',@step_id=3,
 @command=N'IF EXISTS(SELECT 1 FROM msdb.dbo.sysmail_profile WHERE name=N''NautaSalud_Perfil'') AND OBJECT_ID(N''dbo.usp_NotificarResumenCitas'',N''P'') IS NOT NULL
 EXEC(N''EXEC dbo.usp_NotificarResumenCitas;'');
ELSE PRINT ''Notificación omitida: Database Mail aún no está configurado.'';';
GO
SELECT s.step_id,s.step_name,
       CHARINDEX(N'í',s.step_name) AS PosicionI,
       CHARINDEX(N'ó',s.command) AS PosicionOComando
FROM dbo.sysjobsteps AS s
JOIN dbo.sysjobs AS j ON j.job_id=s.job_id
WHERE j.name=N'NS_Control_Diario'
ORDER BY s.step_id;
GO
