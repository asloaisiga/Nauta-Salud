/* Ventana B en otra conexión, mientras A conserva transacción abierta. */
USE NautaSalud;
GO
SELECT @@SPID AS SesionB;
SET LOCK_TIMEOUT 15000; /* espera máxima 15 segundos, no indefinida */
BEGIN TRY
 UPDATE dbo.Paciente SET Telefono=N'77770002' WHERE PacienteID=1;
 SELECT N'Operación completada' Resultado;
END TRY BEGIN CATCH
 SELECT ERROR_NUMBER() AS NumeroError,ERROR_MESSAGE() AS Mensaje;
END CATCH;
SET LOCK_TIMEOUT -1;
