# build-fragments.ps1 — объединить отдельные .xcu в два файла конфигурации .oxt
#   TypeDetection-Types.xcu   (oor:package=org.openoffice.TypeDetection, oor:name=Types)
#   TypeDetection-Filter.xcu  (oor:package=org.openoffice.TypeDetection, oor:name=Filter)
#
# ВАЖНО: фрагменты типа xxx_arc.xcu и xxx_arc_ui.xcu содержат <node> с ОДНИМ
# И ТЕМ ЖЕ oor:name (первый — сам фильтр, второй — только UIName). Если просто
# склеить их, в одном <node oor:name="Filters"> окажутся два <node> с одним
# именем — конфигурация не загрузится, и ВСЕ фильтры пропадут.
# Поэтому узлы с одинаковым oor:name СЛИВАЮТСЯ: свойства второго добавляются
# в первый.

$ErrorActionPreference = 'Stop'
$here       = $PSScriptRoot
$typesDir   = Join-Path $here 'fragments\types'
$filtersDir = Join-Path $here 'fragments\filters'
$outTypes   = Join-Path $here 'TypeDetection-Types.xcu'
$outFilters = Join-Path $here 'TypeDetection-Filter.xcu'

function Get-Nodes([string]$file) {
    $text = Get-Content -Raw -Encoding UTF8 $file
    $text = [System.Text.RegularExpressions.Regex]::Replace($text, '<!--.*?-->', '', 'Singleline')
    $matches = [regex]::Matches($text, '<node\b[^>]*>.*?</node>', 'Singleline')
    return $matches | ForEach-Object { $_.Value }
}

function Get-NodeName([string]$node) {
    $m = [regex]::Match($node, 'oor:name="([^"]*)"')
    if ($m.Success) { return $m.Groups[1].Value }
    return ''
}

function Get-NodeInner([string]$node) {
    $open = $node.IndexOf('>')
    $close = $node.LastIndexOf('</node>')
    if ($open -lt 0 -or $close -lt 0) { return '' }
    return $node.Substring($open + 1, $close - $open - 1)
}

# Собрать узлы из каталога, объединяя одинаковые oor:name.
function Collect-Nodes([string]$dir) {
    $order = New-Object System.Collections.ArrayList
    $map = @{}
    Get-ChildItem $dir -Filter *.xcu | Sort-Object Name | ForEach-Object {
        foreach ($node in (Get-Nodes $_.FullName)) {
            $name = Get-NodeName $node
            if (-not $name) { continue }
            if ($map.ContainsKey($name)) {
                # добавить внутренности второго узла в первый
                $inner = Get-NodeInner $node
                $existing = $map[$name]
                $idx = $existing.LastIndexOf('</node>')
                $map[$name] = $existing.Substring(0, $idx) + $inner + '</node>'
            } else {
                $map[$name] = $node
                [void]$order.Add($name)
            }
        }
    }
    $sb = New-Object System.Text.StringBuilder
    foreach ($name in $order) {
        [void]$sb.AppendLine($map[$name])
    }
    return $sb.ToString()
}

$typesHeader = @'
<?xml version="1.0" encoding="UTF-8"?>
<oor:component-data oor:package="org.openoffice.TypeDetection" oor:name="Types"
                    xmlns:oor="http://openoffice.org/2001/registry"
                    xmlns:xs="http://www.w3.org/2001/XMLSchema">
  <node oor:name="Types">
'@
$typesFooter = @'
  </node>
</oor:component-data>
'@

$filtersHeader = @'
<?xml version="1.0" encoding="UTF-8"?>
<oor:component-data oor:package="org.openoffice.TypeDetection" oor:name="Filter"
                    xmlns:oor="http://openoffice.org/2001/registry"
                    xmlns:xs="http://www.w3.org/2001/XMLSchema">
  <node oor:name="Filters">
'@
$filtersFooter = @'
  </node>
</oor:component-data>
'@

$typesBody   = Collect-Nodes $typesDir
$filtersBody = Collect-Nodes $filtersDir

Set-Content -Encoding UTF8 -Path $outTypes   -Value ($typesHeader   + $typesBody   + $typesFooter)
Set-Content -Encoding UTF8 -Path $outFilters -Value ($filtersHeader + $filtersBody + $filtersFooter)

Write-Host "OK: $outTypes"
Write-Host "OK: $outFilters"
