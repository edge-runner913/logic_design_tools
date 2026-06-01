# Load the Visual Basic assembly to access Windows Recycle Bin features
Add-Type -AssemblyName Microsoft.VisualBasic

# 1. Terminate Vivado
Write-Host "Terminating vivado.exe..." -ForegroundColor Yellow
Stop-Process -Name "vivado" -Force -ErrorAction SilentlyContinue

# Give the OS a 2-second breathing room to release any locked files
Start-Sleep -Seconds 2

# 2. Locate the target directories in the current folder
$targetFolders = Get-ChildItem -Path ".\*Xil", ".\*.sim", ".\*.runs" -Directory -ErrorAction SilentlyContinue

if ($targetFolders.Count -eq 0) {
    Write-Host "No .Xil, .sim, or .run folders found to clean up." -ForegroundColor Green
}

# 3. Move each found directory to the Recycle Bin
foreach ($folder in $targetFolders) {
    Write-Host "Moving to Recycle Bin: $($folder.Name)" -ForegroundColor Cyan
    
    # Use the Visual Basic FileSystem class to send to the Recycle Bin
    [Microsoft.VisualBasic.FileIO.FileSystem]::DeleteDirectory(
        $folder.FullName,
        'OnlyErrorDialogs',
        'SendToRecycleBin'
    )
}

Write-Host "Cleanup finished!" -ForegroundColor Green
Invoke-Item  ".\*.xdc"