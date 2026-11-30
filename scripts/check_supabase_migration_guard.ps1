$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$migrationDirectory = Join-Path $root 'supabase/migrations'
$blockedMigrations = @(
  '20261120000100_create_game_question_bank.sql',
  '20261120000200_seed_authorized_teachers.sql'
)

$found = @()
foreach ($migration in $blockedMigrations) {
  $path = Join-Path $migrationDirectory $migration
  if (Test-Path -LiteralPath $path -PathType Leaf) {
    $found += $migration
  }
}

if ($found.Count -eq 0) {
  Write-Output 'OK: no protected migrations are present in supabase/migrations.'
  exit 0
}

foreach ($migration in $found) {
  if ($migration -eq '20261120000200_seed_authorized_teachers.sql') {
    Write-Warning "Pending authorization: $migration remains in supabase/migrations and must not be applied without explicit approval."
  } else {
    Write-Error "Blocked migration found in supabase/migrations: $migration"
  }
}

exit 1
