# Sync Supabase URL and ANON key from backend/.env or backend/.env.example → frontend/assets/.env
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$backendEnv = Join-Path $root "..\backend\.env"
if (-not (Test-Path $backendEnv)) {
  $backendEnv = Join-Path $root "..\backend\.env.example"
}

$content = Get-Content $backendEnv -Raw
$url = if ($content -match 'SUPABASE_URL=(.+)') { $Matches[1].Trim() } else { '' }
$anon = if ($content -match 'SUPABASE_ANON_KEY=(.+)') { $Matches[1].Trim() } else { '' }

if (-not $url -or -not $anon) {
  Write-Error "Could not parse SUPABASE_URL or SUPABASE_ANON_KEY from $backendEnv"
}

$out = @"
# Auto-synced from backend env — verify ANON key role is ``anon`` in Supabase Dashboard
SUPABASE_URL=$url
SUPABASE_ANON_KEY=$anon
"@

$dest = Join-Path $root "assets\.env"
Set-Content -Path $dest -Value $out -Encoding UTF8
Write-Host "Wrote $dest"
Write-Host "If login fails, replace SUPABASE_ANON_KEY with the anon public key (not service_role) from Dashboard → Settings → API"
