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
$cases = @(
    @('negative momentum label offset', 'diagram-data(vertices:vs,edges:(("a","b",(momentum:(label-offset:-0.1))),))', 'invalid momentum label offset'),
    @('length momentum label offset', 'diagram-data(vertices:vs,edges:(("a","b",(momentum:(label-offset:1pt))),))', 'invalid momentum label offset'),
    @('infinite momentum label offset', 'diagram-data(vertices:vs,edges:(("a","b",(momentum:(label-offset:calc.inf))),))', 'invalid momentum label offset'),
    @('invalid external gap', 'diagram-data(layout:(external-gap:0))', 'external-gap must be finite and positive'),
    @('unknown layout key', 'diagram-data(layout:(typo:true))', 'unknown layout option'),
    @('unknown main vertex', 'diagram-data(vertices:vs,layout:(main-lines:(("a","missing"),)))', 'unknown main-line vertex'),
    @('duplicate main vertex', 'diagram-data(vertices:vs,edges:(("a","b"),),layout:(main-lines:(("a","b","a"),)))', 'main-lines cannot repeat'),
    @('disconnected main vertices', 'diagram-data(vertices:vs,layout:(main-lines:(("a","b"),)))', 'not connected'),
    @('invalid external order', 'diagram-data(("i","a"),incoming:("i",),layout:(incoming-order:("a",)))', 'incoming-order must list'),
    @('fixed main alignment', 'diagram-data(vertices:((id:"a",at:(0,0)),(id:"b",at:(2,1))),edges:(("a","b"),),layout:(main-lines:(("a","b"),)))', 'conflicting main-line alignment'),
    @('fixed main order', 'diagram-data(vertices:vs,edges:(("a","b"),),layout:(main-lines:(("b","a"),)))', 'fixed positions violate order'),
    @('external main order conflict', 'diagram-data(("i","a"),("a","o"),("j","b"),("b","k"),incoming:("i","j"),outgoing:("o","k"),layout:(main-lines:(("i","a","o"),("j","b","k")),incoming-order:("j","i")))', 'fixed positions violate order'),
    @('invalid route side', 'diagram-data(vertices:vs,edges:(("a","b",(route:(side:"left"))),))', 'invalid route side'),
    @('invalid route level', 'diagram-data(vertices:vs,edges:(("a","b",(route:(level:0))),))', 'positive integer'),
    @('route bend conflict', 'diagram-data(vertices:vs,edges:(("a","b",(bend:0.2,route:(:))),))', 'route requires'),
    @('route controls conflict', 'diagram-data(vertices:vs,edges:(("a","b",(controls:((1,1),(2,1)),route:(:))),))', 'route requires'),
    @('route loop conflict', 'diagram-data(vertices:vs,edges:(("a","a",(route:(:))),))', 'route requires'),
    @('invalid crossing gap', 'render(diagram-data(vertices: vs, edges: (("a","b"),)),crossing-gap:-1)', 'invalid crossing-gap'),
    @('explicit edge through vertex', 'diagram-data(vertices: ((id:"a",at:(0,0)),(id:"b",at:(2,0)),(id:"c",at:(4,0))),edges:(("a","c",(bend:0)),))', 'passes through non-endpoint vertex b'),
    @('explicit cubic through vertex', 'diagram-data(vertices: ((id:"a",at:(0,0)),(id:"b",at:(2,0)),(id:"c",at:(4,0))),edges:(("a","c",(controls:((1,0),(3,0)))),))', 'passes through non-endpoint vertex b'),
    @('explicit loop through vertex', 'diagram-data(vertices: ((id:"a",at:(0,0)),(id:"b",at:(0,1.3))),edges:(("a","a",(loop-angle:90deg)),))', 'passes through non-endpoint vertex b'),
    @('blocked automatic edge', 'diagram-data(vertices: ((id:"a",at:(0,0)),(id:"b",at:(2,0),size:10),(id:"c",at:(4,0))),edges:(("a","c"),))', 'passes through non-endpoint vertex b'),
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
        $source = '#import "../lib.typ": diagram-data, styles, register-style, render' + "`n" + '#let vs = ((id:"a",at:(0,0)),(id:"b",at:(3,0)))' + "`n" + '#let result = ' + $case[1]
        Set-Content -LiteralPath $tempSource -Value $source -Encoding utf8
        $output = (& typst compile $tempSource $tempPdf --root $projectRoot 2>&1 | Out-String)
        if ($LASTEXITCODE -eq 0 -or -not $output.Contains($case[2])) { throw "Unexpected result for $($case[0]): $output" }
        Write-Output "PASS rejects $($case[0])"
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
