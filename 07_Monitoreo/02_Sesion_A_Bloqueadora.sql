/* Abrir ventana A; mantener transacción abierta solo hasta completar medición. */
USE NautaSalud;
GO
SELECT @@SPID AS SesionA;
BEGIN TRAN;
UPDATE dbo.Paciente SET Telefono=N'77770001' WHERE PacienteID=1;
SELECT @@TRANCOUNT AS TransaccionesAbiertas,PacienteID,Telefono FROM dbo.Paciente WHERE PacienteID=1;
/* NO escribir COMMIT aquí hasta ejecutar sesión B y consulta de diagnóstico.
 Al finalizar: ejecutar ROLLBACK; en esta misma ventana. */
