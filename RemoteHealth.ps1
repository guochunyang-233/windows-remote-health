# Remote desktop health snapshot (read-only)
param([ValidateRange(1,24)][int]$LookbackHours=4,[ValidateNotNullOrEmpty()][string]$ServiceName='GameViewerService')
$ErrorActionPreference='Stop'
$os=Get-CimInstance Win32_OperatingSystem
$disk=Get-PSDrive C
$service=Get-Service -Name $ServiceName -ErrorAction SilentlyContinue
$adapter=@(Get-NetAdapter -ErrorAction SilentlyContinue|Select-Object Name,Status,LinkSpeed)
$eventState='ok'; $events=@()
try {
    $events=@(Get-WinEvent -FilterHashtable @{LogName='System';StartTime=(Get-Date).AddHours(-$LookbackHours);Id=41,42,107,6005,6006,6008,1001,10400,10401} -MaxEvents 20 -ErrorAction Stop | Select-Object TimeCreated,Id,ProviderName)
} catch {
    if($_.FullyQualifiedErrorId -notlike 'NoMatchingEventsFound*') {$eventState='unavailable'}
}
$mem=[math]::Round($os.FreePhysicalMemory/1024)
$free=[math]::Round($disk.Free/1GB,2)
[pscustomobject]@{
    checked_at=(Get-Date).ToString('o')
    boot_utc=$os.LastBootUpTime.ToUniversalTime().ToString('o')
    memory_available_mib=$mem
    disk_free_gib=$free
    service_name=$ServiceName
    service_status=if($service){$service.Status.ToString()}else{'not-found'}
    service_start_type=if($service){$service.StartType.ToString()}else{'unknown'}
    adapters=$adapter
    event_query=$eventState
    recent_selected_system_events=$events
    resource_gate=if($mem -ge 2048 -and $free -ge 5){'light-work-eligible'}else{'read-only-monitor'}
    remote_control_session='not-tested-by-this-script'
    advice='Do not infer remote control availability from a running service; verify through the authorized control interface.'
}|ConvertTo-Json -Depth 5
