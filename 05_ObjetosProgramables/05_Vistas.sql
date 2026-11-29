USE NautaSalud;
GO
CREATE OR ALTER VIEW dbo.vw_AgendaPublica AS
SELECT c.CitaID,c.Fecha,c.Hora,c.Estado,pr.NombreCompleto AS Profesional,e.Nombre AS Especialidad,
 co.Codigo AS Consultorio
FROM dbo.Cita c JOIN dbo.Profesional pr ON pr.ProfesionalID=c.ProfesionalID
JOIN dbo.Especialidad e ON e.EspecialidadID=pr.EspecialidadID
JOIN dbo.Consultorio co ON co.ConsultorioID=c.ConsultorioID;
GO
CREATE OR ALTER VIEW dbo.vw_IndicadoresGestion AS
SELECT c.Estado,COUNT_BIG(*) AS TotalCitas
FROM dbo.Cita c GROUP BY c.Estado;
GO
