/* NO sobrescribe producción. Usa el FULL más reciente registrado en msdb.
   Verificar nombres lógicos con FILELISTONLY y ajustar rutas físicas si cambia la instancia. */
USE master;
GO
IF DB_ID(N'NautaSalud_Recuperacion') IS NOT NULL
 THROW 51100,'La copia ya existe; no se sobrescribirá automáticamente.',1;
DECLARE @archivo NVARCHAR(4000),@posicion INT;
SELECT TOP (1) @archivo=m.physical_device_name,@posicion=b.position
FROM msdb.dbo.backupset b JOIN msdb.dbo.backupmediafamily m ON m.media_set_id=b.media_set_id
WHERE b.database_name=N'NautaSalud' AND b.type='D' AND m.device_type=2
ORDER BY b.backup_finish_date DESC;
IF @archivo IS NULL THROW 51103,'No se encontró un respaldo FULL de NautaSalud en msdb.',1;
SELECT @archivo AS ArchivoSeleccionado,@posicion AS Posicion;
RESTORE FILELISTONLY FROM DISK=@archivo WITH FILE=@posicion;
RESTORE DATABASE NautaSalud_Recuperacion
 FROM DISK=@archivo
 WITH FILE=@posicion,MOVE N'NautaSalud' TO N'C:\SQLBackups\NautaSalud_Recuperacion.mdf',
 MOVE N'NautaSalud_log' TO N'C:\SQLBackups\NautaSalud_Recuperacion_log.ldf',
 RECOVERY, CHECKSUM, STATS=10;
GO
SELECT 'ORIGINAL' AS Origen,Telefono FROM NautaSalud.dbo.Paciente WHERE PacienteID=1;
SELECT 'RESTAURADA' AS Origen,Telefono FROM NautaSalud_Recuperacion.dbo.Paciente WHERE PacienteID=1;
GO
