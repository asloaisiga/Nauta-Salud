/* Requiere SQL Server Agent activo. El Step 3 envía correo solo si Database Mail está configurado.
 Job diario 07:00 (hora local del servidor). */
USE msdb;
GO
IF EXISTS(SELECT 1 FROM dbo.sysjobs WHERE name=N'NS_Control_Diario')
 THROW 51201,'El Job ya existe. Evitar duplicados.',1;
GO
EXEC dbo.sp_add_job @job_name=N'NS_Control_Diario',@enabled=1,
 @description=N'Valida integridad de agenda, actualiza estadísticas, notifica resumen.';
EXEC dbo.sp_add_jobstep @job_name=N'NS_Control_Diario',@step_id=1,@step_name=N'Validar citas',
 @subsystem=N'TSQL',@database_name=N'NautaSalud',
 @command=N'IF EXISTS(SELECT 1 FROM dbo.Cita WHERE Estado IN (''PROGRAMADA'',''CONFIRMADA'',''REALIZADA'') GROUP BY ProfesionalID,Fecha,Hora HAVING COUNT(*)>1) THROW 51211,''Choque de profesional detectado'',1;
IF EXISTS(SELECT 1 FROM dbo.Cita WHERE Estado IN (''PROGRAMADA'',''CONFIRMADA'',''REALIZADA'') GROUP BY ConsultorioID,Fecha,Hora HAVING COUNT(*)>1) THROW 51212,''Choque de consultorio detectado'',1;',
 @on_success_action=3,@on_fail_action=2;
EXEC dbo.sp_add_jobstep @job_name=N'NS_Control_Diario',@step_id=2,@step_name=N'Actualizar estadísticas',
 @subsystem=N'TSQL',@database_name=N'NautaSalud',
 @command=N'UPDATE STATISTICS dbo.Cita; UPDATE STATISTICS dbo.Diagnostico;',
 @on_success_action=3,@on_fail_action=2;
EXEC dbo.sp_add_jobstep @job_name=N'NS_Control_Diario',@step_id=3,@step_name=N'Notificar resumen de citas',
 @subsystem=N'TSQL',@database_name=N'NautaSalud',
 @command=N'IF EXISTS(SELECT 1 FROM msdb.dbo.sysmail_profile WHERE name=N''NautaSalud_Perfil'') AND OBJECT_ID(N''dbo.usp_NotificarResumenCitas'',N''P'') IS NOT NULL
 EXEC(N''EXEC dbo.usp_NotificarResumenCitas;'');
ELSE PRINT ''Notificación omitida: Database Mail aún no está configurado.'';',
 @on_success_action=1,@on_fail_action=2;
EXEC dbo.sp_add_jobschedule @job_name=N'NS_Control_Diario',@name=N'CadaDia_0700',
 @freq_type=4,@freq_interval=1,@active_start_time=70000;
EXEC dbo.sp_add_jobserver @job_name=N'NS_Control_Diario';
GO
