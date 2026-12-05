[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$ServerRoot,
    [Parameter(Mandatory = $true)][string]$ToolchainRoot,
    [string]$EvidenceRoot = ''
)

$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
$fixtureSourceRoot = Join-Path $repoRoot 'tests\fixtures\debugger-phase29q-positive'
$fixtureBuildScript = Join-Path $fixtureSourceRoot 'build.ps1'
$ServerRoot = [IO.Path]::GetFullPath($ServerRoot)
$ToolchainRoot = [IO.Path]::GetFullPath($ToolchainRoot)

if (-not [IO.Directory]::Exists($ServerRoot)) { throw "Verified Server root does not exist: $ServerRoot" }
if (-not [IO.Directory]::Exists($ToolchainRoot)) { throw "Toolchain root does not exist: $ToolchainRoot" }
foreach ($toolName in @('clang++.exe', 'ld.lld.exe')) {
    $toolPath = Join-Path $ToolchainRoot $toolName
    if (-not [IO.File]::Exists($toolPath)) { throw "Hosted build tool is missing: $toolPath" }
}
if (-not [IO.File]::Exists((Join-Path $ServerRoot 'scripts\build-gxsm-debugger-fixture.ps1'))) {
    throw "Server root does not contain the GXSM compiler producer: $ServerRoot"
}
if (-not [IO.File]::Exists($fixtureBuildScript)) { throw "GXSM fixture build script is missing: $fixtureBuildScript" }

if (-not $EvidenceRoot) {
    $EvidenceRoot = Join-Path ([IO.Path]::GetTempPath()) ('DBG-RECOVERY1R2-gxsm-env-' + [Guid]::NewGuid().ToString('N').Substring(0, 10))
}
$EvidenceRoot = [IO.Path]::GetFullPath($EvidenceRoot)
if ([IO.Directory]::Exists($EvidenceRoot) -or [IO.File]::Exists($EvidenceRoot)) {
    throw "Evidence root already exists; refusing to reuse it: $EvidenceRoot"
}
[IO.Directory]::CreateDirectory($EvidenceRoot) | Out-Null

$trackedFixtureFiles = @('CMakeLists.txt', 'README.md', 'app\app.json', 'build.ps1', 'guidexos.project', 'src\main.cpp')
$powershell = Join-Path $env:WINDIR 'System32\WindowsPowerShell\v1.0\powershell.exe'
if (-not [IO.File]::Exists($powershell)) { throw "Windows PowerShell executable is missing: $powershell" }

function ConvertTo-WindowsCommandLineArgument {
    param([string]$Value)
    $builder = [System.Text.StringBuilder]::new()
    [void]$builder.Append('"')
    $backslashes = 0
    foreach ($character in $Value.ToCharArray()) {
        if ($character -eq '\') { $backslashes++; continue }
        if ($character -eq '"') {
            if ($backslashes -gt 0) { [void]$builder.Append(('\' * (2 * $backslashes + 1))) }
            else { [void]$builder.Append('\') }
            [void]$builder.Append('"')
            $backslashes = 0
            continue
        }
        if ($backslashes -gt 0) { [void]$builder.Append(('\' * $backslashes)); $backslashes = 0 }
        [void]$builder.Append($character)
    }
    if ($backslashes -gt 0) { [void]$builder.Append(('\' * (2 * $backslashes))) }
    [void]$builder.Append('"')
    return $builder.ToString()
}

function New-FreshFixture {
    param([string]$Name)
    $fixtureRoot = Join-Path $EvidenceRoot $Name
    if ([IO.Directory]::Exists($fixtureRoot) -or [IO.File]::Exists($fixtureRoot)) {
        throw "Fixture output root already exists: $fixtureRoot"
    }
    [IO.Directory]::CreateDirectory($fixtureRoot) | Out-Null
    foreach ($relativePath in $trackedFixtureFiles) {
        $sourcePath = Join-Path $fixtureSourceRoot $relativePath
        $destinationPath = Join-Path $fixtureRoot $relativePath
        [IO.Directory]::CreateDirectory((Split-Path -Parent $destinationPath)) | Out-Null
        [IO.File]::WriteAllBytes($destinationPath, [IO.File]::ReadAllBytes($sourcePath))
        $sourceHash = (Get-FileHash -LiteralPath $sourcePath -Algorithm SHA256).Hash
        $destinationHash = (Get-FileHash -LiteralPath $destinationPath -Algorithm SHA256).Hash
        if ($sourceHash -ne $destinationHash) { throw "Fixture copy hash mismatch: $relativePath" }
    }
    $allFiles = @(Get-ChildItem -LiteralPath $fixtureRoot -Force -Recurse -File)
    if ($allFiles.Count -ne $trackedFixtureFiles.Count -or @($allFiles | Where-Object { $_.Extension -in @('.elf', '.o', '.obj') }).Count -ne 0) {
        throw "Fresh fixture audit failed: root=$fixtureRoot files=$($allFiles.Count)"
    }
    return $fixtureRoot
}

function Invoke-FixtureBuildChild {
    param(
        [string]$Name,
        [string]$FixtureRoot,
        [AllowNull()][string]$InheritedServerRoot,
        [AllowNull()][string]$ExplicitServerRoot,
        [AllowEmptyString()][string]$SdkInclude = (Join-Path $ServerRoot 'sdk\include')
    )
    $fixtureBuildScript = Join-Path $FixtureRoot 'build.ps1'
    if (-not [IO.File]::Exists($fixtureBuildScript)) { throw "Copied GXSM fixture build script is missing: $fixtureBuildScript" }
    $argumentValues = @(
        '-NoLogo', '-NoProfile', '-NonInteractive', '-ExecutionPolicy', 'Bypass',
        '-File', $fixtureBuildScript,
        '-SdkInclude', $SdkInclude,
        '-ToolchainRoot', $ToolchainRoot,
        '-Configuration', 'Debug'
    )
    if (-not [string]::IsNullOrWhiteSpace($ExplicitServerRoot)) { $argumentValues += @('-ServerRoot', $ExplicitServerRoot) }
    $quotedArguments = @($argumentValues | ForEach-Object { ConvertTo-WindowsCommandLineArgument ([string]$_) })
    $startInfo = [Diagnostics.ProcessStartInfo]::new()
    $startInfo.FileName = $powershell
    $startInfo.Arguments = $quotedArguments -join ' '
    $startInfo.WorkingDirectory = $FixtureRoot
    $startInfo.UseShellExecute = $false
    $startInfo.CreateNoWindow = $true
    $startInfo.RedirectStandardOutput = $true
    $startInfo.RedirectStandardError = $true
    $startInfo.EnvironmentVariables.Clear()
    foreach ($environmentName in @('SystemRoot', 'WINDIR', 'TEMP', 'TMP', 'PATHEXT')) {
        $environmentValue = [Environment]::GetEnvironmentVariable($environmentName)
        if ($environmentValue) { $startInfo.EnvironmentVariables[$environmentName] = $environmentValue }
    }
    $startInfo.EnvironmentVariables['PATH'] = $ToolchainRoot
    if ($null -ne $InheritedServerRoot) { $startInfo.EnvironmentVariables['GUIDEXOS_SERVER_ROOT'] = $InheritedServerRoot }

    $process = [Diagnostics.Process]::new()
    $process.StartInfo = $startInfo
    if (-not $process.Start()) { throw "Could not start fixture build child for case '$Name'." }
    $stdoutTask = $process.StandardOutput.ReadToEndAsync()
    $stderrTask = $process.StandardError.ReadToEndAsync()
    $exited = $process.WaitForExit(180000)
    if (-not $exited) {
        $process.Kill()
        $process.WaitForExit()
        throw "Fixture build child timed out for case '$Name' after 180 seconds."
    }
    $stdout = $stdoutTask.GetAwaiter().GetResult()
    $stderr = $stderrTask.GetAwaiter().GetResult()
    $exitCode = $process.ExitCode
    $process.Dispose()
    $logPath = Join-Path $EvidenceRoot ($Name + '.log')
    @(
        "case=$Name",
        "command=$powershell $($startInfo.Arguments)",
        "working_directory=$FixtureRoot",
        "GUIDEXOS_SERVER_ROOT=$InheritedServerRoot",
        "PATH=$ToolchainRoot",
        "exit_code=$exitCode",
        '--- stdout ---', $stdout,
        '--- stderr ---', $stderr
    ) | Set-Content -LiteralPath $logPath -Encoding UTF8
    Write-Host "FIXTURE_CHILD case=$Name exit_code=$exitCode working_directory='$FixtureRoot' command='$powershell $($startInfo.Arguments)' log='$logPath'"
    if ($stdout) { Write-Host "FIXTURE_STDOUT case=$Name $($stdout.Trim())" }
    if ($stderr) { Write-Host "FIXTURE_STDERR case=$Name $($stderr.Trim())" }
    return [pscustomobject]@{ Name = $Name; ExitCode = $exitCode; Stdout = $stdout; Stderr = $stderr; LogPath = $logPath }
}

function Assert-GoodArtifact {
    param([string]$Name, [string]$FixtureRoot, [object]$Result)
    if ($Result.ExitCode -ne 0) { throw "Expected fixture build case '$Name' to pass, got exit code $($Result.ExitCode). See $($Result.LogPath)" }
    $artifactPath = Join-Path $FixtureRoot 'build\bin\amd64\debugger-phase29q-positive.elf'
    if (-not [IO.File]::Exists($artifactPath)) { throw "Fixture build case '$Name' exited 0 without an executable: $artifactPath" }
    $bytes = [IO.File]::ReadAllBytes($artifactPath)
    if ($bytes.Length -lt 4 -or $bytes[0] -ne 0x7f -or $bytes[1] -ne 0x45 -or $bytes[2] -ne 0x4c -or $bytes[3] -ne 0x46) {
        throw "Fixture build case '$Name' did not create an ELF executable: $artifactPath"
    }
    $hash = (Get-FileHash -LiteralPath $artifactPath -Algorithm SHA256).Hash
    Write-Host "FIXTURE_ARTIFACT case=$Name path='$artifactPath' bytes=$($bytes.Length) sha256=$hash result=PASS"
}

function Assert-BuildFailure {
    param([string]$Name, [string]$FixtureRoot, [object]$Result, [string]$Diagnostic)
    if ($Result.ExitCode -eq 0) { throw "Expected fixture build case '$Name' to fail, but the child exited 0." }
    $combined = $Result.Stdout + "`n" + $Result.Stderr
    if (-not $combined.Contains($Diagnostic)) { throw "Fixture build case '$Name' omitted expected diagnostic '$Diagnostic'. See $($Result.LogPath)" }
    $artifactPath = Join-Path $FixtureRoot 'build\bin\amd64\debugger-phase29q-positive.elf'
    if ([IO.File]::Exists($artifactPath)) { throw "Fixture build case '$Name' failed but left an executable that could mask failure: $artifactPath" }
    Write-Host "FIXTURE_FAILURE case=$Name exit_code=$($Result.ExitCode) diagnostic='$Diagnostic' artifact=absent result=PASS"
}

Write-Host "GXSM fixture Server-root environment regression"
Write-Host "server_root=$ServerRoot toolchain_root=$ToolchainRoot evidence_root=$EvidenceRoot"
Write-Host 'child_environment=SystemRoot,WINDIR,TEMP,TMP,PATHEXT,PATH; GUIDEXOS_SERVER_ROOT is supplied only by the requested case'

$explicitRootFixture = New-FreshFixture 'explicit-root'
$result = Invoke-FixtureBuildChild -Name 'explicit-root' -FixtureRoot $explicitRootFixture -InheritedServerRoot $null -ExplicitServerRoot $ServerRoot
Assert-GoodArtifact 'explicit-root' $explicitRootFixture $result

$sdkRootFixture = New-FreshFixture 'sdk-root-discovery'
$result = Invoke-FixtureBuildChild -Name 'sdk-root-discovery' -FixtureRoot $sdkRootFixture -InheritedServerRoot $null -ExplicitServerRoot $null
Assert-GoodArtifact 'sdk-root-discovery' $sdkRootFixture $result

$environmentFixture = New-FreshFixture 'inherited-environment'
$result = Invoke-FixtureBuildChild -Name 'inherited-environment' -FixtureRoot $environmentFixture -InheritedServerRoot $ServerRoot -ExplicitServerRoot $null
Assert-GoodArtifact 'inherited-environment' $environmentFixture $result

$missingRootFixture = New-FreshFixture 'missing-root'
$result = Invoke-FixtureBuildChild -Name 'missing-root' -FixtureRoot $missingRootFixture -InheritedServerRoot $null -ExplicitServerRoot $null -SdkInclude ''
Assert-BuildFailure 'missing-root' $missingRootFixture $result 'Server root cannot be established.'

$staleRoot = Join-Path $EvidenceRoot 'obsolete Server checkout'
$staleFixture = New-FreshFixture 'stale-environment'
$result = Invoke-FixtureBuildChild -Name 'stale-environment' -FixtureRoot $staleFixture -InheritedServerRoot $staleRoot -ExplicitServerRoot $null
Assert-BuildFailure 'stale-environment' $staleFixture $result 'does not exist:'

$spacedServerRoot = Join-Path $EvidenceRoot 'Server Root With Spaces'
New-Item -ItemType Junction -Path $spacedServerRoot -Target $ServerRoot | Out-Null
$conflictFixture = New-FreshFixture 'Fixture Path With Spaces\explicit-child-wins'
$spacedSdkInclude = Join-Path $spacedServerRoot 'sdk\include'
$result = Invoke-FixtureBuildChild -Name 'conflicting-parent-child-spaces' -FixtureRoot $conflictFixture -InheritedServerRoot $staleRoot -ExplicitServerRoot $spacedServerRoot -SdkInclude $spacedSdkInclude
Assert-GoodArtifact 'conflicting-parent-child-spaces' $conflictFixture $result

Write-Host 'server_root_environment_cases=6/6'
Write-Host 'fixture_build_artifacts=4/4'
Write-Host "evidence_root=$EvidenceRoot"
Write-Host 'gxsm_fixture_server_root_regression=PASS'
