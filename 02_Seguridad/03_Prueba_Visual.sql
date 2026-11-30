-- Prueba ejecutada en SSMS para E02_02; no prueba autenticación del login SQL.
-- Usa una tabla variable de sesión y revierte la suplantación con REVERT.
USE NautaSalud;
GO
DECLARE @Prueba TABLE
(
    Operacion nvarchar(60),
    Resultado nvarchar(20),
    Detalle nvarchar(150)
);
EXECUTE AS USER = N'ns_operador';
BEGIN TRY
    DECLARE @Filas int;
    SELECT @Filas = COUNT(*) FROM dbo.vw_AgendaPublica;
    INSERT @Prueba VALUES
        (N'Leer vw_AgendaPublica', N'PERMITIDO', CONCAT(@Filas, N' filas visibles'));
END TRY
BEGIN CATCH
    INSERT @Prueba VALUES
        (N'Leer vw_AgendaPublica', N'ERROR', ERROR_MESSAGE());
END CATCH;
BEGIN TRY
    EXEC(N'SELECT TOP (1) PacienteID FROM dbo.Paciente');
    INSERT @Prueba VALUES
        (N'Leer dbo.Paciente', N'INESPERADO', N'SELECT ejecutado');
END TRY
BEGIN CATCH
    INSERT @Prueba VALUES
        (N'Leer dbo.Paciente', N'DENEGADO',
         CONCAT(ERROR_NUMBER(), N': ', LEFT(ERROR_MESSAGE(), 110)));
END CATCH;
REVERT;
SELECT * FROM @Prueba;
GO
