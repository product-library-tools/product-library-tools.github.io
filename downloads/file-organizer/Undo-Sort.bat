@echo off
title Undo Sort
set "TARGET=%~dp0"
set "SELF=%~nx0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$f=[IO.File]::ReadAllText('%~f0'); $i=$f.IndexOf('#PS_START'+'#'); Invoke-Expression $f.Substring($i)"
echo.
pause
exit /b
#PS_START#
# ---------------------------------------------------------------
#  Undo Sort
#  Place this file in the folder where the sort was run by
#  mistake (for example, Desktop). It will move the files out
#  of the category folders and back to the parent folder.
# ---------------------------------------------------------------

$Path = $env:TARGET.TrimEnd('\')
$folders = 'Images','Videos','Audio','Documents','Archives','Installers','Android','Code','Fonts','Others'

Write-Host ''
Write-Host "Folder: $Path" -ForegroundColor Cyan
Write-Host ''

$found = @()
foreach ($name in $folders) {
    $dir = Join-Path $Path $name
    if (Test-Path -LiteralPath $dir -PathType Container) {
        $count = @(Get-ChildItem -LiteralPath $dir -File -Force -ErrorAction SilentlyContinue).Count
        $found += [pscustomobject]@{ Name = $name; Dir = $dir; Count = $count }
    }
}

if ($found.Count -eq 0) {
    Write-Host 'No category folders found. This may not be the right folder.' -ForegroundColor Yellow
} else {
    Write-Host 'Folders found:' -ForegroundColor White
    foreach ($f in $found) { Write-Host ("  {0,-12} {1} files" -f $f.Name, $f.Count) }
    Write-Host ''
    Write-Host 'NOTE: If any of these folders was already yours before the sort, press N for it.' -ForegroundColor Yellow
    Write-Host ''

    $total = 0
    foreach ($f in $found) {
        $ans = Read-Host ("Move {0} ({1} files) back out? (Y/N)" -f $f.Name, $f.Count)
        if ($ans -notmatch '^[Yy]') { Write-Host '  Skipped.' -ForegroundColor DarkGray; continue }

        foreach ($file in @(Get-ChildItem -LiteralPath $f.Dir -File -Force -ErrorAction SilentlyContinue)) {
            $base = [IO.Path]::GetFileNameWithoutExtension($file.Name)
            $ext  = [IO.Path]::GetExtension($file.Name)
            $dest = Join-Path $Path $file.Name
            $n = 1
            while (Test-Path -LiteralPath $dest) {
                $dest = Join-Path $Path "$base ($n)$ext"
                $n++
            }
            try {
                Move-Item -LiteralPath $file.FullName -Destination $dest -Force -ErrorAction Stop
                $total++
            } catch {
                Write-Host "  Skipped (in use): $($file.Name)" -ForegroundColor DarkYellow
            }
        }

        # Remove the folder if it is now empty
        $left = @(Get-ChildItem -LiteralPath $f.Dir -Force -ErrorAction SilentlyContinue).Count
        if ($left -eq 0) { Remove-Item -LiteralPath $f.Dir -Force -ErrorAction SilentlyContinue }
        else { Write-Host "  Some items remain in $($f.Name), so the folder was kept." -ForegroundColor DarkGray }
    }

    Write-Host ''
    Write-Host "Done! $total files moved back." -ForegroundColor Green
}
