param(
    [Parameter(Mandatory = $true)]
    [string]$Path,

    [string]$Prefix = 'Fontspring-DEMO-',

    [switch]$Recurse,

    # Kör som torrkörning (visar vad som skulle hända)
    [switch]$WhatIf
)

if (-not (Test-Path -LiteralPath $Path)) {
    Write-Error "Sökvägen finns inte: $Path"
    exit 1
}

$items = Get-ChildItem -LiteralPath $Path -File -Force -Recurse:$Recurse

foreach ($item in $items) {
    $name = $item.Name
    if ($name.StartsWith($Prefix, [System.StringComparison]::OrdinalIgnoreCase)) {
        $newName = $name.Substring($Prefix.Length)
        if ([string]::IsNullOrWhiteSpace($newName)) { continue }

        $targetPath = Join-Path -Path $item.DirectoryName -ChildPath $newName
        if (Test-Path -LiteralPath $targetPath) {
            Write-Warning "Hoppar över: målfil finns redan: $targetPath"
            continue
        }

        if ($WhatIf.IsPresent) {
            Write-Host "[DRY-RUN] $name -> $newName"
        } else {
            Rename-Item -LiteralPath $item.FullName -NewName $newName -Force -ErrorAction Stop
            Write-Host "Bytte namn: $name -> $newName"
        }
    }
}


