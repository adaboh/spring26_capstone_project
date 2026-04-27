# ============================================
# Create MappedDrive Folder on Desktop
# Method 2 - All Existing User Profiles
# ============================================

# ---- Create Log Directory First ----
if (-not (Test-Path "C:\Windows\Logs")) {
    New-Item -ItemType Directory -Path "C:\Windows\Logs" -Force | Out-Null
}

# ---- Logging Function ----
function Write-Log {
    param(
        [string]$Message,
        [string]$Level = "INFO"
    )
    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $Entry = "[$Timestamp] [$Level] $Message"
    Write-Host $Entry
    Add-Content -Path "C:\Windows\Logs\MappedDrive-Deploy.log" -Value $Entry
}

# ---- Configuration ----
$FolderName = "MappedDrive"

# ---- Start Logging ----
Write-Log "=== MappedDrive Folder Deployment Started ==="
Write-Log "Running as: $env:USERNAME on $env:COMPUTERNAME"
Write-Log "Folder to create: $FolderName"

# ============================================
# Method 2 - All Existing User Profiles
# ============================================
try {
    # Get all user profile folders excluding system accounts
    $UserProfiles = Get-ChildItem "C:\Users" -Directory -ErrorAction Stop | 
        Where-Object {
            $_.Name -notin @(
                "Public",
                "Default",
                "Default User",
                "All Users",
                "Administrator"
            )
        }

    # Check if any profiles were found
    if ($UserProfiles.Count -eq 0) {
        Write-Log "No user profiles found in C:\Users" "WARN"
    } else {
        Write-Log "Found $($UserProfiles.Count) user profile(s) to process"
    }

    foreach ($Profile in $UserProfiles) {

        Write-Log "Processing profile: $($Profile.Name)"

        # Build desktop path
        $DesktopPath = Join-Path $Profile.FullName "Desktop"

        # Check desktop path is not empty
        if ([string]::IsNullOrEmpty($DesktopPath)) {
            Write-Log "Desktop path is empty for: $($Profile.Name)" "WARN"
            continue
        }

        # Check desktop folder exists
        if (-not (Test-Path $DesktopPath)) {
            Write-Log "Desktop folder not found for: $($Profile.Name) at $DesktopPath" "WARN"
            continue
        }

        # Build target folder path
        $TargetPath = Join-Path $DesktopPath $FolderName

        # Check target path is not empty
        if ([string]::IsNullOrEmpty($TargetPath)) {
            Write-Log "Target path is empty for: $($Profile.Name)" "WARN"
            continue
        }

        # Create folder if it doesn't exist
        if (-not (Test-Path $TargetPath)) {
            try {
                New-Item -ItemType Directory -Path $TargetPath -Force -ErrorAction Stop | Out-Null
                Write-Log "Created: $TargetPath" "SUCCESS"
            } catch {
                Write-Log "Failed to create $TargetPath - $($_.Exception.Message)" "ERROR"
            }
        } else {
            Write-Log "Already exists: $TargetPath" "INFO"
        }

        # Verify folder was actually created
        if (Test-Path $TargetPath) {
            Write-Log "VERIFIED: $TargetPath confirmed on disk" "SUCCESS"
        } else {
            Write-Log "VERIFICATION FAILED: $TargetPath not found after creation" "ERROR"
        }
    }

} catch {
    Write-Log "Critical error accessing C:\Users - $($_.Exception.Message)" "ERROR"
}

# ============================================
# Final Summary
# ============================================
Write-Log "=== Deployment Summary ==="

# Count results from log
$LogContent = Get-Content "C:\Windows\Logs\MappedDrive-Deploy.log" -ErrorAction SilentlyContinue
$SuccessCount = ($LogContent | Select-String "\[SUCCESS\]").Count
$ErrorCount   = ($LogContent | Select-String "\[ERROR\]").Count
$WarnCount    = ($LogContent | Select-String "\[WARN\]").Count

Write-Log "Success: $SuccessCount | Errors: $ErrorCount | Warnings: $WarnCount"
Write-Log "Log saved to: C:\Windows\Logs\MappedDrive-Deploy.log"
Write-Log "=== Deployment Complete ==="