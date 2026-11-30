USE NautaSalud;
GO
/* Ejecutar antes y después del índice con sqlcmd -f 65001 -y 0 -Y 0. */
SET STATISTICS XML ON;
SELECT d.DiagnosticoID,d.CodigoCIE10,d.Descripcion,c.ConsultaID,ci.PacienteID,ci.Fecha
FROM dbo.Diagnostico d JOIN dbo.Consulta c ON c.ConsultaID=d.ConsultaID
JOIN dbo.Cita ci ON ci.CitaID=c.CitaID
WHERE d.Descripcion=N'Hipertensión esencial';
SET STATISTICS XML OFF;
GO
