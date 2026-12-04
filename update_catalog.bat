@echo off
powershell -NoProfile -Command ^
  "$modelsDir = Join-Path $PSScriptRoot 'models';" ^
  "if (-not (Test-Path $modelsDir)) { New-Item -ItemType Directory -Path $modelsDir | Out-Null };" ^
  "$thumbsDir = Join-Path $PSScriptRoot 'thumbs';" ^
  "$items = @();" ^
  "Get-ChildItem -Path $modelsDir -Filter '*.glb' | Sort-Object Name | ForEach-Object {" ^
  "  $slug = $_.BaseName;" ^
  "  $label = ($slug -replace '[-_]+', ' ').ToUpper();" ^
  "  $thumbFile = Join-Path $thumbsDir ($slug + '.jpg');" ^
  "  $thumbUrl = if (Test-Path $thumbFile) { './thumbs/' + $slug + '.jpg' } else { '' };" ^
  "  $items += [PSCustomObject]@{ id = $slug; name = $label; url = './models/' + $_.Name; thumb = $thumbUrl; finish = 'original' };" ^
  "};" ^
  "$json = ConvertTo-Json -InputObject @($items) -Depth 3;" ^
  "[System.IO.File]::WriteAllText((Join-Path $PSScriptRoot 'catalog.json'), $json);" ^
  "Write-Host ('Created catalog.json with ' + $items.Count + ' handle(s).')"
pause