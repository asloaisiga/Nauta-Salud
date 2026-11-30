/* Consulta de solo lectura usada para E03_04_ComparacionRecuperada.png.
   El teléfono corresponde al dato sintético del PacienteID=1. */
SELECT N'Principal actual' AS Origen, PacienteID, Telefono
FROM NautaSalud.dbo.Paciente WHERE PacienteID = 1
UNION ALL
SELECT N'Copia restaurada' AS Origen, PacienteID, Telefono
FROM NautaSalud_Recuperacion.dbo.Paciente WHERE PacienteID = 1;
