param(
	[string]$Godot = 'godot',
	[int]$Samples = 100,
	[switch]$SkipBalance,
	[switch]$CheckRuntime
)
$ErrorActionPreference = 'Stop'

function Test-UnexpectedGodotErrors([object[]]$Lines) {
	foreach ($line in $Lines) {
		$text = [string]$line
		if ($text -match 'ERROR:' -and
			$text -match "res://addons/godot_mcp_toolkit/runtime/mcp_runtime_server\.gd" -and
			$text -match 'Attempt to open script|Failed loading resource|Failed to create an autoload|Failed to instantiate an autoload') {
			continue
		}
		if ($text -match 'SCRIPT ERROR|ERROR:|SMOKE FAIL') { return $true }
	}
	return $false
}

Push-Location (Split-Path -Parent $PSScriptRoot)
$originalAppData = $env:APPDATA
$originalLocalData = $env:LOCALAPPDATA
$originalRuntime = $env:GODOT_MCP_RUNTIME
try {
	if ($Godot -eq 'godot' -and -not (Get-Command godot -ErrorAction SilentlyContinue)) {
		$console = Join-Path $HOME 'Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'
		if (Test-Path -LiteralPath $console -PathType Leaf) { $Godot = $console }
	}
	# A test process must never replace the editor's runtime registration or save.
	$env:APPDATA = Join-Path (Get-Location) '.godot/testdata'
	$env:LOCALAPPDATA = Join-Path (Get-Location) '.godot/local'
	New-Item -ItemType Directory -Force -Path $env:APPDATA,$env:LOCALAPPDATA | Out-Null
	$env:GODOT_MCP_RUNTIME = '0'
	if ($CheckRuntime -and -not (Test-Path -LiteralPath 'addons/godot_mcp_toolkit/runtime/mcp_runtime_server.gd')) {
		throw 'The optional runtime check needs Godot MCP Toolkit. Install it locally or omit -CheckRuntime.'
	}
	if (-not (Test-Path -LiteralPath '.godot/global_script_class_cache.cfg') -or
		-not (Test-Path -LiteralPath 'art/roster.png.import') -or
		-not (Test-Path -LiteralPath 'art/rivals.png.import')) {
		$importLog = Join-Path (Get-Location) '.godot/import.log'
		$importOutput = & $Godot --headless --path . --import --log-file $importLog 2>&1
		if ($LASTEXITCODE -ne 0 -or (Test-UnexpectedGodotErrors $importOutput) -or
			-not (Test-Path -LiteralPath '.godot/global_script_class_cache.cfg')) {
			$importOutput | ForEach-Object { Write-Output "$_" }
			throw "Godot import failed. See $importLog"
		}
		Write-Output 'Godot import complete'
	}
	# A script exception or timeout can return status 0. Check completion too.
	$checks = [ordered]@{
		smoke_test = 'SMOKE: done'
		rules_test = 'Rules complete:'
		sim_test = 'UI test complete'
		career_test = 'Career complete:'
	}
	if ($CheckRuntime) { $checks['runtime_test'] = 'Runtime check complete' }
	if (-not $SkipBalance) { $checks['balance'] = 'heel mode 3 opener' }
	foreach ($test in $checks.Keys) {
		$env:GODOT_MCP_RUNTIME = if ($test -eq 'runtime_test') { '1' } else { '0' }
		$flags = @('--headless','--path','.','--script',"res://tests/$test.gd",'--quit-after','5000')
		$flags += @('--log-file', (Join-Path (Get-Location) ".godot/$test.log"))
		if ($test -eq 'career_test') { $flags += @('--fixed-fps','10') }
		if ($test -eq 'balance') { $flags += @('--',"$Samples") }
		$output = & $Godot @flags 2>&1
		$status = $LASTEXITCODE
		$output | ForEach-Object { Write-Output "$_" }
		$unexpected = Test-UnexpectedGodotErrors $output
		if ($status -ne 0 -or $unexpected -or -not ($output -match $checks[$test])) {
			throw "$test failed or did not finish"
		}
	}
} finally {
	$env:GODOT_MCP_RUNTIME = $originalRuntime
	$env:APPDATA = $originalAppData
	$env:LOCALAPPDATA = $originalLocalData
	Pop-Location
}
