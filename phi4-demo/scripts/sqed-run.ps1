$ErrorActionPreference = 'Stop'
$demoRoot = Split-Path $PSScriptRoot -Parent
$outputRoot = Join-Path $demoRoot 'output'
New-Item -ItemType Directory -Force -Path $outputRoot | Out-Null
foreach ($entry in @('tests/check.typ', 'tests/sqed-check.typ', 'tests/stress-check.typ', 'src/demo.typ', 'src/cetz-examples.typ', 'src/sqed-example.typ', 'src/sqed-demo.typ', 'src/stress-demo.typ')) {
    $sourcePath = Join-Path $demoRoot $entry
    & typst compile $sourcePath (Join-Path $outputRoot ([IO.Path]::GetFileNameWithoutExtension($sourcePath) + '.pdf')) --root $demoRoot
    if ($LASTEXITCODE -ne 0) { throw "Compilation failed: $entry" }
    Write-Output "PASS $entry"
}
$invalidCases = @(
    @('charge flow', '("i","a"),("b","a"),("a","b",(particle:"photon")),("b","o")', 'scalar-qed requires one incoming'),
    @('missing photon', '("i","a"),("a","o")', 'scalar-qed requires one or two photons'),
    @('three photons', '("i","a"),("a","o"),("a","a",(particle:"photon")),("a","a",(particle:"photon"))', 'scalar-qed requires one or two photons'),
    @('photon-only vertex', '("i","a",(particle:"photon")),("a","o",(particle:"photon")),("a","a",(particle:"photon"))', 'scalar-qed requires one incoming'),
    @('unknown particle', '("i","a"),("a","o"),("a","a",(particle:"gluon"))', 'unknown particle'),
    @('disconnected vacuum component', '("i","a"),("a","o"),("a","a",(particle:"photon")),("b","b"),("b","b",(particle:"photon"))', 'disconnected interaction graph')
)
$tempSource = Join-Path $PSScriptRoot 'sqed-invalid-temp.typ'
try {
    foreach ($entry in $invalidCases) {
        $source = '#import "../src/feynman.typ": diagram-data' + "`n" + '#let r = diagram-data(' + $entry[1] + ', incoming:("i",), outgoing:("o",), theory:"scalar-qed")'
        Set-Content -LiteralPath $tempSource -Value $source
        $oldPreference = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        $output = (& typst compile $tempSource (Join-Path $outputRoot 'sqed-invalid-temp.pdf') --root $demoRoot 2>&1 | Out-String)
        $exitCode = $LASTEXITCODE
        $ErrorActionPreference = $oldPreference
        if ($exitCode -eq 0 -or -not $output.Contains($entry[2])) { throw "Unexpected result for $($entry[0]): $output" }
        Write-Output "PASS rejects $($entry[0])"
    }
} finally {
    if (Test-Path -LiteralPath $tempSource) { Remove-Item -LiteralPath $tempSource }
}
