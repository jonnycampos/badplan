#!/usr/bin/env pwsh
param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("dev", "staging", "prod")]
    [string]$Env
)

Write-Host "`n🔧 Configurando entorno BadPlan: $Env" -ForegroundColor Cyan

$normalizedEnv = if ($Env -eq "prod") { "production" } else { $Env }

# Google services Android
$srcGoogleServices = "android/app/google-services.json.$normalizedEnv"
$dstGoogleServices = "android/app/google-services.json"
if (Test-Path $srcGoogleServices) {
    Copy-Item -Path $srcGoogleServices -Destination $dstGoogleServices -Force
    Write-Host "✅ google-services.json actualizado para $normalizedEnv" -ForegroundColor Green
}

$env:BUILD_ENV = $Env
Write-Host "✅ Entorno listo: $Env`n" -ForegroundColor Green
