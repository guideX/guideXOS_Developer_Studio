# GUIDEXOS_NATIVE_BUILD_RECIPE_V1
[CmdletBinding()]
param(
    [AllowEmptyString()][string]$SdkInclude = "",
    [AllowEmptyString()][string]$ToolchainRoot = "",
    [ValidateSet("Debug", "DebugSymbols")][string]$Configuration = "Debug",
    [AllowEmptyString()][string]$ServerRoot = ""
)

$ErrorActionPreference = "Stop"
$fixtureRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$fixtureRoot = [IO.Path]::GetFullPath($fixtureRoot)
$source = [IO.Path]::GetFullPath((Join-Path $fixtureRoot "src\main.cpp"))
$output = [IO.Path]::GetFullPath((Join-Path $fixtureRoot "build\bin\amd64\debugger-phase29q-positive.elf"))

function Get-FullPath {
    param([string]$Path, [string]$Description)
    if ([string]::IsNullOrWhiteSpace($Path)) { throw "$Description is required." }
    try { return [IO.Path]::GetFullPath($Path) }
    catch { throw "$Description is not a valid path: '$Path'. $($_.Exception.Message)" }
}

function Test-SamePath {
    param([string]$Left, [string]$Right)
    $normalizedLeft = [IO.Path]::GetFullPath($Left).TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
    $normalizedRight = [IO.Path]::GetFullPath($Right).TrimEnd([IO.Path]::DirectorySeparatorChar, [IO.Path]::AltDirectorySeparatorChar)
    return [string]::Equals($normalizedLeft, $normalizedRight, [StringComparison]::OrdinalIgnoreCase)
}

$sdkIncludeFull = if (-not [string]::IsNullOrWhiteSpace($SdkInclude)) { Get-FullPath $SdkInclude "-SdkInclude" } else { "" }
$toolchainRootFull = if (-not [string]::IsNullOrWhiteSpace($ToolchainRoot)) { Get-FullPath $ToolchainRoot "-ToolchainRoot" } else { "" }
$rootSource = ""
if (-not [string]::IsNullOrWhiteSpace($ServerRoot)) {
    $rootSource = "-ServerRoot"
} elseif (-not [string]::IsNullOrWhiteSpace($env:GUIDEXOS_SERVER_ROOT)) {
    $ServerRoot = $env:GUIDEXOS_SERVER_ROOT
    $rootSource = "GUIDEXOS_SERVER_ROOT"
} elseif ($sdkIncludeFull) {
    $sdkLeaf = Split-Path -Leaf $sdkIncludeFull
    $sdkParent = Split-Path -Parent $sdkIncludeFull
    if ($sdkLeaf -ieq "include" -and (Split-Path -Leaf $sdkParent) -ieq "sdk") {
        $ServerRoot = Split-Path -Parent $sdkParent
        $rootSource = "-SdkInclude"
    }
}
if (-not $rootSource) {
    throw "Server root cannot be established. Pass -ServerRoot, set GUIDEXOS_SERVER_ROOT, or pass -SdkInclude under <ServerRoot>\sdk\include."
}

$serverRootFull = Get-FullPath $ServerRoot "Server root from $rootSource"
if (-not [IO.Directory]::Exists($serverRootFull)) { throw "Server root from $rootSource does not exist: $serverRootFull" }
$producer = Join-Path $serverRootFull "scripts\build-gxsm-debugger-fixture.ps1"
$expectedSdkInclude = Join-Path $serverRootFull "sdk\include"
if (-not [IO.File]::Exists($producer)) { throw "Server root from $rootSource is invalid; compiler producer script is missing: $producer" }
if (-not [IO.Directory]::Exists($expectedSdkInclude)) { throw "Server root from $rootSource is invalid; SDK include directory is missing: $expectedSdkInclude" }
if (-not $sdkIncludeFull) { throw "-SdkInclude must identify the selected Server root's sdk\include directory: $expectedSdkInclude" }
if (-not [IO.Directory]::Exists($sdkIncludeFull)) { throw "-SdkInclude directory does not exist: $sdkIncludeFull" }
if (-not (Test-SamePath $sdkIncludeFull $expectedSdkInclude)) {
    throw "Server root conflict: $rootSource resolves to '$serverRootFull', but -SdkInclude resolves to '$sdkIncludeFull'. Pass matching values."
}
if (-not $toolchainRootFull -or -not [IO.Directory]::Exists($toolchainRootFull)) {
    throw "-ToolchainRoot must name an existing compiler toolchain directory: '$ToolchainRoot'."
}
foreach ($toolName in @("clang++.exe", "ld.lld.exe")) {
    $toolPath = Join-Path $toolchainRootFull $toolName
    if (-not [IO.File]::Exists($toolPath)) { throw "Required hosted build tool is missing: $toolPath" }
}
if (-not [IO.File]::Exists($source)) { throw "GXSM fixture source is missing: $source" }
if (-not (Test-Path -LiteralPath $producer -PathType Leaf)) { throw "GXSM compiler producer is not a file: $producer" }

# The hosted build service removes this exact output before launching the
# recipe. Mirror that freshness guarantee for direct fixture builds too.
if ([IO.File]::Exists($output)) { [IO.File]::Delete($output) }

# SdkInclude and ToolchainRoot are part of the hosted recipe contract. The
# positive artifact intentionally uses the production guideXOS compiler
# backend and final GXSM writer instead of Clang/LLD.
$originalServerRoot = $env:GUIDEXOS_SERVER_ROOT
$originalPath = $env:PATH
$pathEntries = @($toolchainRootFull) + @($originalPath -split ';' | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
$deduplicatedPath = New-Object 'System.Collections.Generic.List[string]'
foreach ($pathEntry in $pathEntries) {
    if (-not @($deduplicatedPath | Where-Object { [string]::Equals($_, $pathEntry, [StringComparison]::OrdinalIgnoreCase) }).Count) {
        $deduplicatedPath.Add($pathEntry)
    }
}
$env:GUIDEXOS_SERVER_ROOT = $serverRootFull
$env:PATH = $deduplicatedPath -join ';'
try {
    & $producer `
        -SourcePath $source `
        -SourceIdentity "src/main.cpp" `
        -OutputPath $output
    $producerExitCode = $LASTEXITCODE
} finally {
    if ($null -eq $originalServerRoot) { Remove-Item Env:GUIDEXOS_SERVER_ROOT -ErrorAction SilentlyContinue }
    else { $env:GUIDEXOS_SERVER_ROOT = $originalServerRoot }
    if ($null -eq $originalPath) { Remove-Item Env:PATH -ErrorAction SilentlyContinue }
    else { $env:PATH = $originalPath }
}
if ($producerExitCode -ne 0) { throw "GXSM compiler producer exited with code ${producerExitCode}: $producer" }
if (-not [IO.File]::Exists($output)) { throw "GXSM compiler producer exited successfully but did not create the expected fixture: $output" }
$artifact = [IO.File]::ReadAllBytes($output)
if ($artifact.Length -lt 4 -or $artifact[0] -ne 0x7f -or $artifact[1] -ne 0x45 -or $artifact[2] -ne 0x4c -or $artifact[3] -ne 0x46) {
    throw "GXSM compiler producer did not create a valid ELF fixture: $output"
}
Write-Host "server_root=$serverRootFull root_source=$rootSource"
Write-Host "toolchain_root=$toolchainRootFull"
Write-Host "artifact=$output bytes=$($artifact.Length) sha256=$((Get-FileHash -LiteralPath $output -Algorithm SHA256).Hash)"
