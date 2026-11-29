-- Consulta de solo lectura usada para E04_01 en SSMS.
-- Muestra metadatos locales reales junto con las seis filas devueltas por el sinónimo.
USE NautaSalud;
GO
SELECT TOP (6)
    s.name AS LinkedServer,
    y.name AS Sinonimo,
    e.EspecialidadID,
    e.Nombre
FROM dbo.EspecialidadesExternas AS e
CROSS JOIN sys.synonyms AS y
CROSS JOIN sys.servers AS s
WHERE y.name = N'EspecialidadesExternas'
  AND s.name = N'SRV_NAUTASALUD'
ORDER BY e.EspecialidadID;
GO
