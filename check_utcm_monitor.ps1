# Connect to Microsoft Graph (you'll need ConfigurationMonitoring.Read.All or ReadWrite.All)
# Connect-MgGraph -Scopes "ConfigurationMonitoring.Read.All"

# 1. List all your monitors
Write-Host "=== Listing all monitors ===" -ForegroundColor Cyan
$uri = "https://graph.microsoft.com/beta/admin/configurationManagement/configurationMonitors"
$monitors = Invoke-MgGraphRequest -Uri $uri -Method GET -OutputType PSObject | Select-Object -ExpandProperty value

$monitors | Format-Table id, displayName, description, status

# 2. Get detailed info for a specific monitor (replace with your monitor ID)
Write-Host "`n=== Getting monitor details ===" -ForegroundColor Cyan
$monitorId = $monitors[0].id  # Use first monitor, or replace with specific ID
Write-Host "Monitor ID: $monitorId" -ForegroundColor Yellow

$uri = "https://graph.microsoft.com/beta/admin/configurationManagement/configurationMonitors/$monitorId"
$monitorDetails = Invoke-MgGraphRequest -Uri $uri -Method GET -OutputType PSObject

# 3. Show the baseline definition
Write-Host "`n=== Baseline Definition ===" -ForegroundColor Cyan
$monitorDetails.baseline | ConvertTo-Json -Depth 10

# 4. Get the latest monitoring results
Write-Host "`n=== Latest Monitoring Results ===" -ForegroundColor Cyan
$uri = "https://graph.microsoft.com/beta/admin/configurationManagement/configurationMonitoringResults?`$filter=monitorId eq '$monitorId'&`$orderby=createdDateTime desc&`$top=1"
$results = Invoke-MgGraphRequest -Uri $uri -Method GET -OutputType PSObject | Select-Object -ExpandProperty value

if ($results) {
    $results | Format-List id, monitorId, status, driftsCount, createdDateTime
    
    # 5. Get any drifts detected
    if ($results[0].driftsCount -gt 0) {
        Write-Host "`n=== Configuration Drifts ===" -ForegroundColor Cyan
        $uri = "https://graph.microsoft.com/beta/admin/configurationManagement/configurationDrifts?`$filter=monitorId eq '$monitorId'"
        $drifts = Invoke-MgGraphRequest -Uri $uri -Method GET -OutputType PSObject | Select-Object -ExpandProperty value
        
        $drifts | Format-List id, resourceType, resourceId, status
    }
} else {
    Write-Host "No monitoring results yet - monitor may not have run" -ForegroundColor Yellow
}

# 6. Alternative: Check your snapshot if you used one
Write-Host "`n=== Checking Snapshots ===" -ForegroundColor Cyan
$uri = "https://graph.microsoft.com/beta/admin/configurationManagement/configurationSnapshotJobs"
$snapshots = Invoke-MgGraphRequest -Uri $uri -Method GET -OutputType PSObject | Select-Object -ExpandProperty value

$snapshots | Format-Table id, displayName, status, createdDateTime

# If you want to see what's in a snapshot
if ($snapshots.Count -gt 0) {
    $snapshotId = $snapshots[0].id
    Write-Host "`nTo see snapshot contents, use:" -ForegroundColor Yellow
    Write-Host "Invoke-WebRequest -Uri '$($snapshots[0].resourceLocation)' -OutFile snapshot.json" -ForegroundColor Green
}
