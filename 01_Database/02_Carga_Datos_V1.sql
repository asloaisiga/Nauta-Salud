/* Requiere 01_Crear_BD_V1.sql; ejecutar UNA sola vez. */
USE NautaSalud;
GO
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET QUOTED_IDENTIFIER ON;
SET NUMERIC_ROUNDABORT OFF;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
IF EXISTS (SELECT 1 FROM dbo.Cita) THROW 50010, 'Ya existen citas: no duplicar la carga.',1;
BEGIN TRAN;
INSERT dbo.Especialidad (Nombre) VALUES
 (N'Medicina general'),(N'Pediatría'),(N'Cardiología'),(N'Dermatología'),(N'Ginecología'),(N'Medicina interna');
INSERT dbo.Consultorio (Codigo,Piso) VALUES
 (N'C-101',1),(N'C-102',1),(N'C-201',2),(N'C-202',2),(N'C-301',3),(N'C-302',3);
;WITH n AS (SELECT 1 AS i UNION ALL SELECT i+1 FROM n WHERE i<12)
INSERT dbo.Profesional(EspecialidadID,CodigoColegiado,NombreCompleto)
 SELECT ((i-1)%6)+1,CONCAT(N'COL-',RIGHT(CONCAT('000',i),3)),CONCAT(N'Profesional ',i)
 FROM n OPTION (MAXRECURSION 100);
;WITH n AS (SELECT 1 AS i UNION ALL SELECT i+1 FROM n WHERE i<180)
INSERT dbo.Paciente(Identificacion,NombreCompleto,FechaNacimiento,Telefono)
 SELECT CONCAT(N'PAC-',RIGHT(CONCAT('0000',i),4)),CONCAT(N'Paciente de prueba ',i),
 DATEADD(DAY,-(8000+i*37),CONVERT(date,'20261128')),CONCAT(N'8888',RIGHT(CONCAT('0000',i),4))
 FROM n OPTION (MAXRECURSION 0);
/* 720 citas, 500 históricas y 220 futuras. Se evita choque de sala: profesionales 1-6 a las 8, 7-12 a las 9. */
;WITH n AS (SELECT 1 AS i UNION ALL SELECT i+1 FROM n WHERE i<720)
INSERT dbo.Cita(PacienteID,ProfesionalID,ConsultorioID,Fecha,Hora,Estado,Motivo)
 SELECT ((i-1)%180)+1, ((i-1)%12)+1, ((i-1)%6)+1,
 CASE WHEN i<=500 THEN DATEADD(DAY,(i-1)/12,CONVERT(date,'20260901'))
 ELSE DATEADD(DAY,(i-501)/12,CONVERT(date,'20270110')) END,
 CASE WHEN (i-1)%12<6 THEN CONVERT(time(0),'08:00') ELSE CONVERT(time(0),'09:00') END,
 CASE WHEN i<=500 THEN 'REALIZADA' ELSE 'PROGRAMADA' END,
 N'Atención médica ambulatoria'
 FROM n OPTION (MAXRECURSION 0);
;WITH n AS (SELECT 1 AS i UNION ALL SELECT i+1 FROM n WHERE i<500)
INSERT dbo.Consulta(CitaID,FechaAtencion,NotasClinicas)
 SELECT i,DATEADD(MINUTE,DATEDIFF(MINUTE,CONVERT(time(0),'00:00'),c.Hora),CONVERT(datetime2(0),c.Fecha)),CONCAT(N'Consulta histórica ',i,N': signos y seguimiento registrados.')
 FROM n JOIN dbo.Cita c ON c.CitaID=n.i OPTION (MAXRECURSION 0);
;WITH n AS (SELECT 1 AS i UNION ALL SELECT i+1 FROM n WHERE i<660)
INSERT dbo.Diagnostico(ConsultaID,CodigoCIE10,Descripcion)
 SELECT ((i-1)%500)+1,
 CASE i%4 WHEN 0 THEN 'J06.9' WHEN 1 THEN 'I10' WHEN 2 THEN 'E11.9' ELSE 'M54.5' END,
 CASE i%4 WHEN 0 THEN N'Infección respiratoria' WHEN 1 THEN N'Hipertensión esencial'
 WHEN 2 THEN N'Diabetes tipo 2' ELSE N'Dolor lumbar' END FROM n OPTION (MAXRECURSION 0);
;WITH n AS (SELECT 1 AS i UNION ALL SELECT i+1 FROM n WHERE i<520)
INSERT dbo.Prescripcion(ConsultaID,Medicamento,Dosis,DuracionDias)
 SELECT ((i-1)%500)+1, CASE WHEN i%2=0 THEN N'Paracetamol' ELSE N'Losartán' END,
 CASE WHEN i%2=0 THEN N'500 mg cada 8 horas' ELSE N'50 mg cada 24 horas' END, 7+(i%7)
 FROM n OPTION (MAXRECURSION 0);
;WITH n AS (SELECT 1 AS i UNION ALL SELECT i+1 FROM n WHERE i<300)
INSERT dbo.Factura(ConsultaID,Numero,Servicio,Monto,EstadoPago,FechaEmision)
 SELECT i,CONCAT(N'FAC-',RIGHT(CONCAT('00000',i),5)),
 CASE WHEN i%3=0 THEN N'Consulta y electrocardiograma' ELSE N'Consulta ambulatoria' END,
 CAST(350+(i%5)*75 AS decimal(12,2)),CASE WHEN i%4=0 THEN 'PENDIENTE' ELSE 'PAGADA' END,c.Fecha
 FROM n JOIN dbo.Consulta co ON co.ConsultaID=n.i JOIN dbo.Cita c ON c.CitaID=co.CitaID OPTION(MAXRECURSION 0);
COMMIT;
SELECT N'Especialidad' AS Tabla,COUNT(*) Registros FROM dbo.Especialidad UNION ALL
SELECT N'Paciente',COUNT(*) FROM dbo.Paciente UNION ALL
SELECT N'Profesional',COUNT(*) FROM dbo.Profesional UNION ALL
SELECT N'Consultorio',COUNT(*) FROM dbo.Consultorio UNION ALL
SELECT N'Cita',COUNT(*) FROM dbo.Cita UNION ALL
SELECT N'Consulta',COUNT(*) FROM dbo.Consulta UNION ALL
SELECT N'Diagnostico',COUNT(*) FROM dbo.Diagnostico UNION ALL
SELECT N'Prescripcion',COUNT(*) FROM dbo.Prescripcion UNION ALL
SELECT N'Factura',COUNT(*) FROM dbo.Factura UNION ALL
SELECT N'AuditoriaCita',COUNT(*) FROM dbo.AuditoriaCita;
