USE NautaSalud;
GO
/* Catálogo sintético de la segunda instancia; no expone información de pacientes. */
IF NOT EXISTS (SELECT 1 FROM sys.synonyms WHERE name=N'EspecialidadesExternas' AND schema_id=SCHEMA_ID(N'dbo'))
 EXEC(N'CREATE SYNONYM dbo.EspecialidadesExternas FOR [SRV_NAUTASALUD].[NautaSalud_Interop].[dbo].[EspecialidadReferencia]');
GO
SELECT TOP (6) EspecialidadID,Nombre FROM dbo.EspecialidadesExternas ORDER BY EspecialidadID;
GO
