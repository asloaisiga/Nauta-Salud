param([string]$Instancia = 'FOFO')

$ErrorActionPreference = 'Stop'
$salida = Join-Path (Split-Path $PSScriptRoot -Parent) '11_Evidencias\09_Concurrencia'
New-Item -ItemType Directory -Force -Path $salida | Out-Null
$archivoA = Join-Path $salida 'sesion_a.txt'
$archivoB = Join-Path $salida 'sesion_b.txt'
$archivoC = Join-Path $salida 'diagnostico.txt'

$sesionA = Start-Job -ArgumentList $Instancia,$archivoA -ScriptBlock {
    param($servidor,$archivo)
    & sqlcmd -S $servidor -E -C -I -b -W -s '|' -Q "USE NautaSalud; SET XACT_ABORT ON; SELECT @@SPID AS SesionA; BEGIN TRAN; UPDATE dbo.Paciente SET Telefono=N'77770001' WHERE PacienteID=1; SELECT @@TRANCOUNT AS TransaccionesAbiertas; WAITFOR DELAY '00:00:12'; ROLLBACK; SELECT @@TRANCOUNT AS TransaccionesFinales;" -o $archivo
    if ($LASTEXITCODE -ne 0) { throw 'Falló sesión A' }
}
try {
    Start-Sleep -Seconds 2
    $sesionB = Start-Job -ArgumentList $Instancia,$archivoB -ScriptBlock {
        param($servidor,$archivo)
        & sqlcmd -S $servidor -E -C -I -b -W -s '|' -Q "USE NautaSalud; SET XACT_ABORT ON; SET LOCK_TIMEOUT 20000; SELECT @@SPID AS SesionB; BEGIN TRAN; UPDATE dbo.Paciente SET Telefono=N'77770002' WHERE PacienteID=1; SELECT N'Actualización tras liberación' AS Resultado; ROLLBACK; SELECT @@TRANCOUNT AS TransaccionesFinales;" -o $archivo
        if ($LASTEXITCODE -ne 0) { throw 'Falló sesión B' }
    }
    Start-Sleep -Seconds 2
    & sqlcmd -S $Instancia -E -C -I -b -W -s '|' -i (Join-Path $PSScriptRoot '04_Diagnostico_Bloqueo.sql') -o $archivoC
    if ($LASTEXITCODE -ne 0) { throw 'Falló diagnóstico' }
    Get-Content -LiteralPath $archivoC -TotalCount 18
}
finally {
    if ($sesionA) { Wait-Job $sesionA -Timeout 30 | Out-Null; Receive-Job $sesionA -ErrorAction Continue; Remove-Job $sesionA -Force }
    if ($sesionB) { Wait-Job $sesionB -Timeout 30 | Out-Null; Receive-Job $sesionB -ErrorAction Continue; Remove-Job $sesionB -Force }
}
& sqlcmd -S $Instancia -E -C -I -b -W -s '|' -Q "USE NautaSalud; SELECT PacienteID,Telefono FROM dbo.Paciente WHERE PacienteID=1;" -o (Join-Path $salida 'verificacion_final.txt')
if ($LASTEXITCODE -ne 0) { throw 'Falló verificación final' }
