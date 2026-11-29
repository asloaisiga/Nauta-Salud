:ON ERROR EXIT
/* NAUTA-SALUD 1.0 | Ejecutar en SSMS como administrador. */
USE master;
GO
IF DB_ID(N'NautaSalud') IS NOT NULL
    THROW 50001, 'NautaSalud ya existe. No se elimina ninguna base automáticamente.', 1;
GO
CREATE DATABASE NautaSalud;
GO
ALTER DATABASE NautaSalud SET RECOVERY FULL;
GO
USE NautaSalud;
GO
/* Requerido por índices filtrados también al ejecutar con sqlcmd. */
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
GO
CREATE TABLE dbo.Especialidad (
 EspecialidadID INT IDENTITY(1,1) CONSTRAINT PK_Especialidad PRIMARY KEY,
 Nombre NVARCHAR(100) NOT NULL CONSTRAINT UQ_Especialidad_Nombre UNIQUE
);
CREATE TABLE dbo.Paciente (
 PacienteID INT IDENTITY(1,1) CONSTRAINT PK_Paciente PRIMARY KEY,
 Identificacion NVARCHAR(30) NOT NULL CONSTRAINT UQ_Paciente_Identificacion UNIQUE,
 NombreCompleto NVARCHAR(160) NOT NULL,
 FechaNacimiento DATE NOT NULL,
 Telefono NVARCHAR(25) NULL,
 CONSTRAINT CK_Paciente_Fecha CHECK (FechaNacimiento >= '19000101' AND FechaNacimiento <= '20261231')
);
CREATE TABLE dbo.Profesional (
 ProfesionalID INT IDENTITY(1,1) CONSTRAINT PK_Profesional PRIMARY KEY,
 EspecialidadID INT NOT NULL,
 CodigoColegiado NVARCHAR(40) NOT NULL CONSTRAINT UQ_Profesional_Codigo UNIQUE,
 NombreCompleto NVARCHAR(160) NOT NULL,
 Activo BIT NOT NULL CONSTRAINT DF_Profesional_Activo DEFAULT(1),
 CONSTRAINT FK_Profesional_Especialidad FOREIGN KEY(EspecialidadID) REFERENCES dbo.Especialidad(EspecialidadID)
);
CREATE TABLE dbo.Consultorio (
 ConsultorioID INT IDENTITY(1,1) CONSTRAINT PK_Consultorio PRIMARY KEY,
 Codigo NVARCHAR(20) NOT NULL CONSTRAINT UQ_Consultorio_Codigo UNIQUE,
 Piso TINYINT NOT NULL CONSTRAINT CK_Consultorio_Piso CHECK (Piso BETWEEN 1 AND 10)
);
CREATE TABLE dbo.Cita (
 CitaID INT IDENTITY(1,1) CONSTRAINT PK_Cita PRIMARY KEY,
 PacienteID INT NOT NULL,
 ProfesionalID INT NOT NULL,
 ConsultorioID INT NOT NULL,
 Fecha DATE NOT NULL,
 Hora TIME(0) NOT NULL,
 Estado VARCHAR(15) NOT NULL CONSTRAINT DF_Cita_Estado DEFAULT('PROGRAMADA'),
 Motivo NVARCHAR(250) NOT NULL,
 CONSTRAINT FK_Cita_Paciente FOREIGN KEY(PacienteID) REFERENCES dbo.Paciente(PacienteID),
 CONSTRAINT FK_Cita_Profesional FOREIGN KEY(ProfesionalID) REFERENCES dbo.Profesional(ProfesionalID),
 CONSTRAINT FK_Cita_Consultorio FOREIGN KEY(ConsultorioID) REFERENCES dbo.Consultorio(ConsultorioID),
 CONSTRAINT CK_Cita_Estado CHECK (Estado IN ('PROGRAMADA','CONFIRMADA','REALIZADA','CANCELADA')),
 CONSTRAINT CK_Cita_Horario CHECK (DATEPART(HOUR,Hora) BETWEEN 8 AND 17 AND DATEPART(MINUTE,Hora) IN (0,30) AND DATEPART(SECOND,Hora)=0)
);
CREATE TABLE dbo.Consulta (
 ConsultaID INT IDENTITY(1,1) CONSTRAINT PK_Consulta PRIMARY KEY,
 CitaID INT NOT NULL CONSTRAINT UQ_Consulta_Cita UNIQUE,
 FechaAtencion DATETIME2(0) NOT NULL,
 NotasClinicas NVARCHAR(1000) NOT NULL,
 CONSTRAINT FK_Consulta_Cita FOREIGN KEY(CitaID) REFERENCES dbo.Cita(CitaID)
);
CREATE TABLE dbo.Diagnostico (
 DiagnosticoID INT IDENTITY(1,1) CONSTRAINT PK_Diagnostico PRIMARY KEY,
 ConsultaID INT NOT NULL,
 CodigoCIE10 VARCHAR(12) NOT NULL,
 Descripcion NVARCHAR(200) NOT NULL,
 CONSTRAINT FK_Diagnostico_Consulta FOREIGN KEY(ConsultaID) REFERENCES dbo.Consulta(ConsultaID),
 CONSTRAINT CK_Diagnostico_Codigo CHECK (LEN(CodigoCIE10) >= 3)
);
CREATE TABLE dbo.Prescripcion (
 PrescripcionID INT IDENTITY(1,1) CONSTRAINT PK_Prescripcion PRIMARY KEY,
 ConsultaID INT NOT NULL,
 Medicamento NVARCHAR(150) NOT NULL,
 Dosis NVARCHAR(120) NOT NULL,
 DuracionDias SMALLINT NOT NULL CONSTRAINT CK_Prescripcion_Duracion CHECK (DuracionDias BETWEEN 1 AND 365),
 CONSTRAINT FK_Prescripcion_Consulta FOREIGN KEY(ConsultaID) REFERENCES dbo.Consulta(ConsultaID)
);
CREATE TABLE dbo.Factura (
 FacturaID INT IDENTITY(1,1) CONSTRAINT PK_Factura PRIMARY KEY,
 ConsultaID INT NOT NULL,
 Numero NVARCHAR(30) NOT NULL CONSTRAINT UQ_Factura_Numero UNIQUE,
 Servicio NVARCHAR(150) NOT NULL,
 Monto DECIMAL(12,2) NOT NULL CONSTRAINT CK_Factura_Monto CHECK (Monto > 0),
 EstadoPago VARCHAR(12) NOT NULL CONSTRAINT DF_Factura_Estado DEFAULT('PENDIENTE'),
 FechaEmision DATE NOT NULL,
 CONSTRAINT CK_Factura_Pago CHECK (EstadoPago IN ('PENDIENTE','PAGADA','ANULADA')),
 CONSTRAINT FK_Factura_Consulta FOREIGN KEY(ConsultaID) REFERENCES dbo.Consulta(ConsultaID)
);
/* Tabla técnica de auditoría: 10 tablas totales. */
CREATE TABLE dbo.AuditoriaCita (
 AuditoriaID BIGINT IDENTITY(1,1) CONSTRAINT PK_AuditoriaCita PRIMARY KEY,
 CitaID INT NOT NULL,
 EstadoAnterior VARCHAR(15) NULL,
 EstadoNuevo VARCHAR(15) NOT NULL,
 FechaEvento DATETIME2(0) NOT NULL CONSTRAINT DF_Auditoria_Fecha DEFAULT(SYSDATETIME()),
 UsuarioSQL SYSNAME NOT NULL,
 CONSTRAINT FK_Auditoria_Cita FOREIGN KEY(CitaID) REFERENCES dbo.Cita(CitaID)
);
GO
/* Índices adicionales. Se usan citas de 30 min y exclusión de cancelaciones. */
CREATE UNIQUE INDEX UX_Cita_Profesional_Turno ON dbo.Cita (ProfesionalID, Fecha, Hora)
 WHERE Estado IN ('PROGRAMADA','CONFIRMADA','REALIZADA');
CREATE UNIQUE INDEX UX_Cita_Consultorio_Turno ON dbo.Cita (ConsultorioID, Fecha, Hora)
 WHERE Estado IN ('PROGRAMADA','CONFIRMADA','REALIZADA');
CREATE INDEX IX_Cita_Paciente_Fecha ON dbo.Cita (PacienteID, Fecha DESC) INCLUDE (Estado, ProfesionalID);
CREATE INDEX IX_Cita_Profesional_Fecha ON dbo.Cita (ProfesionalID, Fecha DESC) INCLUDE (PacienteID, Estado);
CREATE INDEX IX_Diagnostico_Consulta ON dbo.Diagnostico (ConsultaID);
GO
PRINT 'Versión 1.0: 10 tablas, integridad e índices creados.';
