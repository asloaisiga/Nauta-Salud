USE NautaSalud;
GO
SELECT COUNT(*) AS Tablas
FROM sys.tables
WHERE is_ms_shipped = 0;
SELECT SUM(c) AS TotalRegistros
FROM (
    SELECT COUNT(*) c FROM dbo.Especialidad
    UNION ALL SELECT COUNT(*) FROM dbo.Paciente
    UNION ALL SELECT COUNT(*) FROM dbo.Profesional
    UNION ALL SELECT COUNT(*) FROM dbo.Consultorio
    UNION ALL SELECT COUNT(*) FROM dbo.Cita
    UNION ALL SELECT COUNT(*) FROM dbo.Consulta
    UNION ALL SELECT COUNT(*) FROM dbo.Diagnostico
    UNION ALL SELECT COUNT(*) FROM dbo.Prescripcion
    UNION ALL SELECT COUNT(*) FROM dbo.Factura
    UNION ALL SELECT COUNT(*) FROM dbo.AuditoriaCita
) x;
SELECT TOP 10
    p.NombreCompleto,
    c.Fecha,
    c.Hora,
    pr.NombreCompleto AS Medico,
    c.Estado
FROM dbo.Cita c
JOIN dbo.Paciente p ON p.PacienteID = c.PacienteID
JOIN dbo.Profesional pr ON pr.ProfesionalID = c.ProfesionalID
ORDER BY c.CitaID;
SELECT COUNT(*) AS FKs
FROM sys.foreign_keys;
SELECT
    i.name AS Indice,
    t.name AS Tabla
FROM sys.indexes i
JOIN sys.tables t ON t.object_id = i.object_id
WHERE t.is_ms_shipped = 0
    AND (i.name LIKE 'IX_%' OR i.name LIKE 'UX_%');
SELECT COUNT(*) AS ClavesPrimarias
FROM sys.key_constraints
WHERE type = 'PK';
SELECT COUNT(*) AS RestriccionesCheck
FROM sys.check_constraints;
SELECT COUNT(*) AS RestriccionesNoConfiables
FROM sys.check_constraints
WHERE is_not_trusted = 1;
SELECT COUNT(*) AS IndicesAdicionales
FROM sys.indexes i
JOIN sys.tables t ON t.object_id = i.object_id
WHERE t.is_ms_shipped = 0
    AND i.index_id > 0
    AND i.is_primary_key = 0
    AND i.is_unique_constraint = 0;
SELECT COUNT(*) AS ChoquesProfesional
FROM (
    SELECT ProfesionalID, Fecha, Hora
    FROM dbo.Cita
    WHERE Estado IN ('PROGRAMADA', 'CONFIRMADA', 'REALIZADA')
    GROUP BY ProfesionalID, Fecha, Hora
    HAVING COUNT(*) > 1
) x;
SELECT COUNT(*) AS ChoquesConsultorio
FROM (
    SELECT ConsultorioID, Fecha, Hora
    FROM dbo.Cita
    WHERE Estado IN ('PROGRAMADA', 'CONFIRMADA', 'REALIZADA')
    GROUP BY ConsultorioID, Fecha, Hora
    HAVING COUNT(*) > 1
) x;