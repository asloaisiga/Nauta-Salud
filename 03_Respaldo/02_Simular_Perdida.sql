/* Ejecutar después de restaurar el respaldo en NautaSalud_Recuperacion.
   La prueba compara el valor recuperado mientras el UPDATE está dentro de una transacción,
   y siempre revierte la modificación de laboratorio. */
USE NautaSalud;
GO
IF DB_ID(N'NautaSalud_Recuperacion') IS NULL
 THROW 51102,'Primero restaure el respaldo en NautaSalud_Recuperacion.',1;
SELECT N'ANTES' AS Momento,PacienteID,Telefono FROM dbo.Paciente WHERE PacienteID=1;
BEGIN TRY
 BEGIN TRAN;
 UPDATE dbo.Paciente SET Telefono=N'00000000' WHERE PacienteID=1;
 SELECT N'MODIFICADO' AS Momento,PacienteID,Telefono FROM dbo.Paciente WHERE PacienteID=1;
 SELECT N'RECUPERADO' AS Momento,PacienteID,Telefono
 FROM NautaSalud_Recuperacion.dbo.Paciente WHERE PacienteID=1;
 ROLLBACK;
END TRY BEGIN CATCH
 IF @@TRANCOUNT>0 ROLLBACK;
 THROW;
END CATCH;
SELECT N'REVERTIDO' AS Momento,PacienteID,Telefono FROM dbo.Paciente WHERE PacienteID=1;
