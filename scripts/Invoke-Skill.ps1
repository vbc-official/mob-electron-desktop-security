<#
.SYNOPSIS
PowerShell runner for standalone skill repository mob-electron-desktop-security.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/mob-electron-desktop-security'
)

$ErrorActionPreference = 'Stop'
$SkillId = '089'
$SkillSlug = 'mob-electron-desktop-security'
$RepoUrl = 'https://github.com/vbc-official/mob-electron-desktop-security.git'

$RequiredInputs = @(
    @{ Field = 'Electron Version'; Detail = 'Target Electron release and Chromium/Node versions.' },
    @{ Field = 'IPC Surface'; Detail = 'Required main-process capabilities (filesystem, keychain, native menus, shell).' },
    @{ Field = 'Content Sources'; Detail = 'Local bundled UI vs remote URLs, OAuth popups, and external links.' },
    @{ Field = 'Signing & Update Infra'; Detail = 'macOS Developer ID + Notarization, Windows EV/Authenticode, and update server.' }
)
$Checklist = @(
    'Hardened BrowserWindow webPreferences and strict CSP configuration.',
    'Typed contextBridge preload script with narrow IPC methods and Zod-validated ipcMain handlers.',
    'Navigation/openExternal origin allowlist and session permission handler.',
    'Configured Electron Fuses, macOS notarization, Windows signing, and auto-updater.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Hardening Electron Desktop Apps with Context Isolation and Auto-Update'
            Category = 'Mobile, Desktop & Extensions'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
