#Requires -Version 7.0

function Move-NestedFiles {
    <#
    .SYNOPSIS
        Moves files from nested subfolders up into one folder (flattening).

    .DESCRIPTION
        Recursively finds files with the given extensions (default: .sbs, .sbsar, .fbx)
        and moves them into the target folder (default: the current directory).
        Files already in the target folder are left alone.

    .PARAMETER Path
        Folder to flatten into. Defaults to the current directory.

    .PARAMETER Extensions
        Extensions to target. Defaults to .sbs, .sbsar, .fbx.

    .PARAMETER OnConflict
        What to do if a file with the same name already exists in the target folder:
          Rename    - add a numeric suffix (name_1.fbx, name_2.fbx, ...)  [default]
          Skip      - leave the file where it is
          Overwrite - replace the existing file

    .PARAMETER RemoveEmptyFolders
        Delete subfolders left empty after the move.

    .EXAMPLE
        flatten -WhatIf
        Preview what would be moved, without changing anything.

    .EXAMPLE
        flatten -RemoveEmptyFolders
        Move everything up and clean up empty folders.

    .EXAMPLE
        flatten -Path 'D:\Assets' -OnConflict Skip -Extensions .sbs, .fbx
    #>
    [CmdletBinding(SupportsShouldProcess)]
    param(
        [Parameter(Position = 0)]
        [string]$Path = (Get-Location).ProviderPath,

        [string[]]$Extensions = @('.sbs', '.sbsar', '.fbx'),

        [ValidateSet('Rename', 'Skip', 'Overwrite')]
        [string]$OnConflict = 'Rename',

        [switch]$RemoveEmptyFolders
    )

    $root = (Resolve-Path -LiteralPath $Path).ProviderPath.TrimEnd('\', '/')

    # Normalize extensions to ".ext" (case-insensitive)
    $extSet = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    foreach ($e in $Extensions) {
        [void]$extSet.Add('.' + $e.Trim().TrimStart('.'))
    }

    # Collect first so moving files doesn't disturb the enumeration
    $files = @(
        Get-ChildItem -LiteralPath $root -Recurse -File -Force |
            Where-Object { $_.DirectoryName.TrimEnd('\', '/') -ne $root -and $extSet.Contains($_.Extension) }
    )

    if ($files.Count -eq 0) {
        Write-Host "No matching files found in subfolders of '$root'." -ForegroundColor Yellow
        return
    }

    # Tracks destinations already claimed (keeps -WhatIf accurate and avoids duplicates)
    $claimed = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::OrdinalIgnoreCase)
    $moved = 0
    $skipped = 0

    foreach ($file in $files) {
        $dest = Join-Path $root $file.Name
        $exists = (Test-Path -LiteralPath $dest) -or $claimed.Contains($dest)

        if ($exists -and $OnConflict -eq 'Skip') {
            Write-Warning "Skipped (already exists): $($file.FullName)"
            $skipped++
            continue
        }
        elseif ($exists -and $OnConflict -eq 'Rename') {
            $n = 1
            do {
                $dest = Join-Path $root ('{0}_{1}{2}' -f $file.BaseName, $n, $file.Extension)
                $n++
            } while ((Test-Path -LiteralPath $dest) -or $claimed.Contains($dest))
        }

        [void]$claimed.Add($dest)

        if ($PSCmdlet.ShouldProcess($file.FullName, "Move to $dest")) {
            try {
                Move-Item -LiteralPath $file.FullName -Destination $dest -Force:($OnConflict -eq 'Overwrite') -ErrorAction Stop
                $moved++
            }
            catch {
                Write-Warning "Failed to move '$($file.FullName)': $($_.Exception.Message)"
                $skipped++
            }
        }
    }

    if ($RemoveEmptyFolders) {
        # Deepest folders first so parents become empty as children are removed
        Get-ChildItem -LiteralPath $root -Recurse -Directory -Force |
            Sort-Object { $_.FullName.Length } -Descending |
            ForEach-Object {
                if (-not (Get-ChildItem -LiteralPath $_.FullName -Force | Select-Object -First 1)) {
                    if ($PSCmdlet.ShouldProcess($_.FullName, 'Remove empty folder')) {
                        Remove-Item -LiteralPath $_.FullName -Force
                    }
                }
            }
    }

    Write-Host "Done. Moved: $moved | Skipped/failed: $skipped" -ForegroundColor Green
}
