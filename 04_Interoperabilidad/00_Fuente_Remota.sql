/* Ejecutar SOLO en la instancia secundaria indicada en README. Crea objetos del proyecto. */
USE master;
GO
IF DB_ID(N'NautaSalud_Interop') IS NULL CREATE DATABASE NautaSalud_Interop;
GO
USE NautaSalud_Interop;
GO
IF OBJECT_ID(N'dbo.EspecialidadReferencia',N'U') IS NULL
 CREATE TABLE dbo.EspecialidadReferencia
 (EspecialidadID INT NOT NULL CONSTRAINT PK_EspecialidadReferencia PRIMARY KEY,
  Nombre NVARCHAR(100) NOT NULL CONSTRAINT UQ_EspecialidadReferencia_Nombre UNIQUE);
GO
/* Repara también una carga previa hecha con una codificación incorrecta. */
UPDATE r
SET Nombre = v.Nombre
FROM dbo.EspecialidadReferencia AS r
JOIN (VALUES (1,N'Medicina general'),(2,N'Pediatría'),(3,N'Cardiología'),
             (4,N'Dermatología'),(5,N'Ginecología'),(6,N'Medicina interna')) AS v(EspecialidadID,Nombre)
  ON v.EspecialidadID = r.EspecialidadID
WHERE r.Nombre <> v.Nombre;

INSERT dbo.EspecialidadReferencia(EspecialidadID,Nombre)
SELECT v.EspecialidadID,v.Nombre
FROM (VALUES (1,N'Medicina general'),(2,N'Pediatría'),(3,N'Cardiología'),
             (4,N'Dermatología'),(5,N'Ginecología'),(6,N'Medicina interna')) AS v(EspecialidadID,Nombre)
WHERE NOT EXISTS (SELECT 1 FROM dbo.EspecialidadReferencia AS r WHERE r.EspecialidadID=v.EspecialidadID);
GO
SELECT COUNT(*) AS EspecialidadesRemotas FROM dbo.EspecialidadReferencia;
