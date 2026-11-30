USE NautaSalud;
GO
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
SELECT d.DiagnosticoID,d.CodigoCIE10,d.Descripcion,c.ConsultaID,ci.PacienteID,ci.Fecha
FROM dbo.Diagnostico d JOIN dbo.Consulta c ON c.ConsultaID=d.ConsultaID
JOIN dbo.Cita ci ON ci.CitaID=c.CitaID
WHERE d.Descripcion=N'Hipertensión esencial';
SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
/* Comparar lecturas/duración/operadores, sin prometer mejora numérica en 660 filas. */
