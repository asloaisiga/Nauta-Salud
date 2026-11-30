/* Carpeta accesible por la cuenta de servicio SQL Server. Nombre único: nunca sobrescribe un .bak previo. */
USE master;
GO
DECLARE @archivo NVARCHAR(4000)=CONCAT(N'C:\SQLBackups\NautaSalud_FULL_',
 CONVERT(CHAR(8),SYSDATETIME(),112),N'_',REPLACE(CONVERT(CHAR(8),SYSDATETIME(),108),N':',N''),
 N'_',CONVERT(NVARCHAR(36),NEWID()),N'.bak');
BACKUP DATABASE NautaSalud TO DISK=@archivo WITH INIT, COMPRESSION, CHECKSUM, STATS=10;
RESTORE VERIFYONLY FROM DISK=@archivo WITH CHECKSUM;
SELECT @archivo AS ArchivoBackupVerificado;
GO
