# Estrategia de recuperación

**Antes de pruebas destructivas:** ejecutar respaldo completo, `RESTORE VERIFYONLY`, y anotar recuentos de filas y teléfono del PacienteID=1. La prueba de pérdida modifica un dato no clínico; la recuperación ocurre **en una base separada** para no poner en riesgo la base principal.

**Propuesta operativa:** backup FULL diario; LOG cada 30 minutos si el modelo es FULL, con cadena inicializada mediante un primer FULL y respaldo periódico real de log; conservar varias copias y practicar restauración. Una base en FULL sin backups de log regulares no alcanza recuperación punto-en-tiempo. Definir retención y RPO/RTO según necesidades institucionales (propuesta académica: RPO 30 min, RTO 2 h; no garantizados sin ensayo).

**Evidencias:** captura de backup, VERIFYONLY, FILELISTONLY, restauración completa, comparación del valor original y recuperado. No versionar `.bak` con datos clínicos reales.
