$7z = "C:\Program Files\7-Zip\7z.exe"
$done = @{}

do {
  $archives = @(Get-ChildItem -Recurse -File -Include *.zip,*.rar,*.7z |
                Where-Object { -not $done.ContainsKey($_.FullName) })

  foreach ($a in $archives) {
    $out = Join-Path $a.DirectoryName $a.BaseName
    New-Item -ItemType Directory -Path $out -Force | Out-Null
    & $7z x $a.FullName "-o$out" -y
    $done[$a.FullName] = $true
  }
} while ($archives.Count -gt 0)

Write-Host "Done."