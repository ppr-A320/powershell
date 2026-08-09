$current_user_id = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
$current_folder_name = $PWD.Path
$data = Get-Content -Raw -Path  ($current_folder_name + "\config.json") | ConvertFrom-Json
$AbsoluteScriptPath = Join-Path $current_folder_name "manage_vm_snap.ps1"

$Action = New-ScheduledTaskAction -Execute "powershell.exe" `
    -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$AbsoluteScriptPath`"" `
    -WorkingDirectory $current_folder_name

$Trigger = New-ScheduledTaskTrigger -Daily -At $data.snapshot_task.trigger_time

$Principal = New-ScheduledTaskPrincipal -UserId $current_user_id -RunLevel Highest

$TaskName = $data.snapshot_task.name

# Check if the task already exists in Task Scheduler
if (Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue) {
    Write-Host "Task '$TaskName' found. Updating settings..." -ForegroundColor Yellow
    
    # Update the existing task
    Register-ScheduledTask -TaskName $TaskName `
        -Action $Action `
        -Trigger $Trigger `
        -Principal $Principal `
        -Description "Updated daily vm snapshot script" `
        -Force
} else {
    Write-Host "Task '$TaskName' does not exist. Creating new task..." -ForegroundColor Green
    
    # Create the task for the first time
    Register-ScheduledTask -TaskName $TaskName `
        -Action $Action `
        -Trigger $Trigger `
        -Principal $Principal `
        -Description "Runs the daily vm snapshot script"
}
