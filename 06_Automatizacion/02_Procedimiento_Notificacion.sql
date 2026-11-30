USE NautaSalud;
GO
CREATE OR ALTER PROCEDURE dbo.usp_NotificarResumenCitas AS
BEGIN
 SET NOCOUNT ON;
 DECLARE @n INT=(SELECT COUNT(*) FROM dbo.Cita WHERE Fecha>=CONVERT(date,GETDATE())
 AND Fecha<DATEADD(DAY,7,CONVERT(date,GETDATE())) AND Estado IN ('PROGRAMADA','CONFIRMADA'));
 DECLARE @mensaje NVARCHAR(MAX)=CONCAT(N'Agenda para próximos 7 días: ',@n,N' citas vigentes. Fecha de proceso: ',CONVERT(varchar(19),SYSDATETIME(),120));
 EXEC msdb.dbo.sp_send_dbmail @profile_name=N'NautaSalud_Perfil',
 @recipients=N'$(MAIL_TO)', @subject=N'NautaSalud: resumen semanal de citas',@body=@mensaje;
END;
GO
/* MODO SQLCMD: MAIL_TO inyectado al crear el procedimiento, no publicar destinatarios privados. */
