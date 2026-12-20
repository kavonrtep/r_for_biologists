# Set up the SSH connection to the course server on Windows.
#
# In a Positron terminal, go to the extracted key folder and run:
#   powershell -ExecutionPolicy Bypass -File .\setup-ssh.ps1
# or give the folder as an argument:
#   powershell -ExecutionPolicy Bypass -File H:\r-course\setup-ssh.ps1 H:\r-course
#
# It copies the private key to %USERPROFILE%\.ssh, restricts its permissions so that
# OpenSSH accepts it, records the server's host key, and adds a "r-course" entry to
# %USERPROFILE%\.ssh\config. Running it again replaces the earlier entry.
param([string]$Bundle = $PSScriptRoot)

$ErrorActionPreference = 'Stop'
$conn = Join-Path $Bundle 'connection.txt'
if (-not (Test-Path $conn)) { throw "Cannot find connection.txt in $Bundle" }

$values = @{}
foreach ($line in Get-Content $conn) {
  if ($line -match '^\s*([a-z]+)=(.*)$') { $values[$Matches[1]] = $Matches[2].Trim() }
}
foreach ($k in 'alias', 'host', 'port', 'user') {
  if (-not $values[$k]) { throw "connection.txt has no value for $k" }
}
$alias = $values['alias']

# Files must be UTF-8 without a byte-order mark, or OpenSSH misreads the first line.
$utf8 = New-Object System.Text.UTF8Encoding $false
function Write-Text($path, $text) { [System.IO.File]::WriteAllText($path, $text, $utf8) }

$sshDir = Join-Path $env:USERPROFILE '.ssh'
New-Item -ItemType Directory -Force -Path $sshDir | Out-Null
$key = Join-Path $sshDir "$alias-key"
$known = Join-Path $sshDir 'known_hosts'
$config = Join-Path $sshDir 'config'

# Copy the key, then give only the current user access. OpenSSH refuses keys that
# other accounts can read ("UNPROTECTED PRIVATE KEY FILE").
if (Test-Path $key) { icacls $key /reset | Out-Null }
Copy-Item -Force (Join-Path $Bundle "$alias-key") $key
Copy-Item -Force (Join-Path $Bundle "$alias-key.pub") "$key.pub"
$me = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
icacls $key /inheritance:r /grant:r "${me}:F" | Out-Null
if ($LASTEXITCODE -ne 0) { throw "Could not restrict the permissions of $key" }

# Host key of the server.
$existing = @()
if (Test-Path $known) { $existing = @(Get-Content $known) }
$add = @(Get-Content (Join-Path $Bundle 'known_hosts') | Where-Object { $_.Trim() -and ($existing -notcontains $_.Trim()) })
if ($add.Count -gt 0) {
  $lines = @($existing) + $add | ForEach-Object { $_.TrimEnd() }
  Write-Text $known (($lines -join "`n") + "`n")
}

# Replace an earlier block written by this script and put the new one first:
# ssh uses the first value it finds for each option.
$begin = "# >>> $alias (added by setup-ssh) >>>"
$end = "# <<< $alias <<<"
$old = @()
if (Test-Path $config) {
  $skip = $false
  foreach ($line in Get-Content $config) {
    if ($line -eq $begin) { $skip = $true }
    if (-not $skip) { $old += $line }
    if ($line -eq $end) { $skip = $false }
  }
}
$block = @(
  $begin,
  "Host $alias",
  "    HostName $($values['host'])",
  "    Port $($values['port'])",
  "    User $($values['user'])",
  "    IdentityFile ~/.ssh/$alias-key",
  "    IdentitiesOnly yes",
  "    ServerAliveInterval 60",
  $end
)
# Drop blank lines left at the top by an earlier run.
while ($old.Count -gt 0 -and -not $old[0].Trim()) { $old = @($old | Select-Object -Skip 1) }
if ($old.Count -gt 0) { $block += ''; $block += $old }
Write-Text $config (($block -join "`n") + "`n")

# Positron: do not ask whether to trust each folder. Without trust, a folder opens in
# restricted mode and R does not start, which students otherwise meet on every project.
$pset = Join-Path $env:APPDATA 'Positron\User\settings.json'
$trust = '"security.workspace.trust.enabled": false'
if (-not (Test-Path $pset) -or -not "$(Get-Content -Raw $pset)".Trim()) {
  New-Item -ItemType Directory -Force -Path (Split-Path $pset) | Out-Null
  Write-Text $pset ("{`n  $trust`n}`n")
} elseif ((Get-Content -Raw $pset) -notmatch '"security\.workspace\.trust\.enabled"') {
  Copy-Item -Force $pset "$pset.bak"
  $text = Get-Content -Raw $pset
  $i = $text.IndexOf('{')
  Write-Text $pset ($text.Substring(0, $i + 1) + "`n  $trust," + $text.Substring($i + 1))
}
Write-Host "Positron will open folders without asking whether to trust them ($pset)."

Write-Host "Done. The key is in $key and the host '$alias' is in $config."
Write-Host "Test the connection in this terminal (type the passphrase when asked):"
Write-Host "    ssh $alias"
Write-Host "Then, in Positron: Command Palette -> 'Remote SSH: Connect to Host' -> $alias"
