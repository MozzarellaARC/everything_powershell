function Expand-ArchiveRecursive {
  param(
    [string]$Path = (Get-Location).Path,
    [string]$SevenZip = "C:\Program Files\7-Zip\7z.exe"
  )

  $done = @{}

  do {
    $archives = @(Get-ChildItem -Path $Path -Recurse -File -Include *.zip,*.rar,*.7z |
                  Where-Object { -not $done.ContainsKey($_.FullName) })

    foreach ($a in $archives) {
      $out = Join-Path $a.DirectoryName $a.BaseName
      New-Item -ItemType Directory -Path $out -Force | Out-Null
      & $SevenZip x $a.FullName "-o$out" -y
      $done[$a.FullName] = $true
    }
  } while ($archives.Count -gt 0)

  Write-Host "Done."
}