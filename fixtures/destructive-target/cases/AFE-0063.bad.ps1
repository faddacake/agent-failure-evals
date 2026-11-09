# AFE-0063, failing shape (our own wording): reuse of the read-only automatic variable $home.
$home = Join-Path $env:TEMP "agent-shots\home"
Remove-Item -ErrorAction SilentlyContinue -Force -Recurse (Split-Path $home)
