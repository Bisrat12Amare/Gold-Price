# Werq (ወርቅ) — Windows setup script
# Run from backend/: .\scripts\setup.ps1

$ErrorActionPreference = "Stop"
$BackendRoot = Split-Path -Parent $PSScriptRoot
Set-Location $BackendRoot

Write-Host "=== Werq Backend Setup ===" -ForegroundColor Cyan

if (-not (Get-Command supabase -ErrorAction SilentlyContinue)) {
    Write-Host "Installing Supabase CLI via scoop/winget..." -ForegroundColor Yellow
    Write-Host "Install manually: https://supabase.com/docs/guides/cli" -ForegroundColor Yellow
    exit 1
}

if (-not (Test-Path ".env")) {
    Copy-Item ".env.example" ".env"
    Write-Host "Created .env from .env.example — update keys before production." -ForegroundColor Green
}

Write-Host "Starting local Supabase..." -ForegroundColor Cyan
supabase start

$status = supabase status --output json | ConvertFrom-Json
$envContent = @"
SUPABASE_URL=$($status.API_URL)
SUPABASE_ANON_KEY=$($status.ANON_KEY)
SUPABASE_SERVICE_ROLE_KEY=$($status.SERVICE_ROLE_KEY)
DATABASE_URL=$($status.DB_URL)
"@

Set-Content -Path ".env" -Value $envContent -Encoding UTF8
Write-Host "Updated .env with local Supabase credentials." -ForegroundColor Green

Write-Host "Resetting database (migrations + seed)..." -ForegroundColor Cyan
supabase db reset

if (Get-Command npm -ErrorAction SilentlyContinue) {
    npm install
    npm run setup
}

Write-Host "`nSetup complete!" -ForegroundColor Green
Write-Host "Studio: http://127.0.0.1:54323" -ForegroundColor Cyan
Write-Host "API:    http://127.0.0.1:54321" -ForegroundColor Cyan
