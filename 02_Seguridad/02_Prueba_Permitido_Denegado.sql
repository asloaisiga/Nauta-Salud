USE NautaSalud;
GO
/* EXECUTE AS USER comprueba los permisos de BD, no prueba conexión con contraseña.
 Iniciar sesiones con ns_lector_login / ns_operador_login para autenticación real. */
EXECUTE AS USER='ns_lector';
SELECT TOP 3 * FROM dbo.vw_AgendaPublica; -- permitido
BEGIN TRY SELECT TOP 1 * FROM dbo.Paciente; END TRY BEGIN CATCH SELECT N'Esperado: DENEGADO' AS Resultado,CAST(ERROR_MESSAGE() AS NVARCHAR(300)) AS Detalle; END CATCH;
REVERT;
GO
EXECUTE AS USER='ns_operador';
SELECT TOP 3 * FROM dbo.vw_AgendaPublica; -- permitido
BEGIN TRY SELECT TOP 1 * FROM dbo.Paciente; END TRY BEGIN CATCH SELECT N'Esperado: DENEGADO Paciente' AS Resultado,CAST(ERROR_MESSAGE() AS NVARCHAR(300)) AS Detalle; END CATCH;
BEGIN TRY SELECT TOP 1 * FROM dbo.Consulta; END TRY BEGIN CATCH SELECT N'Esperado: DENEGADO Consulta' AS Resultado,CAST(ERROR_MESSAGE() AS NVARCHAR(300)) AS Detalle; END CATCH;
SELECT HAS_PERMS_BY_NAME(N'dbo.Paciente',N'OBJECT',N'DELETE') AS PuedeEliminarPaciente;
BEGIN TRY DELETE FROM dbo.Paciente WHERE PacienteID=-1; END TRY BEGIN CATCH SELECT N'Esperado: DENEGADO DELETE' AS Resultado,CAST(ERROR_MESSAGE() AS NVARCHAR(300)) AS Detalle; END CATCH;
REVERT;
GO
