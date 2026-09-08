$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path $PSScriptRoot -Parent
$outputRoot = Join-Path $projectRoot 'output'
New-Item -ItemType Directory -Force -Path $outputRoot | Out-Null
foreach ($entry in @('tests/check.typ', 'examples/gallery.typ', 'examples/quickstart.typ')) {
    & typst compile (Join-Path $projectRoot $entry) (Join-Path $outputRoot ([IO.Path]::GetFileNameWithoutExtension($entry) + '.pdf')) --root $projectRoot
    if ($LASTEXITCODE -ne 0) { throw "Compilation failed: $entry" }
    Write-Output "PASS $entry"
}
$cases = @(
    @('duplicate vertex', 'diagram-data(vertices: ((id:"a"),(id:"a")))', 'duplicate vertex ID'),
    @('duplicate edge', 'diagram-data(vertices: vs, edges: ((id:"e",from:"a",to:"b"),(id:"e",from:"a",to:"b")))', 'duplicate edge ID'),
    @('unknown endpoint', 'diagram-data(vertices: vs, edges: (("a","missing"),))', 'unknown endpoint'),
    @('unknown particle', 'diagram-data(vertices: vs, edges: (("a","b",(particle:"missing")),))', 'unknown particle style'),
    @('invalid line', 'diagram-data(vertices: vs, edges: (("a","b",(style:(line:"missing"))),))', 'unknown line style'),
    @('invalid marker', 'diagram-data(vertices: ((id:"a",marker:"missing"),))', 'unknown vertex marker'),
    @('invalid momentum', 'diagram-data(vertices: vs, edges: (("a","b",(momentum:(at:0.95,span:0.3))),))', 'invalid momentum interval'),
    @('invalid direction', 'diagram-data(vertices: vs, edges: (("a","b",(arrow:"up")),))', 'invalid arrow direction'),
    @('invalid side', 'diagram-data(vertices: vs, edges: (("a","b",(momentum:(side:"up"))),))', 'invalid momentum side'),
    @('invalid wavelength', 'diagram-data(vertices: vs, edges: (("a","b",(style:(wavelength:0))),))', 'invalid wavelength'),
    @('invalid bend', 'diagram-data(vertices: vs, edges: (("a","b",(bend:2)),))', 'invalid bend'),
    @('invalid coordinate', 'diagram-data(vertices: ((id:"a",at:(0,)),))', 'invalid vertex coordinate'),
    @('conflicting geometry', 'diagram-data(vertices: vs, edges: (("a","b",(bend:0.5,controls:((1,1),(2,1)))),))', 'controls require'),
    @('loop-only parameter', 'diagram-data(vertices: vs, edges: (("a","b",(loop-size:1)),))', 'loop parameters require'),
    @('duplicate preset', 'register-style(styles,"scalar",(line:"solid"))', 'duplicate style name'),
    @('unknown option', 'diagram-data(vertices: vs, edges: (("a","b",(typo:true)),))', 'unknown edge option'),
    @('overlapping boundaries', 'diagram-data(vertices: ((id:"a",at:(0,0),size:0.6),(id:"b",at:(1,0),size:0.6)),edges:(("a","b"),))', 'vertex boundaries overlap')
)
$tempSource = Join-Path $projectRoot 'tests/invalid-temp.typ'
$tempPdf = Join-Path $outputRoot 'invalid-temp.pdf'
try {
    foreach ($case in $cases) {
        $source = '#import "../lib.typ": diagram-data, styles, register-style' + "`n" + '#let vs = ((id:"a",at:(0,0)),(id:"b",at:(3,0)))' + "`n" + '#let result = ' + $case[1]
        Set-Content -LiteralPath $tempSource -Value $source -Encoding utf8
        $output = (& typst compile $tempSource $tempPdf --root $projectRoot 2>&1 | Out-String)
        if ($LASTEXITCODE -eq 0 -or -not $output.Contains($case[2])) { throw "Unexpected result for $($case[0]): $output" }
        Write-Output "PASS rejects $($case[0])"
    }
} finally {
    if (Test-Path -LiteralPath $tempSource) { Remove-Item -LiteralPath $tempSource }
    if (Test-Path -LiteralPath $tempPdf) { Remove-Item -LiteralPath $tempPdf }
}
& typst compile (Join-Path $projectRoot 'examples/gallery.typ') (Join-Path $outputRoot 'gallery-{p}.png') --format png --ppi 130 --root $projectRoot
if ($LASTEXITCODE -ne 0) { throw 'PNG rendering failed' }
Write-Output 'PASS gallery PNG rendering'
