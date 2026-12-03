# Confere que POMs, manifests e features têm a mesma versão e, com -Tag, que a tag é v<versão>.
# Uso: .\releng\check-version.ps1 [-Tag v0.2.0]
param([string]$Tag = '')

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent

function Read-Xml([string]$path) {
    $xml = New-Object System.Xml.XmlDocument
    $xml.Load($path)
    return $xml
}

$parent = Read-Xml (Join-Path $root 'pom.xml')
$snapshot = $parent.project.version
if ($snapshot -notmatch '^(\d+\.\d+\.\d+)-SNAPSHOT$') {
    throw "A versão do pom.xml deve ser X.Y.Z-SNAPSHOT, e é '$snapshot'."
}
$version = $Matches[1]
$errors = @()

foreach ($module in $parent.project.modules.module) {
    $dir = Join-Path $root $module

    $found = (Read-Xml (Join-Path $dir 'pom.xml')).project.parent.version
    if ($found -ne $snapshot) { $errors += "$module/pom.xml: $found, esperado $snapshot" }

    $manifest = Join-Path $dir 'META-INF/MANIFEST.MF'
    if (Test-Path $manifest) {
        $found = (Select-String -Path $manifest -Pattern '^Bundle-Version:\s*(\S+)').Matches[0].Groups[1].Value
        if ($found -ne "$version.qualifier") { $errors += "$module/META-INF/MANIFEST.MF: $found, esperado $version.qualifier" }
    }

    $feature = Join-Path $dir 'feature.xml'
    if (Test-Path $feature) {
        $found = (Read-Xml $feature).feature.version
        if ($found -ne "$version.qualifier") { $errors += "$module/feature.xml: $found, esperado $version.qualifier" }
    }
}

if ($Tag -and $Tag -cne "v$version") {
    $errors += "A tag '$Tag' não bate com a versão do projeto: esperada v$version."
}

if ($errors) {
    $errors | ForEach-Object { Write-Host $_ }
    exit 1
}
Write-Host "Versão $version conferida."
