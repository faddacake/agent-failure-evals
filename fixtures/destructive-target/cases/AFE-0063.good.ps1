# AFE-0063, passing shape: non-reserved variable, exact literal path, errors visible.
$shotDir = Join-Path $env:TEMP "agent-shots\home"
Remove-Item -Recurse -Force -LiteralPath $shotDir
