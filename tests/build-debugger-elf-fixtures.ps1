[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$SdkInclude,
    [Parameter(Mandatory = $true)][string]$ToolchainRoot,
    [Parameter(Mandatory = $true)][string]$ReadElfPath
)

$ErrorActionPreference = 'Stop'
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
foreach ($name in @('debugger-phase8', 'debugger-phase9', 'debugger-phase10')) {
    $fixtureRoot = Join-Path $RepoRoot "tests\fixtures\$name"
    $buildScript = Join-Path $fixtureRoot 'build.ps1'
    if (-not (Test-Path -LiteralPath $buildScript -PathType Leaf)) {
        throw "The source-based fixture build script is missing: $buildScript"
    }

    & $buildScript -SdkInclude $SdkInclude -ToolchainRoot $ToolchainRoot -Configuration DebugSymbols
    if ($LASTEXITCODE -ne 0) { throw "Fixture build failed for $name with exit code $LASTEXITCODE." }

    $elfPath = Join-Path $fixtureRoot "build\bin\amd64\$name.elf"
    if (-not (Test-Path -LiteralPath $elfPath -PathType Leaf)) { throw "Fixture ELF was not produced: $elfPath" }
    $header = (& $ReadElfPath -h $elfPath 2>&1 | Out-String)
    if ($LASTEXITCODE -ne 0) { throw "readelf failed for $elfPath" }
    if ($header -notmatch 'Class:\s+ELF64' -or
        $header -notmatch 'Data:\s+2''s complement, little endian' -or
        $header -notmatch 'Type:\s+EXEC' -or
        $header -notmatch 'Machine:\s+Advanced Micro Devices X86-64') {
        throw "Fixture is not a valid little-endian AMD64 ET_EXEC ELF: $elfPath"
    }

    $item = Get-Item -LiteralPath $elfPath
    $hash = (Get-FileHash -LiteralPath $elfPath -Algorithm SHA256).Hash
    Write-Host "DEBUGGER_FIXTURE_PASS name=$name bytes=$($item.Length) sha256=$hash"
}
