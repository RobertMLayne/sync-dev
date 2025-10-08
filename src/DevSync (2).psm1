<#  DevSync.psm1  ────────────────────────────────────────────────
    Bidirectional add-only sync with optional two-way replica.
    ▸ Adds missing files/folders on each side
    ▸ Never overwrites anything
    ▸ Collisions (same path, diff hash)
        – default  : copy A-version into B   (…_from-A.*)
        – -ReplicateBoth : also copy B-version into A (…_from-B.*)
    ▸ Clones ACLs for every new item
    ▸ Built-in -WhatIf / -Verbose / transcript
#>

function DevSync {
    [CmdletBinding(SupportsShouldProcess=$true,ConfirmImpact='Low')]
    param(
        [Parameter(Mandatory)]
        [ValidateScript({Test-Path $_ -PathType Container})]
        [string]$SourceA,

        [Parameter(Mandatory)]
        [ValidateScript({Test-Path $_ -PathType Container})]
        [string]$SourceB,

        [switch]$ReplicateBoth          # also copy B→A replicas
    )

    #── helpers ─────────────────────────────────────────────────────────
    function Copy-Acl {
        param([string]$From,[string]$To)
        if ($PSCmdlet.ShouldProcess($To,'Clone ACL')) {
            try { Get-Acl $From | Set-Acl $To }
            catch { Write-Warning "ACL copy failed: $($_.Exception.Message)" }
        }
    }

    function Get-FileTable {
        param([string]$Root)
        @(Get-ChildItem $Root -Recurse -File) | ForEach-Object {
            [pscustomobject]@{
                RelPath = $_.FullName.Substring($Root.Length).TrimStart('\')
                Full    = $_.FullName
                Hash    = (Get-FileHash -Algorithm SHA256 -Path $_.FullName).Hash
            }
        }
    }

    function Copy-Replica {
        param(
            [string]$DestRoot,
            [pscustomobject]$Row,
            [string]$Tag       # 'from-A' or 'from-B'
        )
        $alt = '{0}_{1:yyyyMMdd_HHmmss}_{2}{3}' -f
               ([IO.Path]::GetFileNameWithoutExtension($Row.RelPath)),
               (Get-Date), $Tag,
               [IO.Path]::GetExtension($Row.RelPath)

        $dest = Join-Path $DestRoot ([IO.Path]::Combine(
                     [IO.Path]::GetDirectoryName($Row.RelPath), $alt))

        New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
        Copy-Item $Row.Full $dest
        Copy-Acl  $Row.Full $dest
    }
    #───────────────────────────────────────────────────────────────────

    Set-StrictMode -Version Latest
    $ErrorActionPreference = 'Stop'
    Start-Transcript (Join-Path $env:TEMP (
        "DevSync_{0:yyyyMMdd_HHmmss}.log" -f (Get-Date)))

    $tblA = @(Get-FileTable $SourceA)
    $tblB = @(Get-FileTable $SourceB)

    #── 1  only in A  →  B ─────────────────────────────────────────────
    foreach ($f in (Compare-Object $tblA $tblB -Property RelPath -PassThru |
                    Where-Object SideIndicator -eq '<=')) {
        $dest = Join-Path $SourceB $f.RelPath
        New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
        if (-not (Test-Path $dest)) { Copy-Item $f.Full $dest }
        Copy-Acl  $f.Full $dest
    }

    #── 2  only in B  →  A ─────────────────────────────────────────────
    foreach ($f in (Compare-Object $tblB $tblA -Property RelPath -PassThru |
                    Where-Object SideIndicator -eq '<=')) {
        $dest = Join-Path $SourceA $f.RelPath
        New-Item -ItemType Directory -Force -Path (Split-Path $dest) | Out-Null
        if (-not (Test-Path $dest)) { Copy-Item $f.Full $dest }
        Copy-Acl  $f.Full $dest
    }

    #── 3a  collision  A-version → B ───────────────────────────────────
    $hashB = $tblB | Group-Object RelPath -AsHashTable -AsString
    foreach ($row in $tblA) {
        if ($hashB.ContainsKey($row.RelPath) -and
            $hashB[$row.RelPath]        -and
            ($row.Hash -ne $hashB[$row.RelPath].Hash)) {

            Copy-Replica -DestRoot $SourceB -Row $row -Tag 'from-A'
        }
    }

    #── 3b  optional collision  B-version → A ──────────────────────────
    if ($ReplicateBoth) {
        $hashA = $tblA | Group-Object RelPath -AsHashTable -AsString
        foreach ($row in $tblB) {
            if ($hashA.ContainsKey($row.RelPath) -and
                $hashA[$row.RelPath]        -and
                ($row.Hash -ne $hashA[$row.RelPath].Hash)) {

                Copy-Replica -DestRoot $SourceA -Row $row -Tag 'from-B'
            }
        }
    }

    Stop-Transcript
    Write-Verbose 'DevSync finished — see transcript for details.'
}

Export-ModuleMember -Function DevSync
