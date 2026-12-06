# One-shot installer for the Amrita report demo.
# Installs Git and Typst when missing, clones the template, compiles it and opens it.
# Pass -Course to build the 23CSE472 course-project demo instead.

param([switch]$Course)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$RepoUrl = if ($env:REPO_URL) { $env:REPO_URL } else { "https://github.com/nithitsuki/amrita-project-report-formats.git" }
$Dest = if ($env:REPO_DIR) { $env:REPO_DIR } else { Join-Path $HOME "amrita-report-demo" }

function Write-Step($Message) {
    Write-Host ""
    Write-Host $Message
}

function Write-Warn($Message) {
    Write-Host ""
    Write-Host $Message -ForegroundColor Yellow
}

# ---------------------------------------------------------------------------
# Git
# ---------------------------------------------------------------------------
function Find-Git {
    $cmd = Get-Command git -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }

    $candidates = @(
        (Join-Path $env:ProgramFiles "Git\cmd\git.exe"),
        (Join-Path $env:LOCALAPPDATA "Programs\Git\cmd\git.exe")
    )
    foreach ($candidate in $candidates) {
        if (Test-Path $candidate) { return $candidate }
    }
    return $null
}

function Install-Git {
    Write-Step "Git was not found. Trying to install it..."
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        try {
            winget install --id Git.Git -e --silent --accept-package-agreements --accept-source-agreements | Out-Null
        } catch { }
        $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User")
    }
    return Find-Git
}

# ---------------------------------------------------------------------------
# Typst
# ---------------------------------------------------------------------------
function Find-Typst {
    $cmd = Get-Command typst -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }

    $candidates = @(
        (Join-Path $env:LOCALAPPDATA "Microsoft\WinGet\Links\typst.exe"),
        (Join-Path $env:LOCALAPPDATA "Typst\typst.exe"),
        (Join-Path $env:USERPROFILE ".local\bin\typst.exe")
    )
    foreach ($candidate in $candidates) {
        if (Test-Path $candidate) { return $candidate }
    }
    return $null
}

function Install-Typst {
    Write-Step "Typst was not found. Trying to install it..."
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        try {
            winget install --id Typst.Typst -e --silent --accept-package-agreements --accept-source-agreements | Out-Null
        } catch { }
        $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User")
        $found = Find-Typst
        if ($found) { return $found }
    }

    try {
        $asset = "typst-x86_64-pc-windows-msvc.zip"
        $url = "https://github.com/typst/typst/releases/latest/download/$asset"
        $zip = Join-Path $env:TEMP "typst.zip"
        $dest = Join-Path $env:LOCALAPPDATA "Typst"
        Write-Step "Downloading $url"
        Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
        New-Item -ItemType Directory -Force -Path $dest | Out-Null
        Expand-Archive -Path $zip -DestinationPath $dest -Force
        $exe = Get-ChildItem -Path $dest -Recurse -Filter typst.exe | Select-Object -First 1
        if ($exe) {
            $env:Path = "$($exe.DirectoryName);$env:Path"
            return $exe.FullName
        }
    } catch { }

    return $null
}

# ---------------------------------------------------------------------------
# Repository
# ---------------------------------------------------------------------------
function Get-Repo {
    $git = Find-Git
    if ($git) {
        if (Test-Path (Join-Path $Dest ".git")) {
            Write-Step "Updating $Dest..."
            & $git -C $Dest pull --ff-only | Out-Null
            return $true
        }
        if (Test-Path (Join-Path $Dest "typst\report-template.typ")) {
            return $true
        }
        Write-Step "Cloning $RepoUrl..."
        & $git clone --depth 1 $RepoUrl $Dest | Out-Null
        if ($LASTEXITCODE -eq 0) { return $true }
    }

    Write-Warn "Git is unavailable or cloning failed. Downloading the repository archive instead."
    $archive = ($RepoUrl -replace '\.git$', '') + "/archive/refs/heads/main.zip"
    $zip = Join-Path $env:TEMP "amrita-report.zip"
    $tmp = Join-Path $env:TEMP ("amrita-report-" + [Guid]::NewGuid().ToString("N"))
    try {
        Invoke-WebRequest -Uri $archive -OutFile $zip -UseBasicParsing
        Expand-Archive -Path $zip -DestinationPath $tmp -Force
        $src = Get-ChildItem $tmp -Directory | Select-Object -First 1
        if (-not $src) { return $false }
        New-Item -ItemType Directory -Force -Path $Dest | Out-Null
        Copy-Item (Join-Path $src.FullName "*") $Dest -Recurse -Force
        return $true
    } catch {
        return $false
    } finally {
        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

# ---------------------------------------------------------------------------
# Run
# ---------------------------------------------------------------------------
if (-not (Find-Git)) {
    Install-Git | Out-Null
}

if (-not (Get-Repo)) {
    Write-Warn "Could not download the template."
    Write-Warn "Check your network connection and that the repository is public:"
    Write-Warn "  $RepoUrl"
    exit 1
}

if (-not (Test-Path (Join-Path $Dest "typst\report-template.typ")) -or -not (Test-Path (Join-Path $Dest "typst\course-report.typ"))) {
    Write-Warn "The template files are missing from $Dest."
    exit 1
}

if ($Course) {
    $Demo = Join-Path $Dest "demo-course"
    $Template = Join-Path $Dest "typst\course-report.typ"
    $LogoName = "amrita_logo_full.png"
} else {
    $Demo = Join-Path $Dest "demo"
    $Template = Join-Path $Dest "typst\report-template.typ"
    $LogoName = "amrita_logo.png"
}

New-Item -ItemType Directory -Force -Path $Demo | Out-Null
if (-not (Test-Path (Join-Path $Demo "report.typ"))) {
    Copy-Item $Template (Join-Path $Demo "report.typ")
}
if (-not (Test-Path (Join-Path $Demo $LogoName))) {
    Copy-Item (Join-Path $Dest "typst\$LogoName") (Join-Path $Demo $LogoName)
}
Write-Step "Demo folder: $Demo"

$typst = Find-Typst
if (-not $typst) {
    $typst = Install-Typst
}
if (-not $typst) {
    Write-Warn "Typst is not installed, and automatic installation did not work."
    Write-Warn "Install it manually from https://github.com/typst/typst#installation"
    Write-Warn "Then run: powershell -ExecutionPolicy Bypass -File `"$Dest\scripts\bootstrap.ps1`""
    try { Invoke-Item $Demo } catch { }
    exit 1
}
Write-Step "Using Typst: $typst"

Write-Step "Compiling report.typ..."
& $typst compile (Join-Path $Demo "report.typ") (Join-Path $Demo "report.pdf")
if ($LASTEXITCODE -ne 0) {
    Write-Warn "Typst is installed, but the demo failed to compile."
    Write-Warn "Run it manually: cd `"$Demo`" ; `"$typst`" compile report.typ"
    try { Invoke-Item $Demo } catch { }
    exit 1
}

Write-Step "PDF: $(Join-Path $Demo 'report.pdf')"
Write-Step "Edit: $(Join-Path $Demo 'report.typ')"
Write-Step "If the PDF did not open automatically, open it from the demo folder."

try { Invoke-Item $Demo } catch { }
try { Invoke-Item (Join-Path $Demo "report.pdf") } catch { }
