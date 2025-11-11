param(
  [string]$ServerInstance = ".\SQLEXPRESS",
  [string]$Database = "DataWarehouse"
)

$ErrorActionPreference = 'Stop'

function Invoke-Sql {
  param([string]$InputFile, [switch]$UseDb, [string]$Query)
  $args = @('-S', $ServerInstance, '-E', '-b')
  if ($UseDb) { $args += @('-d', $Database) }
  if ($InputFile) { $args += @('-i', $InputFile) }
  if ($Query) { $args += @('-Q', $Query) }
  & sqlcmd @args
  if ($LASTEXITCODE -ne 0) { throw "sqlcmd failed for $InputFile $Query" }
}

$repoRoot = (Resolve-Path "$PSScriptRoot/..\").Path
Write-Host "Using server instance: $ServerInstance"
Write-Host "Repo root: $repoRoot"

# 1) Create DB and schemas
Invoke-Sql -InputFile (Join-Path $repoRoot 'scripts/init_database.sql')

# 2) Create DDLs (bronze, silver)
Invoke-Sql -InputFile (Join-Path $repoRoot 'scripts/bronze/ddl_bronze.sql') -UseDb
Invoke-Sql -InputFile (Join-Path $repoRoot 'scripts/silver/ddl_silver.sql') -UseDb

# 3) Create load procedures
Invoke-Sql -InputFile (Join-Path $repoRoot 'scripts/bronze/proc_load_bronze.sql') -UseDb
Invoke-Sql -InputFile (Join-Path $repoRoot 'scripts/silver/proc_load_silver.sql') -UseDb

# 4) Execute loads
Invoke-Sql -Query 'EXEC bronze.load_bronze;' -UseDb
Invoke-Sql -Query 'EXEC silver.load_silver;' -UseDb

# 5) Create gold views
Invoke-Sql -InputFile (Join-Path $repoRoot 'scripts/gold/ddl_gold.sql') -UseDb

Write-Host 'End-to-end run completed.'
Write-Host 'Next: run tests via tests/quality_checks_*.sql on the DataWarehouse DB.'

