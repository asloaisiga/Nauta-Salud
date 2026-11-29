USE NautaSalud;
GO

CREATE OR ALTER FUNCTION dbo.fn_EdadPaciente(
    @FechaNacimiento DATE,
    @FechaReferencia DATE
)
RETURNS INT
AS
BEGIN
    IF @FechaNacimiento IS NULL
        OR @FechaReferencia IS NULL
        OR @FechaNacimiento > @FechaReferencia
        RETURN NULL;

    RETURN DATEDIFF(YEAR, @FechaNacimiento, @FechaReferencia)
        - CASE
            WHEN DATEADD(
                YEAR,
                DATEDIFF(YEAR, @FechaNacimiento, @FechaReferencia),
                @FechaNacimiento
            ) > @FechaReferencia
            THEN 1
            ELSE 0
          END;
END;
GO

SELECT TOP 5
    PacienteID,
    NombreCompleto,
    dbo.fn_EdadPaciente(
        FechaNacimiento,
        CONVERT(DATE, GETDATE())
    ) AS Edad
FROM dbo.Paciente
ORDER BY PacienteID;