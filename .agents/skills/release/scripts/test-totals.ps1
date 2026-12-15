# Soma os relatórios do surefire por módulo, depois de um .\mvnw verify. Sai com 1 se houver falha, erro ou nenhum relatório.
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '../../../..')).Path

$reports = @(Get-ChildItem (Join-Path $root 'bundles/*/target/surefire-reports/TEST-*.xml') -ErrorAction SilentlyContinue)
if (-not $reports) {
    Write-Host 'Nenhum relatório do surefire: os testes não rodaram.'
    exit 1
}

$broken = 0
foreach ($module in $reports | Group-Object { $_.Directory.Parent.Parent.Name }) {
    $tests = 0; $failures = 0; $errors = 0; $skipped = 0
    foreach ($report in $module.Group) {
        $xml = New-Object System.Xml.XmlDocument
        $xml.Load($report.FullName)
        $suite = $xml.DocumentElement
        $tests += [int]$suite.tests
        $failures += [int]$suite.failures
        $errors += [int]$suite.errors
        $skipped += [int]$suite.skipped
    }
    $broken += $failures + $errors
    Write-Host "$($module.Name): Tests run: $tests, Failures: $failures, Errors: $errors, Skipped: $skipped"
}
if ($broken) { exit 1 }
