USE NautaSalud;
GO
SELECT TOP(50) * FROM dbo.Cita WHERE PacienteID=1 ORDER BY Fecha DESC;
EXEC dbo.usp_HistorialPaciente @PacienteID=1;
BEGIN TRY
 EXEC dbo.usp_HistorialPaciente @PacienteID=-999;
END TRY BEGIN CATCH SELECT ERROR_MESSAGE() AS ErrorControlado; END CATCH;
GO
