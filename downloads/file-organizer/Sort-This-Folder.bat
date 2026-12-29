@echo off
title Sort This Folder
set "TARGET=%~dp0"
set "SELF=%~nx0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$f=[IO.File]::ReadAllText('%~f0'); $i=$f.IndexOf('#PS_START'+'#'); Invoke-Expression $f.Substring($i)"
echo.
pause
exit /b
#PS_START#
# ---------------------------------------------------------------
#  Sort This Folder
#  Place this file in the folder you want to sort. All files in
#  that folder will be sorted into sub-folders by file type.
# ---------------------------------------------------------------

$Path = $env:TARGET.TrimEnd('\')
$self = $env:SELF

# Categories (edit these to suit your needs)
$map = [ordered]@{
    'Images'     = 'jpg','jpeg','png','gif','bmp','webp','svg','ico','heic','tif','tiff','psd','raw','avif'
    'Videos'     = 'mp4','mkv','avi','mov','wmv','flv','webm','m4v','mpeg','mpg'
    'Audio'      = 'mp3','wav','flac','aac','ogg','m4a','wma'
    'Documents'  = 'pdf','doc','docx','txt','rtf','odt','md','epub','ppt','pptx','xls','xlsx','csv'
    'Archives'   = 'zip','rar','7z','tar','gz','bz2','xz','iso'
    'Installers' = 'exe','msi','msix','appx'
    'Android'    = 'apk','aab','jar'
    'Code'       = 'py','js','ts','dart','java','kt','html','css','json','xml','yaml','yml','sh','ps1','sql','ipynb','bat'
    'Fonts'      = 'ttf','otf','woff','woff2'
}

$lookup = @{}
foreach ($cat in $map.Keys) { foreach ($e in $map[$cat]) { $lookup[$e] = $cat } }

# Do not touch incomplete downloads
$skipExt = 'crdownload','part','tmp','download','opdownload','partial'

Write-Host ''
Write-Host "Folder: $Path" -ForegroundColor Cyan
Write-Host ''

# Safety: warn if this looks like a project folder
$projectMarkers = 'pubspec.yaml','package.json','.git','pom.xml','build.gradle','requirements.txt','Cargo.toml','.sln'
$looksLikeProject = $false
foreach ($m in $projectMarkers) {
    if (Test-Path -LiteralPath (Join-Path $Path $m)) { $looksLikeProject = $true }
}
if ($looksLikeProject) {
    Write-Host 'WARNING: This folder looks like a code project.' -ForegroundColor Yellow
    Write-Host 'Sorting may break the project (files will be moved around).' -ForegroundColor Yellow
    Write-Host ''
}

$files = @(Get-ChildItem -LiteralPath $Path -File -ErrorAction SilentlyContinue | Where-Object {
    $_.Name -ne $self -and ($skipExt -notcontains $_.Extension.TrimStart('.').ToLower())
})

if ($files.Count -eq 0) {
    Write-Host 'No files found to sort.' -ForegroundColor Green
} else {
    # Preview
    $plan = $files | Group-Object {
        $x = $_.Extension.TrimStart('.').ToLower()
        if ($lookup.ContainsKey($x)) { $lookup[$x] } else { 'Others' }
    } | Sort-Object Name

    Write-Host "These files will be sorted (total $($files.Count)):" -ForegroundColor White
    foreach ($g in $plan) { Write-Host ("  {0,-12} {1} files" -f $g.Name, $g.Count) }
    Write-Host ''

    $ans = Read-Host 'Sort now? (Y/N)'
    if ($ans -match '^[Yy]') {
        $moved = 0
        foreach ($g in $plan) {
            $destDir = Join-Path $Path $g.Name
            if (-not (Test-Path -LiteralPath $destDir)) { New-Item -ItemType Directory -Path $destDir | Out-Null }

            foreach ($file in $g.Group) {
                $base = [IO.Path]::GetFileNameWithoutExtension($file.Name)
                $ext  = [IO.Path]::GetExtension($file.Name)
                $dest = Join-Path $destDir $file.Name
                $n = 1
                while (Test-Path -LiteralPath $dest) {
                    $dest = Join-Path $destDir "$base ($n)$ext"
                    $n++
                }
                try {
                    Move-Item -LiteralPath $file.FullName -Destination $dest -ErrorAction Stop
                    $moved++
                } catch {
                    Write-Host "  Skipped (in use): $($file.Name)" -ForegroundColor DarkYellow
                }
            }
        }
        Write-Host ''
        Write-Host "Done! $moved files sorted." -ForegroundColor Green
    } else {
        Write-Host 'Cancelled. Nothing was changed.' -ForegroundColor Yellow
    }
}
