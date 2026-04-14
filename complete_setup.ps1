#Requires -RunAsAdministrator

Write-Host "MySQL Password Reset and Database Setup" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""

$mysqlBin = "C:\Program Files\MySQL\MySQL Server 8.0\bin"
$mysqld = Join-Path $mysqlBin "mysqld.exe"
$mysql = Join-Path $mysqlBin "mysql.exe"
$serviceName = "MySQL80"
$newPassword = "admin123"

function Wait-ForMysql {
    param(
        [int]$TimeoutSeconds = 30
    )
    $endTime = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $endTime) {
        try {
            & $mysql -u root -e "SELECT 1;" > $null 2>&1
            if ($LASTEXITCODE -eq 0) {
                return $true
            }
        } catch {
            # ignore
        }
        Start-Sleep -Seconds 1
    }
    return $false
}

Write-Host "Step 1: Stopping MySQL service..." -ForegroundColor Yellow
Stop-Service -Name $serviceName -ErrorAction SilentlyContinue
Start-Sleep -Seconds 3

Write-Host "Step 2: Starting MySQL in safe mode..." -ForegroundColor Yellow
$safeMode = Start-Process -FilePath $mysqld -ArgumentList "--skip-grant-tables --user=mysql" -WindowStyle Hidden -PassThru

if (-not (Wait-ForMysql -TimeoutSeconds 30)) {
    Write-Host "❌ MySQL safe mode did not start in time." -ForegroundColor Red
    Write-Host "Please make sure MySQL is not already running and try again." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "Step 3: Resetting password..." -ForegroundColor Yellow
$resetCommands = @"
ALTER USER 'root'@'localhost' IDENTIFIED BY '$newPassword';
FLUSH PRIVILEGES;
"@

$resetCommands | & $mysql -u root
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Password reset command failed." -ForegroundColor Red
    Write-Host "Attempting to stop safe mode and restart MySQL service..." -ForegroundColor Yellow
    Stop-Process -Id $safeMode.Id -Force -ErrorAction SilentlyContinue
    Start-Service -Name $serviceName
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "Step 4: Stopping safe mode..." -ForegroundColor Yellow
Stop-Process -Id $safeMode.Id -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 3

Write-Host "Step 5: Starting MySQL service..." -ForegroundColor Yellow
Start-Service -Name $serviceName
Start-Sleep -Seconds 5

Write-Host "Step 6: Testing connection..." -ForegroundColor Yellow
& $mysql -u root -p$newPassword -e "SELECT 'Connection successful!' as Test;"

if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Password reset failed or MySQL service did not start correctly." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host "" -ForegroundColor Green
Write-Host "✅ SUCCESS! Password reset to '$newPassword'" -ForegroundColor Green
Write-Host "" -ForegroundColor Green
Write-Host "Now creating database..." -ForegroundColor Yellow

$createResult = Get-Content "mysql_database.sql" | & $mysql -u root -p$newPassword
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Database created successfully!" -ForegroundColor Green
    Write-Host "" -ForegroundColor Green
    Write-Host "🎉 SETUP COMPLETE!" -ForegroundColor Green
    Write-Host "" -ForegroundColor Green
    Write-Host "MySQL Workbench Connection Details:" -ForegroundColor Cyan
    Write-Host "  Host: localhost" -ForegroundColor White
    Write-Host "  Username: root" -ForegroundColor White
    Write-Host "  Password: $newPassword" -ForegroundColor White
    Write-Host "  Database: lost_and_found_db" -ForegroundColor White
    Write-Host "" -ForegroundColor Green
    Write-Host "You can now open MySQL Workbench and connect!" -ForegroundColor Green
} else {
    Write-Host "❌ Database creation failed" -ForegroundColor Red
}

Read-Host "Press Enter to exit"