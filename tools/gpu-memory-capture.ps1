# Read-only Windows GPU / system-memory sampler for LARP testing.
#
# This script only reads Windows performance counters and process statistics.
# It does not modify GPU clocks, voltage, power limits, drivers, registry,
# game settings, or running processes.
#
# Usage (PowerShell, preferably Run as Administrator):
#   .\tools\gpu-memory-capture.ps1
#   .\tools\gpu-memory-capture.ps1 -IntervalSeconds 5 -OutputPath .\run-a-memory.csv
#
# Start the game first, then run this script. Press Ctrl+C to stop.
# The CSV is flushed after every sample so an interrupted capture is retained.
#
# GPU Process Memory instances include PID and adapter LUID. The ProcessName
# column resolves the PID so LARP can be separated from other applications.

[CmdletBinding()]
param(
    [ValidateRange(1, 60)]
    [int]$IntervalSeconds = 5,

    [string]$OutputPath = ""
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $stamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $OutputPath = Join-Path (Get-Location) "hailmary-memory-$stamp.csv"
}

$outputParent = Split-Path -Parent $OutputPath
if (-not [string]::IsNullOrWhiteSpace($outputParent) -and -not (Test-Path -LiteralPath $outputParent)) {
    New-Item -ItemType Directory -Path $outputParent -Force | Out-Null
}

$wantedCounters = @(
    "\GPU Adapter Memory(*)\Dedicated Usage",
    "\GPU Adapter Memory(*)\Shared Usage",
    "\GPU Adapter Memory(*)\Total Committed",
    "\GPU Local Adapter Memory(*)\Local Usage",
    "\GPU Non Local Adapter Memory(*)\Non Local Usage",
    "\GPU Process Memory(*)\Dedicated Usage",
    "\GPU Process Memory(*)\Shared Usage",
    "\GPU Process Memory(*)\Local Usage",
    "\GPU Process Memory(*)\Non Local Usage",
    "\GPU Process Memory(*)\Total Committed",
    "\Memory\Available MBytes",
    "\Memory\Committed Bytes",
    "\Memory\Commit Limit",
    "\Memory\Pages Input/sec",
    "\Paging File(_Total)\% Usage"
)

$installedPaths = @{}
try {
    foreach ($set in (Get-Counter -ListSet * -ErrorAction Stop)) {
        foreach ($counterPath in $set.Paths) {
            if ($null -ne $counterPath) {
                $installedPaths[$counterPath.ToLowerInvariant()] = $counterPath
            }
        }
    }
}
catch {
    Write-Warning "Could not enumerate all counter sets. I will try the standard English paths directly. $($_.Exception.Message)"
}

$counterPaths = @()
foreach ($wanted in $wantedCounters) {
    $key = $wanted.ToLowerInvariant()
    if ($installedPaths.Count -eq 0 -or $installedPaths.ContainsKey($key)) {
        $counterPaths += $wanted
    }
}

$header = "TimestampUtc,Source,Counter,InstanceName,PID,ProcessName,Value,Unit,ValueMiB,CounterPath"
Set-Content -LiteralPath $OutputPath -Value $header -Encoding UTF8

Write-Host "Output: $OutputPath"
Write-Host "Sampling every $IntervalSeconds second(s). Press Ctrl+C to stop."
if ($counterPaths.Count -eq 0) {
    Write-Warning "No standard GPU/system counters were found. Process memory rows will still be recorded when larp.exe is running."
}
else {
    Write-Host "Performance counters found: $($counterPaths.Count)"
}

$counterFailureShown = $false

while ($true) {
    $watch = [System.Diagnostics.Stopwatch]::StartNew()
    $rows = [System.Collections.Generic.List[object]]::new()
    $counterResult = $null

    if ($counterPaths.Count -gt 0) {
        try {
            $counterResult = Get-Counter -Counter $counterPaths -SampleInterval 1 -MaxSamples 1 -ErrorAction Stop
            $counterFailureShown = $false
        }
        catch {
            if (-not $counterFailureShown) {
                Write-Warning "Windows could not read one or more selected counters. The capture will continue with process memory. $($_.Exception.Message)"
                $counterFailureShown = $true
            }
        }
    }

    $timestampUtc = [DateTime]::UtcNow.ToString("o")
    if ($null -ne $counterResult -and $null -ne $counterResult.Timestamp) {
        $timestampUtc = $counterResult.Timestamp.ToUniversalTime().ToString("o")
    }

    $processes = @(Get-Process -ErrorAction SilentlyContinue)
    $processNames = @{}
    foreach ($process in $processes) {
        $processNames[[string]$process.Id] = $process.ProcessName
    }

    if ($null -ne $counterResult) {
        foreach ($sample in $counterResult.CounterSamples) {
            $counterName = [string]$sample.Path
            if ($counterName.Contains("\")) {
                $counterName = $counterName.Substring($counterName.LastIndexOf("\") + 1)
            }

            $instanceName = [string]$sample.InstanceName
            $processId = $null
            $processName = ""

            if ($instanceName -match "(?i)(?:^|_)pid_(\d+)") {
                $processId = [int]$Matches[1]
                if ($processNames.ContainsKey([string]$processId)) {
                    $processName = [string]$processNames[[string]$processId]
                }
            }

            $value = [double]$sample.CookedValue
            $unit = "counter units"
            $valueMiB = $null

            if ($counterName -match "(?i)Usage|Total Committed|Committed Bytes|Commit Limit") {
                $unit = "bytes"
                $valueMiB = [math]::Round($value / 1MB, 2)
            }
            elseif ($counterName -match "(?i)Available MBytes") {
                $unit = "MiB"
                $valueMiB = [math]::Round($value, 2)
            }
            elseif ($counterName -match "(?i)% Usage") {
                $unit = "percent"
            }
            elseif ($counterName -match "(?i)Pages Input/sec") {
                $unit = "pages/sec"
            }

            $rows.Add([pscustomobject]@{
                TimestampUtc = $timestampUtc
                Source       = "PerformanceCounter"
                Counter      = $counterName
                InstanceName = $instanceName
                PID          = $processId
                ProcessName  = $processName
                Value        = $value
                Unit         = $unit
                ValueMiB     = $valueMiB
                CounterPath  = [string]$sample.Path
            })
        }
    }

    foreach ($process in $processes) {
        if ($process.ProcessName -ieq "larp") {
            $rows.Add([pscustomobject]@{
                TimestampUtc = $timestampUtc
                Source       = "Process"
                Counter      = "Private Bytes"
                InstanceName = $process.ProcessName
                PID          = $process.Id
                ProcessName  = $process.ProcessName
                Value        = [double]$process.PrivateMemorySize64
                Unit         = "bytes"
                ValueMiB     = [math]::Round($process.PrivateMemorySize64 / 1MB, 2)
                CounterPath  = ""
            })
            $rows.Add([pscustomobject]@{
                TimestampUtc = $timestampUtc
                Source       = "Process"
                Counter      = "Working Set"
                InstanceName = $process.ProcessName
                PID          = $process.Id
                ProcessName  = $process.ProcessName
                Value        = [double]$process.WorkingSet64
                Unit         = "bytes"
                ValueMiB     = [math]::Round($process.WorkingSet64 / 1MB, 2)
                CounterPath  = ""
            })
        }
    }

    if ($rows.Count -gt 0) {
        $rows | Export-Csv -LiteralPath $OutputPath -NoTypeInformation -Append -Encoding UTF8
    }

    $watch.Stop()
    $remainingMs = [int](($IntervalSeconds - $watch.Elapsed.TotalSeconds) * 1000)
    if ($remainingMs -gt 0) {
        Start-Sleep -Milliseconds $remainingMs
    }
}
