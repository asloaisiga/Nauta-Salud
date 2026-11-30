/* IMPORTANTE: correr SOLO durante la demostración de fallo; restaura el Step 2 al terminar.
 No ejecutar mientras un Job real esté procesando tareas críticas. */
USE msdb;
GO
EXEC dbo.sp_update_jobstep @job_name=N'NS_Control_Diario',@step_id=2,
 @command=N'THROW 51220, ''Fallo didactico controlado del Step 2'', 1;';
EXEC dbo.sp_start_job @job_name=N'NS_Control_Diario';
GO
/* Esperar a que Agent termine y ejecutar 04_Ejecutar_Historial.sql para capturar error.
 Después ejecutar 06_Corregir_Job.sql. */
