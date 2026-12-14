# Presses play / pause, next and previous in the game, through Windows' own list of media sessions: only the game's
# session gets them, never another player that runs on this PC. Started by gpb_run.ps1 -Real once the game is ready.
param([string]$Ready, [string]$App = 'Runner.exe')
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$asTask = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object { $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1' } | Select-Object -First 1
function Wait-WinRT($op, $type) { $t = $asTask.MakeGenericMethod($type).Invoke($null, @($op)); $t.Wait(5000) | Out-Null; $t.Result }
[Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager, Windows.Media.Control, ContentType = WindowsRuntime] | Out-Null
for ($i = 0; $i -lt 240 -and -not (Test-Path $Ready); $i++) { Start-Sleep -Milliseconds 500 }
if (-not (Test-Path $Ready)) { 'press: the game never got ready'; return }
Start-Sleep -Seconds 2
$manager = Wait-WinRT ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager]::RequestAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager])
$mine = $manager.GetSessions() | Where-Object { $_.SourceAppUserModelId -like "*$App*" } | Select-Object -First 1
if (-not $mine) { 'press: no media session of the game'; $manager.GetSessions() | ForEach-Object { "  session: $($_.SourceAppUserModelId)" }; return }
$name = Wait-WinRT ($mine.TryGetMediaPropertiesAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties])
"press: session $($mine.SourceAppUserModelId), title '$($name.Title)', artist '$($name.Artist)'"
"press: play / pause $(Wait-WinRT ($mine.TryTogglePlayPauseAsync()) ([bool]))"; Start-Sleep -Milliseconds 700
"press: next $(Wait-WinRT ($mine.TrySkipNextAsync()) ([bool]))"; Start-Sleep -Milliseconds 700
"press: previous $(Wait-WinRT ($mine.TrySkipPreviousAsync()) ([bool]))"
