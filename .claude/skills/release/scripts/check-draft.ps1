# Confere a release de uma tag sem baixar arquivos: estado, os dois zips e o SHA256SUMS.txt.
# Uso: .\.claude\skills\release\scripts\check-draft.ps1 -Tag v0.2.0
param([Parameter(Mandatory = $true)][string]$Tag)

$ErrorActionPreference = 'Stop'
$json = gh release view $Tag --json isDraft,isPrerelease,url,assets
if ($LASTEXITCODE -ne 0) { exit 1 }
$release = $json | ConvertFrom-Json
$version = [regex]::Escape($Tag.TrimStart('v'))
$problems = @()

$ce = @($release.assets | Where-Object { $_.name -match "^firebird-tools-$version\.\d{12}\.zip$" })
$ee = @($release.assets | Where-Object { $_.name -match "^firebird-tools-ee-$version\.\d{12}\.zip$" })
$sums = @($release.assets | Where-Object { $_.name -eq 'SHA256SUMS.txt' })
if ($ce.Count -ne 1) { $problems += "Esperado 1 zip do CE, encontrados $($ce.Count)." }
if ($ee.Count -ne 1) { $problems += "Esperado 1 zip do Enterprise, encontrados $($ee.Count)." }
if ($sums.Count -ne 1) { $problems += 'Falta o SHA256SUMS.txt.' }

if (-not $problems) {
    # Reconstrói o arquivo como o passo "Reunir os zips" do build.yml o grava e compara com o digest que o GitHub informa.
    $text = -join (@($ce[0], $ee[0]) | ForEach-Object { "$($_.digest -replace '^sha256:', '')  $($_.name)`r`n" })
    $sha = [System.Security.Cryptography.SHA256]::Create()
    $hash = [System.BitConverter]::ToString($sha.ComputeHash([System.Text.Encoding]::ASCII.GetBytes($text)))
    $expected = 'sha256:' + $hash.Replace('-', '').ToLower()
    if ($expected -ne $sums[0].digest) { $problems += 'O SHA256SUMS.txt não confere com os zips.' }
}

Write-Host "Rascunho: $($release.isDraft)  Pré-release: $($release.isPrerelease)"
Write-Host $release.url
$release.assets | ForEach-Object { Write-Host "  $($_.name) ($($_.size) bytes)" }
if ($problems) {
    $problems | ForEach-Object { Write-Host $_ }
    exit 1
}
Write-Host 'Zips e SHA256SUMS.txt conferem.'
