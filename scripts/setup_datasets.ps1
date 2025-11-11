param(
  [string]$SourceRoot = (Resolve-Path "$PSScriptRoot/../datasets").Path,
  [string]$DestRoot = 'C:\sql\dwh_project\datasets'
)

$ErrorActionPreference = 'Stop'

Write-Host "Source datasets: $SourceRoot"
Write-Host "Destination   : $DestRoot"

# Create destination directories
foreach ($sub in 'source_crm','source_erp') {
  $dir = Join-Path $DestRoot $sub
  if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
}

# Copy CRM files (names already match the procedure)
Copy-Item (Join-Path $SourceRoot 'source_crm/cust_info.csv') (Join-Path $DestRoot 'source_crm/cust_info.csv') -Force
Copy-Item (Join-Path $SourceRoot 'source_crm/prd_info.csv') (Join-Path $DestRoot 'source_crm/prd_info.csv') -Force
Copy-Item (Join-Path $SourceRoot 'source_crm/sales_details.csv') (Join-Path $DestRoot 'source_crm/sales_details.csv') -Force

# Copy ERP files; stored proc expects lowercase names
Copy-Item (Join-Path $SourceRoot 'source_erp/LOC_A101.csv') (Join-Path $DestRoot 'source_erp/loc_a101.csv') -Force
Copy-Item (Join-Path $SourceRoot 'source_erp/CUST_AZ12.csv') (Join-Path $DestRoot 'source_erp/cust_az12.csv') -Force
Copy-Item (Join-Path $SourceRoot 'source_erp/PX_CAT_G1V2.csv') (Join-Path $DestRoot 'source_erp/px_cat_g1v2.csv') -Force

Write-Host 'Copied datasets to destination.'

# Try to grant read access to common SQL Server service accounts
try {
  $null = icacls $DestRoot /grant 'NT Service\MSSQLSERVER:(RX)' 2>$null
  $null = icacls $DestRoot /grant 'NT Service\MSSQL$SQLEXPRESS:(RX)' 2>$null
  Write-Host 'Attempted to grant read access to SQL Server services (ignore if not present).'
} catch {
  Write-Host 'Skipping permission grant; please ensure your SQL Server service can read the folder if BULK INSERT fails.'
}

Write-Host 'Dataset setup complete.'

