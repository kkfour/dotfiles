# Installs my apps, themes and configs on Windows 10/11. Safe to run again.
# Run it in a normal PowerShell window, not as administrator:
#   irm https://raw.githubusercontent.com/kkfour/dotfiles/main/windows/install.ps1 | iex
#
# Keep this file plain ASCII: Windows PowerShell 5.1 misreads anything else.

& {
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'    # its progress bar makes downloads very slow

$RepoZip = 'https://github.com/kkfour/dotfiles/archive/refs/heads/main.zip'
$FontUrl = 'https://raw.githubusercontent.com/ryanoasis/nerd-fonts/v3.5.1/patched-fonts/Iosevka'
$GoogleFonts = 'https://raw.githubusercontent.com/google/fonts/main/ofl'
$MillenniumUrl = 'https://github.com/SteamClientHomebrew/Installer/releases/latest/download/MillenniumInstaller-Windows.exe'
$MillenniumTheme = 'ipYjqODds05KMcvh7QJn'
$Temp = Join-Path ([IO.Path]::GetTempPath()) "dotfiles-$PID"

# Serpantinum fills in the theme colours on Linux. Here they are fixed: my gold theme.
$Colors = @{
    primary = 'f0be78'; secondary = 'f3d8ac'; error = 'e0604f'
    on_surface = 'fdfdfd'; on_surface_variant = '8d8d8d'
    outline = 'ababab'; outline_variant = '242424'
    surface_container_low = '0e0e0e'; surface_container = '141414'
    surface_container_high = '1d1d1d'; surface_container_highest = '242424'
}

# --- Helpers ----------------------------------------------------------------
function Heading($text) { Write-Host "==> $text" -ForegroundColor DarkYellow }
function Ask([string[]]$lines) {
    Write-Host ''
    $lines | ForEach-Object { Write-Host "  $_" -ForegroundColor Magenta }
    Read-Host '  Press Enter to continue' | Out-Null
}
function Stop-App([string[]]$names) {
    Get-Process -Name $names -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 3
}
function Install-App([string]$id) {
    winget install --id $id --exact --source winget --accept-package-agreements --accept-source-agreements
    # the two negative codes mean "already installed" and "no newer version"
    if ($LASTEXITCODE -notin 0, -1978335135, -1978335189) { throw "winget could not install $id (code $LASTEXITCODE)" }
    # make newly installed commands available in this window
    $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
}
function Save-Text([string]$path, [string]$text) {
    New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null
    [IO.File]::WriteAllText($path, $text)   # UTF-8 without BOM
}
function Copy-Config([string]$from, [string]$to) {
    New-Item -ItemType Directory -Force $to | Out-Null
    Copy-Item (Join-Path $from '*') $to -Recurse -Force
}
# Add-Font <name> <url>: install a .ttf for this user only
function Add-Font([string]$name, [string]$url) {
    $dir = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
    $key = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'
    New-Item -ItemType Directory -Force $dir | Out-Null
    if (-not (Test-Path $key)) { New-Item -Force $key | Out-Null }
    $file = Join-Path $dir "$name.ttf"
    if (-not (Test-Path $file)) {
        Write-Host "  Font: $name"
        Invoke-WebRequest $url -OutFile "$Temp\$name.ttf" -UseBasicParsing
        Move-Item "$Temp\$name.ttf" $file
    }
    Set-ItemProperty $key "$name (TrueType)" $file
}
# Write-Theme <template> <file>: fill a Serpantinum template with $Colors
function Write-Theme([string]$template, [string]$path) {
    $text = [IO.File]::ReadAllText($template)
    foreach ($name in $Colors.Keys) {
        $text = $text.Replace("{{colors.$name.default.hex}}", '#' + $Colors[$name])
        $text = $text.Replace("{{colors.$name.default.hex_stripped}}", $Colors[$name])
    }
    if ($text.Contains('{{')) { throw "$template uses a colour that is missing from this script" }
    Save-Text $path $text
}

# --- Steps ------------------------------------------------------------------
function Install-Font {
    foreach ($style in 'Regular', 'Bold', 'Italic', 'BoldItalic') {
        Add-Font "IosevkaNerdFont-$style" "$FontUrl/IosevkaNerdFont-$style.ttf"
    }
    Write-Host '  To use it: Windows Terminal > Settings > Defaults > Appearance > Font face.'
}

function Install-Configs {
    $configs = Join-Path $Repo 'base\home\.config'
    $target = Join-Path $HOME '.config'
    Copy-Config "$configs\micro" "$target\micro"
    # the "Age" line runs a Linux command, so leave it out
    $fastfetch = [IO.File]::ReadAllText("$configs\fastfetch\config.jsonc") | ConvertFrom-Json
    $fastfetch.modules = @($fastfetch.modules | Where-Object { $_.type -ne 'command' })
    # the picture only shows in kitty, so use the normal Windows logo
    $fastfetch.PSObject.Properties.Remove('logo')
    Save-Text "$target\fastfetch\config.jsonc" ($fastfetch | ConvertTo-Json -Depth 10)
}

function Install-Vesktop {
    Install-App 'Vencord.Vesktop'
    Write-Theme "$Themes\vesktop\system24.theme.css" "$env:APPDATA\vesktop\themes\system24.theme.css"
    # the font system24 uses
    foreach ($style in 'Light', 'LightItalic', 'Regular', 'Italic', 'Medium', 'MediumItalic') {
        Add-Font "DMMono-$style" "$GoogleFonts/dmmono/DMMono-$style.ttf"
    }
    Write-Host '  Turn the theme on in Vesktop > Settings > Vencord > Themes.'
}

function Install-Steam {
    Install-App 'Valve.Steam'
    $steam = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction SilentlyContinue).SteamExe
    if (-not $steam) { $steam = Join-Path ${env:ProgramFiles(x86)} 'Steam\steam.exe' }
    Start-Process $steam    # first launch creates Steam's files
    Ask 'Log in to Steam in the window that just opened.'
    Stop-App 'steam', 'steamwebhelper'

    $setup = "$Temp\MillenniumInstaller.exe"
    Invoke-WebRequest $MillenniumUrl -OutFile $setup -UseBasicParsing
    if ((Get-AuthenticodeSignature $setup).Status -ne 'Valid') { throw 'The Millennium installer is not signed correctly, so it was not run' }
    Start-Process $setup -Wait
    Start-Process $steam
    Ask 'Install the Millennium theme:',
        '1. Steam menu > Millennium > Themes > Install a theme',
        "2. Enter theme ID: $MillenniumTheme",
        '3. Enable Material-Theme'
}

function Install-Spotify {
    Install-App 'Spotify.Spotify'
    Install-App 'Spicetify.Spicetify'
    Start-Process 'spotify:'    # first launch creates Spotify's files
    Ask 'Log in to Spotify in the window that just opened.'
    Stop-App 'Spotify'

    $source = Join-Path $Repo 'optional\home\.config\spicetify'
    $target = Join-Path $env:APPDATA 'spicetify'
    Copy-Config "$source\Themes" "$target\Themes"
    Copy-Config "$source\Extensions" "$target\Extensions"
    Write-Theme "$Themes\spicetify\color.ini" "$target\Themes\text\color.ini"
    # the font the text theme uses; one file holds every weight
    Add-Font 'JetBrainsMono' "$GoogleFonts/jetbrainsmono/JetBrainsMono%5Bwght%5D.ttf"
    Add-Font 'JetBrainsMono-Italic' "$GoogleFonts/jetbrainsmono/JetBrainsMono-Italic%5Bwght%5D.ttf"
    spicetify config current_theme text color_scheme matugen extensions flatBackgrounds.js
    if ($LASTEXITCODE -ne 0) { throw 'Spicetify could not be set up' }
    spicetify backup apply -n
    if ($LASTEXITCODE -ne 0) { throw 'Spicetify could not theme Spotify' }
}

function Install-Tone3000 {
    $release = Invoke-RestMethod 'https://api.github.com/repos/tone-3000/tone3000-plugin/releases/latest' -UseBasicParsing
    $asset = $release.assets | Where-Object { $_.name -like '*windows-x64.exe' } | Select-Object -First 1
    if (-not $asset) { throw 'TONE3000 download not found' }
    $setup = Join-Path $Temp $asset.name
    Invoke-WebRequest $asset.browser_download_url -OutFile $setup -UseBasicParsing
    $process = Start-Process $setup -Wait -PassThru
    if ($process.ExitCode -ne 0) { throw 'The TONE3000 installer did not finish' }
}

$Steps = @(
    @{ Name = 'Base packages (fastfetch, btop, micro)'; On = $true; Run = {
        Install-App 'Fastfetch-cli.Fastfetch'; Install-App 'aristocratos.btop4win'; Install-App 'zyedidia.micro' } }
    @{ Name = 'Iosevka Nerd Font';   On = $true;  Run = { Install-Font } }
    @{ Name = 'Configs';             On = $true;  Run = { Install-Configs } }
    @{ Name = 'Vesktop';             On = $false; Run = { Install-Vesktop } }
    @{ Name = 'Zen Browser';         On = $false; Run = { Install-App 'Zen-Team.Zen-Browser' } }
    @{ Name = 'Steam & Millennium';  On = $false; Run = { Install-Steam } }
    @{ Name = 'Spotify & Spicetify'; On = $false; Run = { Install-Spotify } }
    @{ Name = 'Obsidian';            On = $false; Run = { Install-App 'Obsidian.Obsidian' } }
    @{ Name = 'Blender';             On = $false; Run = { Install-App 'BlenderFoundation.Blender' } }
    @{ Name = 'Claude Desktop';      On = $false; Run = { Install-App 'Anthropic.Claude' } }
    @{ Name = 'Roblox';              On = $false; Run = { Install-App 'Roblox.Roblox' } }
    @{ Name = 'Upscayl';             On = $false; Run = { Install-App 'Upscayl.Upscayl' } }
    @{ Name = 'TONE3000';            On = $false; Run = { Install-Tone3000 } }
)

# --- Menu -------------------------------------------------------------------
# Lets you tick entries of $Steps. Returns $false if cancelled.
function Show-Menu {
    $row = 0
    $Steps | ForEach-Object { Write-Host '' }   # make room first, so the redraw can't scroll
    Write-Host ''
    Write-Host 'space toggle | up/down navigate | enter submit | a select all | esc cancel' -ForegroundColor DarkGray
    $top = [Console]::CursorTop - $Steps.Count - 2
    while ($true) {
        [Console]::SetCursorPosition(0, [Math]::Max(0, $top))
        for ($i = 0; $i -lt $Steps.Count; $i++) {
            $arrow = if ($i -eq $row) { '> ' } else { '  ' }
            $tick = if ($Steps[$i].On) { '[x] ' } else { '[ ] ' }
            Write-Host "$arrow$tick" -ForegroundColor DarkYellow -NoNewline
            Write-Host $Steps[$i].Name -ForegroundColor White
        }
        $key = [Console]::ReadKey($true).Key
        if ($key -eq 'UpArrow') { $row = ($row + $Steps.Count - 1) % $Steps.Count }
        elseif ($key -eq 'DownArrow') { $row = ($row + 1) % $Steps.Count }
        elseif ($key -in 'Spacebar', 'X') { $Steps[$row].On = -not $Steps[$row].On }
        elseif ($key -eq 'A') {
            $all = @($Steps | Where-Object { -not $_.On }).Count -gt 0
            $Steps | ForEach-Object { $_.On = $all }
        }
        elseif ($key -in 'Enter', 'Escape') {
            [Console]::SetCursorPosition(0, [Math]::Max(0, $top) + $Steps.Count + 2)
            return ($key -eq 'Enter')
        }
    }
}

# --- Main -------------------------------------------------------------------
$user = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if ($user.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Open a normal PowerShell window, not an administrator one: Spotify and Spicetify don't work as administrator." -ForegroundColor Red
    return
}
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Host 'winget is missing. Install "App Installer" from the Microsoft Store, then run this again.' -ForegroundColor Red
    return
}

try {
    New-Item -ItemType Directory -Force $Temp | Out-Null
    # use the repo this file is in, or download it when run with "irm | iex"
    $Repo = if ($PSScriptRoot) { Split-Path $PSScriptRoot } else { '' }
    if (-not $Repo -or -not (Test-Path "$Repo\assets\logo.txt")) {
        Write-Host 'Downloading dotfiles...'
        Invoke-WebRequest $RepoZip -OutFile "$Temp\dotfiles.zip" -UseBasicParsing
        Expand-Archive "$Temp\dotfiles.zip" $Temp -Force
        $Repo = Join-Path $Temp 'dotfiles-main'
    }
    $Themes = Join-Path $Repo 'optional\home\.config\serpantinum\matugen\apps'

    [Console]::OutputEncoding = [Text.Encoding]::UTF8
    Clear-Host
    Write-Host ([IO.File]::ReadAllText("$Repo\assets\logo.txt")) -ForegroundColor DarkYellow
    if (-not (Show-Menu)) { Write-Host 'Cancelled.'; return }
    $chosen = @($Steps | Where-Object { $_.On })
    if (-not $chosen) { Write-Host 'Nothing selected.'; return }

    $results = @()
    foreach ($step in $chosen) {
        Heading $step.Name
        try { & $step.Run; $results += "[ok]     $($step.Name)" }
        catch { Write-Host $_ -ForegroundColor Red; $results += "[failed] $($step.Name)" }
    }
    Write-Host ''
    $results | ForEach-Object { Write-Host $_ }
}
finally { Remove-Item $Temp -Recurse -Force -ErrorAction SilentlyContinue }
}
