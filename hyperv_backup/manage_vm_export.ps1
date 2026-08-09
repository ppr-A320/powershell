$current_folder_name = $PWD.Path
$data = Get-Content -Raw -Path ($current_folder_name + "\config.json") | ConvertFrom-Json
$datetime= Get-Date -Format "yyyyMMdd_HHmmss"
$VMName = $data.vm_name
$KeepCount = $data.export_task.keepCount
$export_folder = $data.export_task.folder 
$export_name = "$VMName-export-$datetime"



Start-Transcript -Path ($current_folder_name + "\Logs\logs-export.log") -Append


Export-VM -Name $VMName  -Path "$export_folder\$export_name"

Write-Output "Current dir list."
Get-ChildItem -Path $export_folder -Directory | 
    Sort-Object CreationTime -Descending | Out-Host

Write-Output "To delete list."
Get-ChildItem -Path $export_folder -Directory | 
    Sort-Object CreationTime -Descending | 
    Select-Object -Skip $KeepCount | Out-Host

Get-ChildItem -Path $export_folder -Directory | 
    Sort-Object CreationTime -Descending | 
    Select-Object -Skip $KeepCount | Remove-Item -Recurse -Force

# Place this at the very bottom of your script
Stop-Transcript