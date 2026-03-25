[CmdletBinding(DefaultParameterSetName = 'Create')]
param(
    [Parameter(ParameterSetName = 'Create', Mandatory = $true)]
    [switch]$Create,

    [Parameter(ParameterSetName = 'Create')]
    [string]$Message = '',

    [Parameter(ParameterSetName = 'Create')]
    [string]$Ref = 'HEAD',

    [Parameter(ParameterSetName = 'List', Mandatory = $true)]
    [switch]$List,

    [string]$Root = $PSScriptRoot
)

$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($Root)) {
    if ($PSCommandPath) {
        $Root = Split-Path -Path $PSCommandPath -Parent
    } else {
        $Root = (Get-Location).Path
    }
}

$Root = [System.IO.Path]::GetFullPath($Root)
$StableDirName = '.stable-releases'
$HistoryDirName = 'history'
$LatestDirName = 'latest'
$IndexFileName = 'index.json'
$StableBranchName = 'stable'

function Ensure-Directory {
    param([Parameter(Mandatory = $true)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) {
        New-Item -ItemType Directory -Path $Path -Force | Out-Null
    }
}

function Read-Index {
    param([Parameter(Mandatory = $true)][string]$IndexPath)

    if (-not (Test-Path -LiteralPath $IndexPath)) {
        return @()
    }

    $raw = Get-Content -LiteralPath $IndexPath -Raw
    if ([string]::IsNullOrWhiteSpace($raw)) {
        return @()
    }

    $data = $raw | ConvertFrom-Json
    if ($null -eq $data) {
        return @()
    }

    if ($data -is [System.Collections.IEnumerable] -and $data -isnot [string]) {
        return @($data)
    }

    return @($data)
}

function Write-Index {
    param(
        [Parameter(Mandatory = $true)][string]$IndexPath,
        [object[]]$Records = @()
    )

    $json = $Records | ConvertTo-Json -Depth 8
    Set-Content -LiteralPath $IndexPath -Value $json -Encoding UTF8
}

function Get-NextReleaseId {
    param([object[]]$Records = @())

    $max = 0
    foreach ($record in $Records) {
        if ($record.ReleaseId -match '^stable-(\d+)$') {
            $value = [int]$Matches[1]
            if ($value -gt $max) {
                $max = $value
            }
        }
    }

    return ('stable-{0:d4}' -f ($max + 1))
}

function Remove-DirectoryContents {
    param([Parameter(Mandatory = $true)][string]$Path)

    if (-not (Test-Path -LiteralPath $Path)) {
        return
    }

    Get-ChildItem -LiteralPath $Path -Force | Remove-Item -Recurse -Force
}

function Copy-DirectoryContents {
    param(
        [Parameter(Mandatory = $true)][string]$Source,
        [Parameter(Mandatory = $true)][string]$Destination
    )

    Ensure-Directory -Path $Destination
    Get-ChildItem -LiteralPath $Source -Force | ForEach-Object {
        Copy-Item -LiteralPath $_.FullName -Destination (Join-Path -Path $Destination -ChildPath $_.Name) -Recurse -Force
    }
}

function Invoke-Git {
    param(
        [Parameter(Mandatory = $true)][string]$ProjectRoot,
        [Parameter(Mandatory = $true)][string[]]$Arguments
    )

    & git -C $ProjectRoot @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Git command failed: git -C `"$ProjectRoot`" $($Arguments -join ' ')"
    }
}

function New-StableCut {
    param(
        [Parameter(Mandatory = $true)][string]$ProjectRoot,
        [Parameter(Mandatory = $true)][string]$GitRef,
        [string]$CutMessage
    )

    $stableRoot = Join-Path -Path $ProjectRoot -ChildPath $StableDirName
    $historyRoot = Join-Path -Path $stableRoot -ChildPath $HistoryDirName
    $latestRoot = Join-Path -Path $stableRoot -ChildPath $LatestDirName
    $indexPath = Join-Path -Path $stableRoot -ChildPath $IndexFileName

    Ensure-Directory -Path $stableRoot
    Ensure-Directory -Path $historyRoot
    Ensure-Directory -Path $latestRoot

    $records = @(Read-Index -IndexPath $indexPath)
    $releaseId = Get-NextReleaseId -Records $records

    $commit = ((Invoke-Git -ProjectRoot $ProjectRoot -Arguments @('rev-parse', '--verify', $GitRef)) | Select-Object -Last 1).Trim()
    $shortCommit = ((Invoke-Git -ProjectRoot $ProjectRoot -Arguments @('rev-parse', '--short', $commit)) | Select-Object -Last 1).Trim()

    $releasePath = Join-Path -Path $historyRoot -ChildPath $releaseId
    $archivePath = Join-Path -Path $stableRoot -ChildPath ($releaseId + '.zip')
    if (Test-Path -LiteralPath $releasePath) {
        throw "Stable release '$releaseId' already exists."
    }

    Invoke-Git -ProjectRoot $ProjectRoot -Arguments @('archive', '--format=zip', "--output=$archivePath", $commit) | Out-Null
    Expand-Archive -LiteralPath $archivePath -DestinationPath $releasePath -Force
    Remove-Item -LiteralPath $archivePath -Force

    $createdAt = (Get-Date).ToString('o')
    $manifest = [pscustomobject]@{
        ReleaseId = $releaseId
        CreatedAt = $createdAt
        Ref       = $GitRef
        Commit    = $commit
        ShortHash = $shortCommit
        Message   = $CutMessage
    }

    $manifestPath = Join-Path -Path $releasePath -ChildPath 'stable-release.json'
    $manifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $manifestPath -Encoding UTF8

    Remove-DirectoryContents -Path $latestRoot
    Copy-DirectoryContents -Source $releasePath -Destination $latestRoot
    $manifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath (Join-Path -Path $latestRoot -ChildPath 'stable-release.json') -Encoding UTF8

    Invoke-Git -ProjectRoot $ProjectRoot -Arguments @('branch', '-f', $StableBranchName, $commit) | Out-Null

    $records += [pscustomobject]@{
        ReleaseId = $releaseId
        CreatedAt = $createdAt
        Ref       = $GitRef
        Commit    = $commit
        ShortHash = $shortCommit
        Message   = $CutMessage
    }
    Write-Index -IndexPath $indexPath -Records $records

    Write-Host ("Created stable cut {0} from {1} ({2})." -f $releaseId, $GitRef, $shortCommit)
    Write-Host ("Stable branch now points to {0}." -f $shortCommit)
    Write-Host ("Latest stable copy: {0}" -f $latestRoot)
    if ($CutMessage) {
        Write-Host ("Message: {0}" -f $CutMessage)
    }
}

function Show-StableCuts {
    param([Parameter(Mandatory = $true)][string]$ProjectRoot)

    $stableRoot = Join-Path -Path $ProjectRoot -ChildPath $StableDirName
    $indexPath = Join-Path -Path $stableRoot -ChildPath $IndexFileName
    $records = @(Read-Index -IndexPath $indexPath)

    if (-not $records -or $records.Count -eq 0) {
        Write-Host 'No stable cuts found.'
        return
    }

    $records |
        Sort-Object ReleaseId |
        Select-Object ReleaseId, ShortHash, CreatedAt, Message |
        Format-Table -AutoSize
}

switch ($PSCmdlet.ParameterSetName) {
    'List' {
        Show-StableCuts -ProjectRoot $Root
    }
    default {
        New-StableCut -ProjectRoot $Root -GitRef $Ref -CutMessage $Message
    }
}
