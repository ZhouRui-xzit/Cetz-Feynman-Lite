$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$outputRoot = Join-Path $projectRoot 'output'
New-Item -ItemType Directory -Force -Path $outputRoot | Out-Null
$tests = @(Get-ChildItem -LiteralPath (Join-Path $projectRoot 'tests') -Filter '*check.typ' -File | Sort-Object Name)
$examples = @(Get-ChildItem -LiteralPath (Join-Path $projectRoot 'examples') -Filter '*.typ' -File | Sort-Object Name)
foreach ($entry in @($tests + $examples)) {
    & typst compile $entry.FullName (Join-Path $outputRoot ($entry.BaseName + '.pdf')) --root $projectRoot
    if ($LASTEXITCODE -ne 0) { throw "Compilation failed: $($entry.Name)" }
    Write-Output "PASS $($entry.Name)"
}
$cases = Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $projectRoot 'tests/invalid-cases.json') | ConvertFrom-Json
if (-not $cases) { throw 'No invalid-input cases found' }
$tempSource = Join-Path $projectRoot 'tests/invalid-temp.typ'
$tempPdf = Join-Path $outputRoot 'invalid-temp.pdf'
try {
    foreach ($case in $cases) {
        $source = '#import "../lib.typ": diagram-data, styles, register-style, render' + "`n" + '#let vs = ((id:"a",at:(0,0)),(id:"b",at:(3,0)))' + "`n" + '#let result = ' + $case.code
        Set-Content -LiteralPath $tempSource -Value $source -Encoding utf8
        $output = (& typst compile $tempSource $tempPdf --root $projectRoot 2>&1 | Out-String)
        if ($LASTEXITCODE -eq 0 -or -not $output.Contains($case.expected)) { throw "Unexpected result for $($case.name): $output" }
        Write-Output "PASS rejects $($case.name)"
    }
} finally {
    if (Test-Path -LiteralPath $tempSource) { Remove-Item -LiteralPath $tempSource }
    if (Test-Path -LiteralPath $tempPdf) { Remove-Item -LiteralPath $tempPdf }
}

# Numbered names handle both single-page and multi-page examples consistently.
foreach ($entry in $examples) {
    & typst compile $entry.FullName (Join-Path $outputRoot ($entry.BaseName + '-{p}.png')) --format png --ppi 140 --root $projectRoot
    if ($LASTEXITCODE -ne 0) { throw "PNG rendering failed: $($entry.Name)" }
    Write-Output "PASS PNG $($entry.Name)"
}
& typst compile (Join-Path $projectRoot 'examples/photon-crossings.typ') (Join-Path $outputRoot 'photon-crossings-transparent.png') --format png --ppi 140 --input transparent=true --root $projectRoot
if ($LASTEXITCODE -ne 0) { throw 'Transparent crossing PNG rendering failed' }
Write-Output 'PASS transparent photon crossing PNG'
Write-Output "PASS all checks: $($tests.Count) test documents, $($cases.Count) invalid-input cases, $($examples.Count) examples"
