-- Consulta de solo lectura usada para la captura histórica E06_02.
-- Los ID pertenecen a las ejecuciones reales del 29-11-2026; no reinicia el Job.
USE msdb;
GO
SELECT TOP (12)
    instance_id,
    step_id,
    run_status,
    run_date,
    run_time,
    CASE
        WHEN step_id = 2 AND run_status = 0
            THEN SUBSTRING(message, CHARINDEX('Fallo', message), 90)
        WHEN step_id = 3
            THEN SUBSTRING(message, CHARINDEX('Notific', message), 90)
        ELSE LEFT(message, 80)
    END AS ExtractoMensaje
FROM dbo.sysjobhistory
WHERE job_id = (SELECT job_id FROM dbo.sysjobs WHERE name = N'NS_Control_Diario')
  AND (step_id = 0 OR run_status = 0 OR instance_id = 1098)
ORDER BY instance_id DESC;
GO
