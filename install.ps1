# install.ps1 — Install or uninstall the CritBet plugin for Google Antigravity on Windows.
# Compatible with Windows PowerShell 5.1 and PowerShell 7+.

[CmdletBinding()]
param(
    [switch]$DryRun,
    [switch]$Uninstall,
    [Alias('h')]
    [switch]$Help
)

& {
    $ErrorActionPreference = 'Stop'
    Set-StrictMode -Version Latest

    $RepoUrl = 'https://github.com/leonsuv/critbet.git'
    $ZipUrl = 'https://github.com/leonsuv/critbet/archive/refs/heads/main.zip'

    $UserHome = if (-not [string]::IsNullOrEmpty($env:USERPROFILE)) { $env:USERPROFILE } else { $HOME }
    $ConfigRoot = Join-Path $UserHome '.gemini\config'
    $PluginDir = Join-Path $ConfigRoot 'plugins\critbet'

    function Show-Usage {
        @'
Usage: install.ps1 [OPTIONS]

Install the CritBet plugin (19 skills, 5 Hydrogen agents) into:
  %USERPROFILE%\.gemini\config\plugins\critbet

Automatically removes old plugin versions (including legacy neon-* agents)
and any legacy loose CritBet files under %USERPROFILE%\.gemini\config\{agents,skills}.

Options:
  -DryRun      Print planned actions without modifying files
  -Uninstall   Remove %USERPROFILE%\.gemini\config\plugins\critbet and legacy CritBet files
  -Help, -h    Show this help message and exit
'@ | Write-Output
    }

    function Test-PathOrLink {
        param([Parameter(Mandatory = $true)][string]$LiteralPath)
        if (Test-Path -LiteralPath $LiteralPath) {
            return $true
        }
        try {
            $null = [System.IO.File]::GetAttributes($LiteralPath)
            return $true
        } catch {
            return $false
        }
    }

    function Remove-PathSafe {
        param([Parameter(Mandatory = $true)][string]$LiteralPath)
        if (-not (Test-PathOrLink -LiteralPath $LiteralPath)) {
            return
        }
        $attrs = [System.IO.File]::GetAttributes($LiteralPath)
        $isReparse = ($attrs -band [System.IO.FileAttributes]::ReparsePoint) -ne 0
        if ($isReparse) {
            if (($attrs -band [System.IO.FileAttributes]::Directory) -ne 0) {
                [System.IO.Directory]::Delete($LiteralPath, $false)
            } else {
                [System.IO.File]::Delete($LiteralPath)
            }
        } else {
            Remove-Item -LiteralPath $LiteralPath -Recurse -Force
        }
    }

    function Get-CanonicalPath {
        param([Parameter(Mandatory = $true)][string]$LiteralPath)
        $full = [System.IO.Path]::GetFullPath($LiteralPath)
        if (Test-Path -LiteralPath $full) {
            $item = Get-Item -LiteralPath $full -Force -ErrorAction SilentlyContinue
            if ($null -ne $item) {
                $targetProp = $item.PSObject.Properties['Target']
                if ($null -ne $targetProp -and $null -ne $targetProp.Value) {
                    $targetVal = if ($targetProp.Value -is [array]) {
                        if ($targetProp.Value.Length -gt 0) { [string]$targetProp.Value[0] } else { '' }
                    } else {
                        [string]$targetProp.Value
                    }
                    if (-not [string]::IsNullOrEmpty($targetVal)) {
                        $targetVal = $targetVal -replace '^(\\\?\?\\|\\\\\?\\)', ''
                    }
                    if (-not [string]::IsNullOrEmpty($targetVal)) {
                        if ([System.IO.Path]::IsPathRooted($targetVal)) {
                            $full = [System.IO.Path]::GetFullPath($targetVal)
                        } else {
                            $parent = Split-Path -Parent $full
                            $full = [System.IO.Path]::GetFullPath((Join-Path $parent $targetVal))
                        }
                    }
                }
            }
        }
        return $full.TrimEnd('\', '/')
    }

    function Invoke-Step {
        param(
            [Parameter(Mandatory = $true)][string]$Description,
            [Parameter(Mandatory = $true)][scriptblock]$Action
        )
        if ($DryRun) {
            Write-Output "[dry-run] $Description"
        } else {
            & $Action
        }
    }

    function Remove-LegacyCritBetFiles {
        $LegacyAgentsDir = Join-Path $ConfigRoot 'agents'
        $LegacyAgentFiles = @(
            'neon-critic.md',
            'neon-improver.md',
            'neon-architect.md',
            'neon-builder.md',
            'hydrogen-critic.md',
            'hydrogen-improver.md',
            'hydrogen-architect.md',
            'hydrogen-builder.md',
            'hydrogen-screen.md'
        )
        foreach ($name in $LegacyAgentFiles) {
            $agentPath = Join-Path $LegacyAgentsDir $name
            if (Test-PathOrLink -LiteralPath $agentPath) {
                Write-Output "Removing legacy loose agent $agentPath..."
                Invoke-Step -Description "Remove '$agentPath'" -Action {
                    Remove-PathSafe -LiteralPath $agentPath
                }
            }
        }

        $LegacySkillsDir = Join-Path $ConfigRoot 'skills'
        if (Test-Path -LiteralPath $LegacySkillsDir -PathType Container) {
            $LegacySkills = Get-ChildItem -LiteralPath $LegacySkillsDir -Force -ErrorAction SilentlyContinue | Where-Object {
                $_.Name -eq 'critbet' -or $_.Name -like 'critbet-*'
            }
            foreach ($item in $LegacySkills) {
                $skillPath = $item.FullName
                Write-Output "Removing legacy loose skill $skillPath..."
                Invoke-Step -Description "Remove '$skillPath'" -Action {
                    Remove-PathSafe -LiteralPath $skillPath
                }
            }
        }
    }

    if ($Help) {
        Show-Usage
        return
    }

    if ($Uninstall) {
        if (Test-PathOrLink -LiteralPath $PluginDir) {
            Write-Output "Removing $PluginDir..."
            Invoke-Step -Description "Remove '$PluginDir'" -Action {
                Remove-PathSafe -LiteralPath $PluginDir
            }
            Remove-LegacyCritBetFiles
            Write-Output 'Done. CritBet uninstalled.'
        } else {
            Remove-LegacyCritBetFiles
            Write-Output "CritBet is not installed at $PluginDir."
        }
        return
    }

    $ScriptDir = ''
    $RawScriptRoot = Get-Variable -Name PSScriptRoot -ValueOnly -ErrorAction SilentlyContinue
    if (-not [string]::IsNullOrEmpty($RawScriptRoot) -and (Test-Path -LiteralPath $RawScriptRoot -PathType Container)) {
        $ScriptDir = Get-CanonicalPath -LiteralPath $RawScriptRoot
    }

    if (-not [string]::IsNullOrEmpty($ScriptDir) -and (Test-Path -LiteralPath $PluginDir -PathType Container)) {
        $CanonPluginDir = Get-CanonicalPath -LiteralPath $PluginDir
        if ([string]::Equals($ScriptDir, $CanonPluginDir, [System.StringComparison]::OrdinalIgnoreCase)) {
            Write-Output "CritBet is already installed at $PluginDir; nothing to do."
            return
        }
    }

    $ParentDir = Split-Path -Parent $PluginDir
    $CleanupDirs = New-Object System.Collections.Generic.List[string]

    $IsLocalCheckout = (
        (-not [string]::IsNullOrEmpty($ScriptDir)) -and
        (Test-Path -LiteralPath (Join-Path $ScriptDir 'plugin.json') -PathType Leaf) -and
        (Test-Path -LiteralPath (Join-Path $ScriptDir 'agents') -PathType Container) -and
        (Test-Path -LiteralPath (Join-Path $ScriptDir 'skills') -PathType Container)
    )

    try {
        Invoke-Step -Description "Ensure parent directory '$ParentDir'" -Action {
            if (-not (Test-Path -LiteralPath $ParentDir -PathType Container)) {
                $null = New-Item -ItemType Directory -Path $ParentDir -Force
            }
        }

        if ($DryRun) {
            $StageDir = Join-Path $ParentDir '.critbet-stage-DRYRUN'
        } else {
            $StageId = [guid]::NewGuid().ToString('N').Substring(0, 8)
            $StageDir = Join-Path $ParentDir ".critbet-stage-$StageId"
            $null = New-Item -ItemType Directory -Path $StageDir -Force
            $CleanupDirs.Add($StageDir)
        }

        if ($IsLocalCheckout) {
            Write-Output "Installing CritBet from local checkout ($ScriptDir) -> $PluginDir..."
            $SourceDir = $ScriptDir
        } else {
            $TempRoot = if (-not [string]::IsNullOrEmpty($env:TEMP)) { $env:TEMP } else { [System.IO.Path]::GetTempPath() }
            if ($DryRun) {
                $TmpDir = Join-Path $TempRoot 'critbet-install-DRYRUN'
            } else {
                $TmpId = [guid]::NewGuid().ToString('N').Substring(0, 8)
                $TmpDir = Join-Path $TempRoot "critbet-install-$TmpId"
                $null = New-Item -ItemType Directory -Path $TmpDir -Force
                $CleanupDirs.Add($TmpDir)
            }

            $GitCmd = Get-Command git -ErrorAction SilentlyContinue
            if ($null -ne $GitCmd) {
                Write-Output "Cloning CritBet into $PluginDir..."
                $RepoDir = Join-Path $TmpDir 'repo'
                Invoke-Step -Description "git clone --depth 1 --quiet '$RepoUrl' '$RepoDir'" -Action {
                    $prevEap = $ErrorActionPreference
                    $ErrorActionPreference = 'Continue'
                    try {
                        & git clone --depth 1 --quiet $RepoUrl $RepoDir
                        $gitExit = $LASTEXITCODE
                    } finally {
                        $ErrorActionPreference = $prevEap
                    }
                    if ($gitExit -ne 0) {
                        throw "git clone failed with exit code $gitExit."
                    }
                }
                $SourceDir = $RepoDir
            } else {
                Write-Output "Downloading CritBet archive into $PluginDir..."
                $ZipPath = Join-Path $TmpDir 'critbet.zip'
                $ExtractDir = Join-Path $TmpDir 'extracted'
                Invoke-Step -Description "Download '$ZipUrl' -> '$ZipPath' and expand into '$ExtractDir'" -Action {
                    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
                    Invoke-WebRequest -Uri $ZipUrl -OutFile $ZipPath -UseBasicParsing
                    Expand-Archive -LiteralPath $ZipPath -DestinationPath $ExtractDir -Force
                }
                if ($DryRun) {
                    $SourceDir = Join-Path $ExtractDir 'critbet-main'
                } else {
                    $ExtractedRoot = Get-ChildItem -LiteralPath $ExtractDir -Directory | Where-Object {
                        (Test-Path -LiteralPath (Join-Path $_.FullName 'plugin.json') -PathType Leaf) -and
                        (Test-Path -LiteralPath (Join-Path $_.FullName 'agents') -PathType Container) -and
                        (Test-Path -LiteralPath (Join-Path $_.FullName 'skills') -PathType Container)
                    } | Select-Object -First 1
                    if ($null -eq $ExtractedRoot) {
                        throw "Downloaded archive did not contain a valid CritBet plugin directory."
                    }
                    $SourceDir = $ExtractedRoot.FullName
                }
            }
        }

        Invoke-Step -Description "Copy plugin.json, agents, skills from '$SourceDir' -> '$StageDir'" -Action {
            Copy-Item -LiteralPath (Join-Path $SourceDir 'plugin.json') -Destination (Join-Path $StageDir 'plugin.json') -Force
            Copy-Item -LiteralPath (Join-Path $SourceDir 'agents') -Destination (Join-Path $StageDir 'agents') -Recurse -Force
            Copy-Item -LiteralPath (Join-Path $SourceDir 'skills') -Destination (Join-Path $StageDir 'skills') -Recurse -Force
        }

        Invoke-Step -Description "Replace '$PluginDir' with '$StageDir'" -Action {
            if (Test-PathOrLink -LiteralPath $PluginDir) {
                Remove-PathSafe -LiteralPath $PluginDir
            }
            Move-Item -LiteralPath $StageDir -Destination $PluginDir
        }

        Remove-LegacyCritBetFiles
    } finally {
        if (-not $DryRun) {
            foreach ($dir in $CleanupDirs) {
                if (Test-PathOrLink -LiteralPath $dir) {
                    try {
                        Remove-PathSafe -LiteralPath $dir
                    } catch {
                        Write-Warning "Failed to clean up temporary directory '$dir': $_"
                    }
                }
            }
        }
    }

    Write-Output 'Done. Select Gemini 4 Hydrogen in a new Antigravity conversation and run /critbet.'
}
