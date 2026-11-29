/* SQLCMD: -v REMOTE_SERVER="FOFO\MSSQLSERVER01".
   Laboratorio local: autenticación integrada de Windows hacia una segunda instancia.
   Encrypt=Optional y TrustServerCertificate=Yes se limitan a este laboratorio local. */
USE master;
GO
IF NOT EXISTS (SELECT 1 FROM sys.servers WHERE name=N'SRV_NAUTASALUD')
 EXEC master.dbo.sp_addlinkedserver @server=N'SRV_NAUTASALUD',@srvproduct=N'',
 @provider=N'MSOLEDBSQL',@datasrc=N'$(REMOTE_SERVER)',
 @provstr=N'Encrypt=Optional;TrustServerCertificate=Yes';
GO
/* Eliminar la asignación general creada por defecto y limitarla al login actual. */
IF EXISTS (SELECT 1 FROM sys.linked_logins ll JOIN sys.servers s ON s.server_id=ll.server_id
           WHERE s.name=N'SRV_NAUTASALUD' AND ll.local_principal_id=0)
 EXEC master.dbo.sp_droplinkedsrvlogin @rmtsrvname=N'SRV_NAUTASALUD',@locallogin=NULL;
DECLARE @login SYSNAME=SUSER_SNAME();
DECLARE @oldLogin SYSNAME=ORIGINAL_LOGIN();
IF @oldLogin<>@login AND EXISTS
 (SELECT 1 FROM sys.linked_logins ll JOIN sys.servers s ON s.server_id=ll.server_id
  WHERE s.name=N'SRV_NAUTASALUD' AND ll.local_principal_id=SUSER_ID(@oldLogin))
 EXEC master.dbo.sp_droplinkedsrvlogin @rmtsrvname=N'SRV_NAUTASALUD',@locallogin=@oldLogin;
IF NOT EXISTS (SELECT 1 FROM sys.linked_logins ll JOIN sys.servers s ON s.server_id=ll.server_id
               WHERE s.name=N'SRV_NAUTASALUD' AND ll.local_principal_id=SUSER_ID(@login))
 EXEC master.dbo.sp_addlinkedsrvlogin @rmtsrvname=N'SRV_NAUTASALUD',
      @useself=N'True',@locallogin=@login;
GO
EXEC master.dbo.sp_testlinkedserver N'SRV_NAUTASALUD';
GO
