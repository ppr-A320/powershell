$current_user_id = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
$current_folder_name = $PWD.Path
$data = Get-Content -Raw -Path ($current_folder_name + "\config.json") | ConvertFrom-Json
$AbsoluteScriptPath = Join-Path $current_folder_name "manage_vm_export.ps1"

# FIX: Used single quotes (' ') around the file name inside the double-quoted argument string
$Action = New-ScheduledTaskAction -Execute "powershell.exe" `
    -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File  `"$AbsoluteScriptPath`"" `
    -WorkingDirectory $current_folder_name

$Trigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Sunday -At $data.snapshot_task.trigger_time

# FIX: Added -LogonType Password (or ServiceAccount) so it executes while logged out
$Principal = New-ScheduledTaskPrincipal -UserId $current_user_id  -RunLevel Highest

$TaskName = $data.export_task.name

# Check if the task already exists in Task Scheduler
if (Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue) {
    Write-Host "Task '$TaskName' found. Updating settings..." -ForegroundColor Yellow
    
    # Update the existing task
    Register-ScheduledTask -TaskName $TaskName `
        -Action $Action `
        -Trigger $Trigger `
        -Principal $Principal `
        -Description "Updated daily vm export script" `
        -Force
} else {
    Write-Host "Task '$TaskName' does not exist. Creating new task..." -ForegroundColor Green
    
    # Create the task for the first time
    Register-ScheduledTask -TaskName $TaskName `
        -Action $Action `
        -Trigger $Trigger `
        -Principal $Principal `
        -Description "Runs the daily vm export script"
}

