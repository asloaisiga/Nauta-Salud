
USE NautaSalud;
GO

/* TRIGGER 1: Protección de citas históricas. */
CREATE OR ALTER TRIGGER dbo.tr_Cita_IntegridadHistorica
ON dbo.Cita
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM deleted d
        LEFT JOIN inserted i
            ON i.CitaID = d.CitaID
        WHERE (
            d.Estado = 'REALIZADA'
            OR EXISTS (
                SELECT 1
                FROM dbo.Consulta co
                WHERE co.CitaID = d.CitaID
            )
        )
        AND (
            i.CitaID IS NULL
            OR i.PacienteID <> d.PacienteID
            OR i.ProfesionalID <> d.ProfesionalID
            OR i.ConsultorioID <> d.ConsultorioID
            OR i.Fecha <> d.Fecha
            OR i.Hora <> d.Hora
            OR i.Estado <> 'REALIZADA'
        )
    )
        THROW 51010,
        'No puede alterarse ni eliminarse una cita con atención histórica.',
        1;
END;
GO

/* TRIGGER 2: Auditoría de cambios de estado. */
CREATE OR ALTER TRIGGER dbo.tr_Cita_Auditoria
ON dbo.Cita
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.AuditoriaCita (
        CitaID,
        EstadoAnterior,
        EstadoNuevo,
        UsuarioSQL
    )
    SELECT
        i.CitaID,
        d.Estado,
        i.Estado,
        ORIGINAL_LOGIN()
    FROM inserted i
    INNER JOIN deleted d
        ON d.CitaID = i.CitaID
    WHERE i.Estado <> d.Estado;
END;
GO

/* TRIGGER 3: Protección de consultas. */
CREATE OR ALTER TRIGGER dbo.tr_Consulta_NoEliminar
ON dbo.Consulta
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        THROW 51011,
        'Prohibido eliminar consultas históricas.',
        1;
END;
GO

/* TRIGGER 4: Protección de diagnósticos. */
CREATE OR ALTER TRIGGER dbo.tr_Diagnostico_NoEliminar
ON dbo.Diagnostico
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        THROW 51012,
        'Prohibido eliminar diagnósticos históricos.',
        1;
END;
GO

/* TRIGGER 5: Protección de prescripciones. */
CREATE OR ALTER TRIGGER dbo.tr_Prescripcion_NoEliminar
ON dbo.Prescripcion
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        THROW 51013,
        'Prohibido eliminar prescripciones históricas.',
        1;
END;
GO

/* TRIGGER 6: Protección de facturas. */
CREATE OR ALTER TRIGGER dbo.tr_Factura_NoEliminar
ON dbo.Factura
INSTEAD OF DELETE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM deleted)
        THROW 51014,
        'Prohibido eliminar facturas históricas.',
        1;
END;
GO

PRINT 'Triggers de integridad y auditoría implementados.';
