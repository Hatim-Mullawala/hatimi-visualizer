$items = @()
if (Test-Path "photos") {
  Get-ChildItem "photos" -File | Where-Object { $_.Extension -match '^\.(png|jpe?g|webp)$' } | ForEach-Object {
    $u = "./photos/" + [System.Uri]::EscapeDataString($_.Name)
    $items += [PSCustomObject]@{
      id = "hosted-photo-" + ($_.BaseName -replace '[^a-zA-Z0-9]+','-').ToLower()
      name = ($_.BaseName -replace '[-_]+',' ').Trim()
      fileName = $_.Name
      type = "photo"
      finish = "original"
      photoUrl = $u
      thumb = $u
    }
  }
}
if (Test-Path "models") {
  Get-ChildItem "models" -File | Where-Object { $_.Extension -match '^\.(glb|gltf)$' } | ForEach-Object {
    $u = "./models/" + [System.Uri]::EscapeDataString($_.Name)
    $items += [PSCustomObject]@{
      id = "hosted-glb-" + ($_.BaseName -replace '[^a-zA-Z0-9]+','-').ToLower()
      name = ($_.BaseName -replace '[-_]+',' ').Trim()
      fileName = $_.Name
      type = "hosted"
      finish = "original"
      url = $u
    }
  }
}
$json = if ($items.Count -eq 0) { "[]" } elseif ($items.Count -eq 1) { "[" + ($items[0] | ConvertTo-Json -Depth 3) + "]" } else { $items | ConvertTo-Json -Depth 3 }
[System.IO.File]::WriteAllText((Join-Path (Get-Location).Path "catalog.json"), $json, (New-Object System.Text.UTF8Encoding($false)))
Write-Host "catalog.json updated with $($items.Count) handle(s)!"
