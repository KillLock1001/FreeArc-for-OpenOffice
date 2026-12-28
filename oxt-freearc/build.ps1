# build.ps1 — собрать freearc.oxt из готовой freearc.dll + файлов FreeArc
# Использование:
#   1) собрать freearc.dll (SDK, msvc/gcc) и положить в эту папку
#   2) положить Arc.exe, unarc.exe, facompress.dll, facompress_mt.dll,
#      arc.ini, arc.groups в эту папку
#   3) .\build.ps1

$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$oxt  = Join-Path $here 'freearc.oxt'

# Шаг 1: генерируем TypeDetection-Types.xcu и TypeDetection-Filter.xcu
# из одиночных файлов fragments\types и fragments\filters.
& (Join-Path $here 'build-fragments.ps1')

$required = @(
    'META-INF\manifest.xml',
    'freearc.dll',
    'freearc.component',
    'Arc.exe',
    'unarc.exe',
    'facompress.dll',
    'facompress_mt.dll',
    'arc.ini',
    'arc.groups',
    'TypeDetection-Types.xcu',
    'TypeDetection-Filter.xcu'
)

foreach ($f in $required) {
    if (-not (Test-Path (Join-Path $here $f))) {
        Write-Host "MISSING: $f" -ForegroundColor Red
        exit 1
    }
}

if (Test-Path $oxt) { Remove-Item -Force $oxt }

# Шаг 2: собираем .oxt вручную, исключая служебные файлы.
Add-Type -AssemblyName System.IO.Compression.FileSystem
if (Test-Path $oxt) { Remove-Item -Force $oxt }
$zip = [System.IO.Compression.ZipFile]::Open($oxt, 'Create')
try {
    $exclude = @('build.ps1','build-fragments.ps1','fragments','freearc.oxt','META-INF/manifest-1.xml')
    $root = (Resolve-Path $here).Path
    Get-ChildItem -Recurse -File $here | ForEach-Object {
        $rel = $_.FullName.Substring($root.Length+1).Replace('\','/')
        $skip = $false
        foreach ($x in $exclude) {
            if ($rel -eq $x -or $rel.StartsWith($x + '/')) { $skip = $true; break }
        }
        if ($skip) { return }
        $entry = $zip.CreateEntry($rel, [System.IO.Compression.CompressionLevel]::Optimal)
        $s = $entry.Open()
        $fs = [System.IO.File]::OpenRead($_.FullName)
        $fs.CopyTo($s); $fs.Close(); $s.Close()
    }
} finally { $zip.Dispose() }

Write-Host "OK: $oxt"
Write-Host "Установить: Сервис -> Управление расширениями -> Добавить -> freearc.oxt"





































































