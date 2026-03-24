[CmdletBinding(DefaultParameterSetName = 'Create')]
param(
    [Parameter(ParameterSetName = 'Create', Mandatory = $true)]
    [switch]$Create,

    [Parameter(ParameterSetName = 'Create')]
    [string]$Message = '',

    [Parameter(ParameterSetName = 'List', Mandatory = $true)]
    [switch]$List,

    [Parameter(ParameterSetName = 'Restore', Mandatory = $true)]
    [string]$Restore,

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

$CheckpointDirName = '.qbes-checkpoints'
$SnapshotsDirName = 'snapshots'
$IndexFileName = 'index.json'
$ReservedNames = @(
    $CheckpointDirName,
    '.git',
    'node_modules',
    'dist',
    'build',
    'out',
    'coverage',
    '.cache',
    'tmp',
    'temp'
)

function Get-AbsolutePath {
    param([Parameter(Mandatory = $true)][string]$Path)
    return [System.IO.Path]::GetFullPath($Path)
}

function Get-CheckpointRoot {
    param([Parameter(Mandatory = $true)][string]$ProjectRoot)
    return (Join-Path -Path $ProjectRoot -ChildPath $CheckpointDirName)
}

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

function Get-NextVersion {
    param([object[]]$Records = @())

    $max = 0
    foreach ($record in $Records) {
        if ($record.Version -match '^v(\d+)$') {
            $value = [int]$Matches[1]
            if ($value -gt $max) {
                $max = $value
            }
        }
    }

    return ('v{0:d4}' -f ($max + 1))
}

function Get-RelativePath {
    param(
        [Parameter(Mandatory = $true)][string]$BasePath,
        [Parameter(Mandatory = $true)][string]$FullPath
    )

    $base = Get-AbsolutePath $BasePath
    $full = Get-AbsolutePath $FullPath
    if (-not $base.EndsWith([System.IO.Path]::DirectorySeparatorChar)) {
        $base = $base + [System.IO.Path]::DirectorySeparatorChar
    }

    $uri = New-Object System.Uri($base)
    $relative = $uri.MakeRelativeUri((New-Object System.Uri($full)))
    return [System.Uri]::UnescapeDataString($relative.ToString()).Replace('/', [System.IO.Path]::DirectorySeparatorChar)
}

function Copy-ProjectTree {
    param(
        [Parameter(Mandatory = $true)][string]$Source,
        [Parameter(Mandatory = $true)][string]$Destination,
        [string[]]$SkipNames = @()
    )

    $item = Get-Item -LiteralPath $Source -Force
    if ($item.LinkType) {
        return
    }

    if ($item.PSIsContainer) {
        Ensure-Directory -Path $Destination
        Get-ChildItem -LiteralPath $Source -Force | ForEach-Object {
            if ($ReservedNames -notcontains $_.Name -and $SkipNames -notcontains $_.Name -and -not $_.LinkType) {
                Copy-ProjectTree -Source $_.FullName -Destination (Join-Path -Path $Destination -ChildPath $_.Name)
            }
        }
    } else {
        Ensure-Directory -Path (Split-Path -Path $Destination -Parent)
        Copy-Item -LiteralPath $Source -Destination $Destination -Force
    }
}

function Get-FileInventory {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$ProjectRoot
    )

    $files = Get-ChildItem -LiteralPath $Path -File -Recurse -Force |
        Where-Object { $ReservedNames -notcontains $_.Name } |
        Sort-Object FullName

    $inventory = foreach ($file in $files) {
        $relative = Get-RelativePath -BasePath $Path -FullPath $file.FullName
        $projectRelative = if ($Path -ieq $ProjectRoot) { $relative } else { $relative }
        [pscustomobject]@{
            Path = $projectRelative
            Size = $file.Length
            Hash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
        }
    }

    return @($inventory)
}

function New-Checkpoint {
    param(
        [Parameter(Mandatory = $true)][string]$ProjectRoot,
        [string]$CheckpointMessage
    )

    $checkpointRoot = Get-CheckpointRoot -ProjectRoot $ProjectRoot
    $snapshotsRoot = Join-Path -Path $checkpointRoot -ChildPath $SnapshotsDirName
    $indexPath = Join-Path -Path $checkpointRoot -ChildPath $IndexFileName

    Ensure-Directory -Path $snapshotsRoot

    $records = @(Read-Index -IndexPath $indexPath)
    $version = Get-NextVersion -Records $records
    $snapshotPath = Join-Path -Path $snapshotsRoot -ChildPath $version

    if (Test-Path -LiteralPath $snapshotPath) {
        throw "Snapshot '$version' already exists."
    }

    Ensure-Directory -Path $snapshotPath
    Copy-ProjectTree -Source $ProjectRoot -Destination $snapshotPath

    $inventory = Get-FileInventory -Path $snapshotPath -ProjectRoot $ProjectRoot
    $createdAt = (Get-Date).ToString('o')

    $manifest = [pscustomobject]@{
        Version    = $version
        CreatedAt  = $createdAt
        Message    = $CheckpointMessage
        FileCount  = $inventory.Count
        Files      = $inventory
    }

    $manifestPath = Join-Path -Path $snapshotPath -ChildPath 'manifest.json'
    $manifest | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $manifestPath -Encoding UTF8

    $records += [pscustomobject]@{
        Version   = $version
        CreatedAt = $createdAt
        Message   = $CheckpointMessage
        FileCount = $inventory.Count
    }
    Write-Index -IndexPath $indexPath -Records $records

    Write-Host ("Created checkpoint {0} with {1} files." -f $version, $inventory.Count)
    if ($CheckpointMessage) {
        Write-Host ("Message: {0}" -f $CheckpointMessage)
    }
}

function Show-Checkpoints {
    param([Parameter(Mandatory = $true)][string]$ProjectRoot)

    $checkpointRoot = Get-CheckpointRoot -ProjectRoot $ProjectRoot
    $indexPath = Join-Path -Path $checkpointRoot -ChildPath $IndexFileName
    $records = @(Read-Index -IndexPath $indexPath)

    if (-not $records -or $records.Count -eq 0) {
        Write-Host 'No checkpoints found.'
        return
    }

    $records |
        Sort-Object Version |
        Select-Object Version, CreatedAt, FileCount, Message |
        Format-Table -AutoSize
}

function Resolve-CheckpointSnapshot {
    param(
        [Parameter(Mandatory = $true)][string]$ProjectRoot,
        [Parameter(Mandatory = $true)][string]$Version
    )

    $checkpointRoot = Get-CheckpointRoot -ProjectRoot $ProjectRoot
    $snapshotsRoot = Join-Path -Path $checkpointRoot -ChildPath $SnapshotsDirName
    if ($Version -match '^v?(\d+)$') {
        $candidate = 'v{0:d4}' -f [int]$Matches[1]
    } else {
        throw "Invalid checkpoint reference '$Version'. Use a version like v0002 or 2."
    }
    $snapshotPath = Join-Path -Path $snapshotsRoot -ChildPath $candidate

    if (-not (Test-Path -LiteralPath $snapshotPath)) {
        throw "Checkpoint '$candidate' was not found."
    }

    return $snapshotPath
}

function Restore-Checkpoint {
    param(
        [Parameter(Mandatory = $true)][string]$ProjectRoot,
        [Parameter(Mandatory = $true)][string]$Version
    )

    $snapshotPath = Resolve-CheckpointSnapshot -ProjectRoot $ProjectRoot -Version $Version
    Copy-ProjectTree -Source $snapshotPath -Destination $ProjectRoot -SkipNames @('manifest.json')
    Write-Host ("Restored checkpoint {0}." -f (Split-Path -Path $snapshotPath -Leaf))
}

switch ($PSCmdlet.ParameterSetName) {
    'List' {
        Show-Checkpoints -ProjectRoot $Root
    }
    'Restore' {
        Restore-Checkpoint -ProjectRoot $Root -Version $Restore
    }
    default {
        New-Checkpoint -ProjectRoot $Root -CheckpointMessage $Message
    }
}
