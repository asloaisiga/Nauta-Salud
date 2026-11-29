USE NautaSalud;
GO
CREATE OR ALTER PROCEDURE dbo.usp_HistorialPaciente @PacienteID INT
AS
BEGIN
 SET NOCOUNT ON;
 IF NOT EXISTS(SELECT 1 FROM dbo.Paciente WHERE PacienteID=@PacienteID)
  THROW 51001,'Paciente no encontrado.',1;
 SELECT c.CitaID,c.Fecha,c.Hora,c.Estado,pr.NombreCompleto AS Profesional,
 co.ConsultaID,co.NotasClinicas,d.DiagnosticoID,d.CodigoCIE10,d.Descripcion
 FROM dbo.Cita c JOIN dbo.Profesional pr ON pr.ProfesionalID=c.ProfesionalID
 LEFT JOIN dbo.Consulta co ON co.CitaID=c.CitaID
 LEFT JOIN dbo.Diagnostico d ON d.ConsultaID=co.ConsultaID
 WHERE c.PacienteID=@PacienteID ORDER BY c.Fecha DESC,c.Hora DESC,d.DiagnosticoID;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_ProgramarCita
 @PacienteID INT,@ProfesionalID INT,@ConsultorioID INT,@Fecha DATE,@Hora TIME(0),@Motivo NVARCHAR(250)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 IF @Motivo IS NULL OR LEN(TRIM(@Motivo))=0 THROW 51002,'Motivo obligatorio.',1;
 IF @Fecha<CONVERT(date,GETDATE()) THROW 51003,'Fecha en el pasado.',1;
 IF DATEPART(HOUR,@Hora) NOT BETWEEN 8 AND 17 OR DATEPART(MINUTE,@Hora) NOT IN (0,30) OR DATEPART(SECOND,@Hora)<>0
 THROW 51004,'Los turnos son de 30 minutos entre las 08:00 y 17:30.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.Paciente WHERE PacienteID=@PacienteID) THROW 51005,'Paciente inexistente.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.Profesional WHERE ProfesionalID=@ProfesionalID AND Activo=1) THROW 51006,'Profesional inexistente/inactivo.',1;
 IF NOT EXISTS(SELECT 1 FROM dbo.Consultorio WHERE ConsultorioID=@ConsultorioID) THROW 51007,'Consultorio inexistente.',1;
 BEGIN TRY
 BEGIN TRAN;
 /* Los índices UNIQUE filtrados garantizan exclusión incluso ante inserciones concurrentes. */
 INSERT dbo.Cita(PacienteID,ProfesionalID,ConsultorioID,Fecha,Hora,Estado,Motivo)
 VALUES (@PacienteID,@ProfesionalID,@ConsultorioID,@Fecha,@Hora,'PROGRAMADA',@Motivo);
 DECLARE @NuevaCitaID INT=CONVERT(int,SCOPE_IDENTITY());
 COMMIT;
 SELECT @NuevaCitaID AS NuevaCitaID;
 END TRY
 BEGIN CATCH
 IF XACT_STATE()<>0 ROLLBACK;
 THROW;
 END CATCH;
END;
GO
EXEC dbo.usp_HistorialPaciente @PacienteID=1;
