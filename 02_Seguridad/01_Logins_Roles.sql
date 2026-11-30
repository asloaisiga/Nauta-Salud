/* MODO SQLCMD REQUERIDO. Ejemplo (PowerShell):
 sqlcmd -S localhost -E -b -v LOGIN_LECTOR_PWD="<contraseña_fuerte>" LOGIN_OPERADOR_PWD="<otra_contraseña>" -i "02_Seguridad/01_Logins_Roles.sql"
 No guardar contraseñas reales en Git. Requiere rol sysadmin, autenticación mixta habilitada. */
USE master;
GO
IF SUSER_ID(N'ns_lector_login') IS NULL
 EXEC(N'CREATE LOGIN ns_lector_login WITH PASSWORD = ''$(LOGIN_LECTOR_PWD)'', CHECK_POLICY=ON, CHECK_EXPIRATION=OFF');
IF SUSER_ID(N'ns_operador_login') IS NULL
 EXEC(N'CREATE LOGIN ns_operador_login WITH PASSWORD = ''$(LOGIN_OPERADOR_PWD)'', CHECK_POLICY=ON, CHECK_EXPIRATION=OFF');
GO
USE NautaSalud;
GO
IF USER_ID(N'ns_lector') IS NULL CREATE USER ns_lector FOR LOGIN ns_lector_login;
IF USER_ID(N'ns_operador') IS NULL CREATE USER ns_operador FOR LOGIN ns_operador_login;
IF DATABASE_PRINCIPAL_ID(N'rol_agenda_lectura') IS NULL CREATE ROLE rol_agenda_lectura;
IF DATABASE_PRINCIPAL_ID(N'rol_agenda_operacion') IS NULL CREATE ROLE rol_agenda_operacion;
GO
GRANT SELECT ON dbo.vw_AgendaPublica TO rol_agenda_lectura;
GRANT SELECT ON dbo.vw_IndicadoresGestion TO rol_agenda_lectura;
GRANT SELECT ON dbo.vw_AgendaPublica TO rol_agenda_operacion;
/* El procedimiento usa encadenamiento de propiedad; el operador no necesita leer datos personales. */
REVOKE SELECT ON dbo.Paciente FROM rol_agenda_operacion;
REVOKE SELECT ON dbo.Profesional FROM rol_agenda_operacion;
REVOKE SELECT ON dbo.Consultorio FROM rol_agenda_operacion;
GRANT EXECUTE ON dbo.usp_ProgramarCita TO rol_agenda_operacion;
ALTER ROLE rol_agenda_lectura ADD MEMBER ns_lector;
ALTER ROLE rol_agenda_operacion ADD MEMBER ns_operador;
GO
