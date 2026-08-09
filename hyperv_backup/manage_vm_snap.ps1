$current_folder_name = $PWD.Path
$data = Get-Content -Raw -Path ($current_folder_name + "\config.json") | ConvertFrom-Json
$datetime= Get-Date -Format "yyyyMMdd_HHmmss"
$VMName = $data.vm_name
$KeepCount = $data.snapshot_task.keepCount
$snapshot_name = "$VMName-snap-$datetime"

Start-Transcript -Path  ( $current_folder_name + "\Logs\logs-snap.log") -Append

Get-VMSnapshot  -VMName $VMName  | Out-Host

Checkpoint-VM -Name  $VMName  -SnapshotName  $snapshot_name

# Get all snapshots, sort from newest to oldest, and skip the 2 newest
Get-VMSnapshot -VMName $VMName | 
    Sort-Object CreationTime -Descending | 
    Select-Object -Skip $KeepCount | 
    Remove-VMSnapshot
# Place this at the very bottom of your script
Stop-Transcript