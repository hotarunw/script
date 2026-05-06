<# :
@echo off
@setlocal
@set _args_=%*
@powershell -noprofile "[ScriptBlock]::Create((${%~f0} | out-string)).Invoke(@(iex('&{$args} ' + $env:_args_)))"
@exit /b %errorlevel%
#>
$devices = Get-AudioDevice -List | Where-Object { $_.Type -eq "PlayBack" };
$playing = Get-AudioDevice -Playback;

$nextIndex = $devices.Index.indexOf($playing.Index) + 1
if ($nextIndex -ge $devices.Length) {
    $nextIndex = 0
}

$null = Set-AudioDevice -Index $devices.Index[$nextIndex];
