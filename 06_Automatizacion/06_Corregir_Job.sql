USE msdb;
GO
EXEC dbo.sp_update_jobstep @job_name=N'NS_Control_Diario',@step_id=2,
 @command=N'UPDATE STATISTICS dbo.Cita; UPDATE STATISTICS dbo.Diagnostico;';
EXEC dbo.sp_start_job @job_name=N'NS_Control_Diario';
GO
/* Consultar Job History tras finalizar y guardar evidencia de éxito. */
