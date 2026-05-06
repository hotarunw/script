<# :
@echo off
@setlocal
@set _args_=%*
@powershell -noprofile "[ScriptBlock]::Create((${%~f0} | out-string)).Invoke(@(iex('&{$args} ' + $env:_args_)))"
@exit /b %errorlevel%
#>
Add-Type -AssemblyName System.Windows.Forms
$displayCount = [System.Windows.Forms.Screen]::AllScreens.Count

$maxDisplayCount = 4

if ($displayCount -eq $maxDisplayCount) {
    DisplaySwitch.exe 4
}
else {
    DisplaySwitch.exe 3
}
