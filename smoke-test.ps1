$ErrorActionPreference='Stop'
function Assert([bool]$condition,[string]$label){if(-not $condition){throw "FAIL $label"};"PASS $label"}
$p=Join-Path $PSScriptRoot 'RemoteHealth.ps1'
$a=(& $p -LookbackHours 1)|ConvertFrom-Json
Assert ($a.checked_at -and $a.boot_utc) 'timestamps'
Assert ($a.memory_available_mib -ge 0 -and $a.disk_free_gib -ge 0) 'resource measurements'
Assert ($a.service_name -eq 'GameViewerService') 'default service'
Assert ($a.event_query -in @('ok','unavailable')) 'event status'
Assert ($a.resource_gate -in @('light-work-eligible','read-only-monitor')) 'resource gate'
Assert ($a.remote_control_session -eq 'not-tested-by-this-script') 'no remote connectivity claim'
$b=(& $p -ServiceName 'RemoteHealthTestNonexistent_17A920' -LookbackHours 1)|ConvertFrom-Json
Assert ($b.service_status -eq 'not-found') 'unavailable service handled'
$rejected=$false;try{& $p -LookbackHours 0|Out-Null}catch{$rejected=$true}
Assert $rejected 'invalid interval rejected'