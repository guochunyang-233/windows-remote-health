# Windows Remote Health

A small PowerShell 5.1 utility for a **read-only**, on-demand Windows desktop/server health snapshot. It reports available memory, free C: space, operating-system boot time, a selected Windows service, adapter link status, and a bounded sample of selected System event IDs. It is not a remote-control client or a continuous monitor.

## Run

From a PowerShell prompt where trusted local scripts are permitted:

```powershell
.\RemoteHealth.ps1
.\RemoteHealth.ps1 -LookbackHours 2 -ServiceName 'TermService'
```

The default service is GameViewerService (UU Remote). It can be replaced with the actual service name. No administrative changes, packages, network requests, automatic service restarts, or execution-policy changes are performed. If the event log cannot be queried, the utility marks that result unavailable. A running service, up network link or lack of selected events does not prove remote session availability. Resource gate thresholds are advisory (2 GiB available RAM, 5 GiB free on C:). Do not paste live logs publicly without reviewing them.

## Test

Run on Windows at the ordinary user privilege level. Output is a JSON document; the smoke test verifies field types, valid timestamps, parameters and the read-only status assertion, and checks an intentionally nonexistent service without making changes. Unit checks do not establish remote connection stability.

## Scope and privacy

The project includes only source, documentation and a reproducible smoke test. No real machine data, logs, credentials, network addresses, system-changing operations, or executable binaries are distributed. This utility is independent and not affiliated with any remote-control vendor.