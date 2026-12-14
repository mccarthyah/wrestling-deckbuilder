param(
	[string]$Godot = 'godot',
	[string]$OutputPath = 'docs'
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$destination = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
$work = Join-Path $root ('.godot/web-' + [guid]::NewGuid().ToString('N'))
$game = Join-Path $work 'game'
$site = Join-Path $work 'site'
$original = @{}

function Invoke-RopebreakGodot([string]$Step, [string[]]$Flags) {
	$log = Join-Path $work "$Step.log"
	$output = & $Godot --headless --log-file $log @Flags 2>&1
	if ($LASTEXITCODE -ne 0 -or ($output -match 'SCRIPT ERROR|ERROR:') -or
		($Step -eq 'verify' -and -not ($output -match 'Pack smoke complete'))) {
		$output | ForEach-Object { Write-Output "$_" }
		throw "Web $Step failed. See $log"
	}
	Write-Output "Web $Step complete"
}

if ($Godot -eq 'godot' -and -not (Get-Command godot -ErrorAction SilentlyContinue)) {
	$console = Join-Path $HOME 'Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe'
	if (Test-Path -LiteralPath $console -PathType Leaf) { $Godot = $console }
}
$Godot = (Get-Command $Godot -CommandType Application).Source
New-Item -ItemType Directory -Path $game,$site -Force | Out-Null
try {
	# Keep local editor settings, add-ons, previous exports and tests out of the pack.
	foreach ($item in 'export_presets.cfg','icon.svg','art','autoloads','combat','data','scenes') {
		Copy-Item -LiteralPath (Join-Path $root $item) -Destination $game -Recurse
	}
	# Enabling the toolkit in the editor can write both entries back to project.godot.
	$settings = Get-Content -LiteralPath (Join-Path $root 'project.godot') -Encoding UTF8
	$release = $settings -notmatch '^\s*MCPRuntimeServer\s*=|^\s*enabled\s*=.*addons/godot_mcp_toolkit/plugin\.cfg'
	[IO.File]::WriteAllLines((Join-Path $game 'project.godot'), [string[]]$release)
	foreach ($key in 'TEMP','TMP','TMPDIR','APPDATA','LOCALAPPDATA','XDG_DATA_HOME') {
		$original[$key] = [Environment]::GetEnvironmentVariable($key)
	}
	$env:TEMP = $work
	$env:TMP = $work
	$env:TMPDIR = $work
	Invoke-RopebreakGodot 'import' @('--path',$game,'--import')
	Invoke-RopebreakGodot 'export' @('--path',$game,'--export-release','Web',(Join-Path $site 'index.html'))
	foreach ($ext in 'html','js','wasm','pck','audio.worklet.js','audio.position.worklet.js') {
		if ((Get-Item -LiteralPath (Join-Path $site "index.$ext")).Length -eq 0) {
			throw "Empty web output index.$ext"
		}
	}
	$html = Join-Path $site 'index.html'
	[IO.File]::WriteAllText($html, [IO.File]::ReadAllText($html).TrimEnd() + "`n")
	# Run outside the project with isolated saves to catch missing packaged resources.
	$env:APPDATA = $work
	$env:LOCALAPPDATA = $work
	$env:XDG_DATA_HOME = $work
	Push-Location $site
	try {
		Invoke-RopebreakGodot 'verify' @('--main-pack','index.pck','--script',(Join-Path $PSScriptRoot 'package_test.gd'),'--quit-after','180')
	} finally {
		Pop-Location
	}
	New-Item -ItemType Directory -Force -Path $destination | Out-Null
	Get-ChildItem -LiteralPath $site -File -Filter 'index.*' | Copy-Item -Destination $destination -Force
	Write-Output "Verified web release in $destination"
} finally {
	foreach ($key in $original.Keys) {
		[Environment]::SetEnvironmentVariable($key, $original[$key])
	}
}
# Keep the staging directory and logs on failure for diagnostics.
$stage = (Resolve-Path -LiteralPath $work).Path
if ((Split-Path -Parent $stage) -eq (Join-Path $root '.godot') -and (Split-Path -Leaf $stage) -match '^web-[0-9a-f]{32}$') {
	Remove-Item -LiteralPath $stage -Recurse -Force
}
