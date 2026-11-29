
USE NautaSalud;
GO

DECLARE @FechaPrueba DATE =
    DATEADD(DAY, 365, CONVERT(DATE, GETDATE()));

WHILE EXISTS (
    SELECT 1
    FROM dbo.Cita
    WHERE Fecha = @FechaPrueba
        AND Hora = '10:30'
        AND Estado IN (
            'PROGRAMADA',
            'CONFIRMADA',
            'REALIZADA'
        )
        AND (ProfesionalID = 1 OR ConsultorioID = 1)
)
BEGIN
    SET @FechaPrueba = DATEADD(DAY, 1, @FechaPrueba);
END;

BEGIN TRY
    BEGIN TRANSACTION;

    EXEC dbo.usp_ProgramarCita
        @PacienteID = 1,
        @ProfesionalID = 1,
        @ConsultorioID = 1,
        @Fecha = @FechaPrueba,
        @Hora = '10:30',
        @Motivo = N'Prueba de cita válida';

    SELECT
        N'Programación válida' AS Prueba,
        N'CORRECTO' AS Resultado;

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        ERROR_NUMBER() AS Error,
        ERROR_MESSAGE() AS Mensaje;
END CATCH;
GO

DECLARE @FechaColision DATE =
    DATEADD(DAY, 365, CONVERT(DATE, GETDATE()));

WHILE EXISTS (
    SELECT 1
    FROM dbo.Cita
    WHERE Fecha = @FechaColision
        AND Hora = '11:30'
        AND Estado IN (
            'PROGRAMADA',
            'CONFIRMADA',
            'REALIZADA'
        )
        AND (
            ProfesionalID = 1
            OR ConsultorioID IN (1, 2)
        )
)
BEGIN
    SET @FechaColision =
        DATEADD(DAY, 1, @FechaColision);
END;

BEGIN TRY
    BEGIN TRANSACTION;

    EXEC dbo.usp_ProgramarCita
        1, 1, 1, @FechaColision,
        '11:30', N'Primera cita de prueba';

    EXEC dbo.usp_ProgramarCita
        2, 1, 2, @FechaColision,
        '11:30', N'Cita simultánea';

    ROLLBACK TRANSACTION;

    SELECT
        N'INCORRECTO: se permitió una cita simultánea'
        AS Resultado;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        CASE
            WHEN ERROR_NUMBER() IN (2601, 2627)
                THEN N'CORRECTO: cita simultánea rechazada'
            ELSE N'ERROR INESPERADO'
        END AS Resultado,
        ERROR_NUMBER() AS Error,
        ERROR_MESSAGE() AS Mensaje;
END CATCH;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    DECLARE @CitasPrueba TABLE (
        CitaID INT PRIMARY KEY
    );

    INSERT INTO @CitasPrueba (CitaID)
    SELECT TOP (3) CitaID
    FROM dbo.Cita
    WHERE Estado = 'PROGRAMADA'
    ORDER BY CitaID;

    DECLARE @AuditoriaAntes BIGINT;

    SELECT @AuditoriaAntes =
        ISNULL(MAX(AuditoriaID), 0)
    FROM dbo.AuditoriaCita;

    UPDATE c
    SET Estado = 'CONFIRMADA'
    FROM dbo.Cita c
    INNER JOIN @CitasPrueba p
        ON c.CitaID = p.CitaID;

    SELECT @@ROWCOUNT AS CitasActualizadas;

    SELECT
        a.AuditoriaID,
        a.CitaID,
        a.EstadoAnterior,
        a.EstadoNuevo,
        a.FechaEvento,
        a.UsuarioSQL
    FROM dbo.AuditoriaCita a
    INNER JOIN @CitasPrueba p
        ON a.CitaID = p.CitaID
    WHERE a.AuditoriaID > @AuditoriaAntes
    ORDER BY a.AuditoriaID;

    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        ERROR_NUMBER() AS Error,
        ERROR_MESSAGE() AS Mensaje;
END CATCH;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    UPDATE dbo.Cita
    SET Estado = 'CANCELADA'
    WHERE CitaID IN (1, 2);

    ROLLBACK TRANSACTION;

    SELECT
        N'INCORRECTO: se permitió modificar citas históricas'
        AS Resultado;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        CASE
            WHEN ERROR_NUMBER() = 51010
                THEN N'CORRECTO: historial protegido'
            ELSE N'ERROR INESPERADO'
        END AS Resultado,
        ERROR_NUMBER() AS Error,
        ERROR_MESSAGE() AS Mensaje;
END CATCH;
GO

BEGIN TRY
    BEGIN TRANSACTION;

    DELETE FROM dbo.Consulta
    WHERE ConsultaID IN (1, 2);

    ROLLBACK TRANSACTION;

    SELECT
        N'INCORRECTO: se permitió eliminar consultas'
        AS Resultado;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    SELECT
        CASE
            WHEN ERROR_NUMBER() = 51011
                THEN N'CORRECTO: eliminación rechazada'
            ELSE N'ERROR INESPERADO'
        END AS Resultado,
        ERROR_NUMBER() AS Error,
        ERROR_MESSAGE() AS Mensaje;
END CATCH;
GO

SELECT COUNT(*) AS TotalCitas
FROM dbo.Cita;

SELECT COUNT(*) AS TotalConsultas
FROM dbo.Consulta;

SELECT COUNT(*) AS TotalAuditorias
FROM dbo.AuditoriaCita;

SELECT @@TRANCOUNT AS TransaccionesAbiertas;
GO
