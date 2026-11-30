/* SQLCMD MODE. Credenciales desde -v SMTP_SERVER SMTP_PORT SMTP_USER SMTP_PWD MAIL_FROM MAIL_TO.
 No incluir contraseñas reales en repositorio. Requiere salida SMTP y sysadmin.
 SQL Server Express no incluye SQL Server Agent, aunque Database Mail puede estar disponible. */
USE master;
GO
EXEC sp_configure 'show advanced options',1; RECONFIGURE;
EXEC sp_configure 'Database Mail XPs',1; RECONFIGURE;
GO
USE msdb;
GO
IF NOT EXISTS(SELECT 1 FROM dbo.sysmail_account WHERE name=N'NautaSalud_Alerta')
 EXEC dbo.sysmail_add_account_sp @account_name=N'NautaSalud_Alerta',
 @description=N'Alertas administrativas Nauta-Salud',
 @email_address=N'$(MAIL_FROM)',@display_name=N'NautaSalud',
 @mailserver_name=N'$(SMTP_SERVER)',@port=$(SMTP_PORT),@enable_ssl=1,
 @username=N'$(SMTP_USER)',@password=N'$(SMTP_PWD)';
IF NOT EXISTS(SELECT 1 FROM dbo.sysmail_profile WHERE name=N'NautaSalud_Perfil')
 EXEC dbo.sysmail_add_profile_sp @profile_name=N'NautaSalud_Perfil',@description=N'Notificaciones del Job Nauta-Salud';
IF NOT EXISTS(SELECT 1 FROM dbo.sysmail_profileaccount pa JOIN dbo.sysmail_profile p ON pa.profile_id=p.profile_id WHERE p.name=N'NautaSalud_Perfil')
 EXEC dbo.sysmail_add_profileaccount_sp @profile_name=N'NautaSalud_Perfil',@account_name=N'NautaSalud_Alerta',@sequence_number=1;
GO
