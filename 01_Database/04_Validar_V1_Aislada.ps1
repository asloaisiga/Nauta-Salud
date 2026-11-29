param(
    [string]$Instancia = 'FOFO',
    [string]$BasePrueba = 'NautaSalud_V1_Validacion'
)

$ErrorActionPreference = 'Stop'
if ($BasePrueba -notmatch '^[A-Za-z][A-Za-z0-9_]{0,100}$' -or $BasePrueba -eq 'NautaSalud') {
    throw 'Use un nombre de base de laboratorio distinto de NautaSalud.'
}
$raiz = Split-Path $PSScriptRoot -Parent
$salida = Join-Path $raiz '_validacion_v1'
New-Item -ItemType Directory -Force -Path $salida | Out-Null

foreach ($nombre in @('01_Crear_BD_V1.sql','02_Carga_Datos_V1.sql','03_Validacion_V1.sql')) {
    $origen = Join-Path $PSScriptRoot $nombre
    $destino = Join-Path $salida $nombre
    $sql = [IO.File]::ReadAllText($origen,[Text.Encoding]::UTF8).Replace('NautaSalud',$BasePrueba)
    [IO.File]::WriteAllText($destino,$sql,[Text.UTF8Encoding]::new($false))
    & sqlcmd -S $Instancia -E -C -I -f 65001 -b -i $destino -o ($destino+'.txt')
    if ($LASTEXITCODE -ne 0) {
        Get-Content -LiteralPath ($destino+'.txt') -Tail 25
        throw "Falló $nombre. La base de laboratorio no se elimina automáticamente."
    }
    Write-Output "Verificado: $nombre"
}
