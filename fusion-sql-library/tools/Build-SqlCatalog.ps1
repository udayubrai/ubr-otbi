<#
.SYNOPSIS
  Builds a searchable catalog of every .sql file in the library.

.DESCRIPTION
  Scans <Root>\sql recursively (skips _archive), reads the metadata header if present,
  and extracts Fusion table names and bind variables from the SQL itself.
  Writes to <Root>\catalog:
    catalog.json     one record per query (for Claude / tools)
    CATALOG.md       human-readable index grouped by module folder
    TABLE_INDEX.md   table -> queries that use it
    DUPLICATES.md    queries whose SQL is identical after removing comments/whitespace/case
  Works in Windows PowerShell 5.1 and PowerShell 7 (local and GitHub Actions).

.EXAMPLE
  .\tools\Build-SqlCatalog.ps1 -Root .
.EXAMPLE
  # Scan any folder read-only, write the catalog elsewhere, include editor backups / extensionless SQL
  .\tools\Build-SqlCatalog.ps1 -SqlDir "D:\All SQL queries" -OutDir .\catalog-legacy -IncludeNoExtension
#>
param(
  [string]$Root = (Split-Path -Parent $PSScriptRoot),
  [string]$SqlDir,
  [string]$OutDir,
  [switch]$IncludeNoExtension
)

$ErrorActionPreference = 'Stop'
$Root = (Resolve-Path $Root).Path.TrimEnd('\', '/')
if ($SqlDir) { $sqlDir = (Resolve-Path -LiteralPath $SqlDir).Path.TrimEnd('\', '/') } else { $sqlDir = Join-Path $Root 'sql' }
if ($OutDir) { $outDir = $OutDir } else { $outDir = Join-Path $Root 'catalog' }
if (-not (Test-Path -LiteralPath $outDir)) { New-Item -ItemType Directory -Path $outDir | Out-Null }
$outDir = (Resolve-Path -LiteralPath $outDir).Path

function Get-Link([string]$full) {
  # Relative link when the file sits under the repo root, otherwise an absolute file path
  if ($full.StartsWith($Root + [IO.Path]::DirectorySeparatorChar)) {
    return '../' + ($full.Substring($Root.Length + 1) -replace '\\', '/')
  }
  return '<' + ($full -replace '\\', '/') + '>'
}

function Get-ModuleGuess($tables) {
  $map = [ordered]@{ 'AP' = '^(AP|IBY)_'; 'AR' = '^(AR|RA|IEX)_'; 'GL' = '^GL_'; 'CE' = '^CE_'; 'XLA' = '^XLA_'; 'SUPPLIER' = '^POZ_'; 'CUSTOMER' = '^HZ_'; 'PO' = '^(PO|RCV|POR)_'; 'SCM' = '^(EGP|EGO|MSC|MTL|INV|DOO|WSH|CST)_'; 'CUSTOM' = '^XXC?_'; 'HCM' = '^(PER|HR|HRC)_'; 'FA' = '^FA_'; 'PROJECTS' = '^(PJF|PJC)_'; 'TAX' = '^ZX_' }
  $best = 'UNKNOWN'; $bestN = 0
  foreach ($k in $map.Keys) {
    $n = @($tables | Where-Object { $_ -match $map[$k] }).Count
    if ($n -gt $bestN) { $best = $k; $bestN = $n }
  }
  return $best
}

# Fusion Financials / common table prefixes to recognise in SQL text
$tablePattern = '\b((?:AP|AR|GL|CE|XLA|HZ|POZ|IBY|FUN|RA|ZX|FND|PER|XLE|IEX|FA|PO|RCV|EGP|MTL|INV|DOO|WSH|CST|PJF|PJC|PJB|HR|HRC|JE|JG|JL|EGO|MSC|EXM|OKC|PON|POR|CMR|VRM|ESS|BNE|HWM|PAY|ZMM|ZSA|XX|XXC)_[A-Z0-9_$#]+)\b'
$bindPattern  = '(?<![:\w]):([A-Za-z][A-Za-z0-9_]*)'
$headerKeys   = @('REPORT','MODULE','TABLES','PARAMS','VERSION','STATUS','OWNER','TAGS','USED-IN','AI-USE')

function Get-NormalizedHash([string]$text) {
  $t = [regex]::Replace($text, '/\*[\s\S]*?\*/', ' ')
  $t = [regex]::Replace($t, '--[^\r\n]*', ' ')
  $t = [regex]::Replace($t, '\s+', ' ').Trim().ToUpperInvariant()
  $sha = [System.Security.Cryptography.SHA256]::Create()
  $bytes = $sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($t))
  return ([System.BitConverter]::ToString($bytes) -replace '-', '').Substring(0, 16)
}

$records = New-Object System.Collections.Generic.List[object]
$files = Get-ChildItem -LiteralPath $sqlDir -Recurse -File | Where-Object {
  $_.FullName -notmatch '[\\/]_archive[\\/]' -and (
    $_.Extension -eq '.sql' -or $_.Extension -like '.sql@*' -or ($IncludeNoExtension -and $_.Extension -eq '')
  )
}
$i = 0
foreach ($f in $files) {
  $i++
  if ($i % 250 -eq 0) { Write-Progress -Activity 'Cataloguing SQL' -Status "$i / $(@($files).Count)" -PercentComplete (100 * $i / @($files).Count) }
  $text = Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8
  if ($null -eq $text) { $text = '' }
  # Extensionless files must actually look like SQL
  if ($f.Extension -eq '' -and $text -notmatch '(?i)\bselect\b[\s\S]+\bfrom\b') { continue }

  $meta = @{}
  foreach ($k in $headerKeys) {
    $m = [regex]::Match($text, "(?m)^--\s*$([regex]::Escape($k))\s*:\s*(.+)$")
    if ($m.Success) { $meta[$k] = $m.Groups[1].Value.Trim() }
  }

  # SQL without comments for extraction
  $code = [regex]::Replace($text, '/\*[\s\S]*?\*/', ' ')
  $code = [regex]::Replace($code, '--[^\r\n]*', ' ')

  # Tables = first token of each item in FROM lists, plus ANSI JOIN targets, filtered to Fusion prefixes
  $upper = $code.ToUpperInvariant()
  $cands = @()
  foreach ($fm in [regex]::Matches($upper, '\bFROM\s+([\s\S]+?)(?=\bWHERE\b|\bGROUP\s+BY\b|\bORDER\s+BY\b|\bUNION\b|\bCONNECT\b|\)|;|$)')) {
    foreach ($item in ($fm.Groups[1].Value -split ',')) {
      $tok = ($item.Trim() -split '\s+')[0]
      if ($tok) { $cands += ($tok -replace '^[A-Z0-9_$#]+\.', '') }
    }
  }
  foreach ($jm in [regex]::Matches($upper, '\bJOIN\s+([A-Z0-9_$#.]+)')) { $cands += ($jm.Groups[1].Value -replace '^[A-Z0-9_$#]+\.', '') }
  $tables = $cands | Where-Object { $_ -match "^$tablePattern$" } | Sort-Object -Unique
  $binds  = [regex]::Matches($code, $bindPattern) | ForEach-Object { $_.Groups[1].Value.ToUpperInvariant() } | Sort-Object -Unique

  $rel = $f.FullName.Substring($sqlDir.Length).TrimStart('\','/') -replace '\\','/'
  $parts = $rel -split '/'
  if ($parts.Count -gt 1) { $folder = $parts[0] } else { $folder = '(root)' }

  $status = 'UNKNOWN'
  if ($meta.ContainsKey('STATUS')) { $status = $meta['STATUS'] }
  $name = $f.BaseName
  if ($meta.ContainsKey('REPORT')) { $name = $meta['REPORT'] }

  $issues = @()
  if (-not $meta.ContainsKey('REPORT')) { $issues += 'no header' }
  if ($code -match '(?i)\b(LEFT|RIGHT|FULL)\s+(OUTER\s+)?JOIN\b') { $issues += 'ANSI outer join' }
  if (@($tables).Count -eq 0) { $issues += 'no Fusion tables recognised' }
  if ($f.Name -match '@\d{4}-\d{2}-\d{2}_\d{6}') { $issues += 'editor backup copy' }

  $records.Add([pscustomobject]@{
    file    = $rel
    link    = Get-Link $f.FullName
    folder  = $folder
    name    = $name
    modified = $f.LastWriteTime.ToString('yyyy-MM-dd')
    module  = $(if ($meta.ContainsKey('MODULE')) { $meta['MODULE'] } else { Get-ModuleGuess $tables })
    status  = $status
    owner   = $(if ($meta.ContainsKey('OWNER')) { $meta['OWNER'] } else { '' })
    tags    = $(if ($meta.ContainsKey('TAGS')) { $meta['TAGS'] } else { '' })
    tables  = @($tables)
    binds   = @($binds)
    lines   = ($text -split "`n").Count
    hash    = Get-NormalizedHash $text
    issues  = @($issues)
  })
}
Write-Progress -Activity 'Cataloguing SQL' -Completed

# catalog.json
$records | ConvertTo-Json -Depth 5 | Out-File -FilePath (Join-Path $outDir 'catalog.json') -Encoding utf8

# CATALOG.md
$md = New-Object System.Collections.Generic.List[string]
$md.Add('# SQL Catalog')
$md.Add('')
$md.Add("Generated $(Get-Date -Format 'yyyy-MM-dd HH:mm') - $($records.Count) queries. Do not edit by hand.")
foreach ($g in ($records | Group-Object folder | Sort-Object Name)) {
  $md.Add('')
  $md.Add("## $($g.Name) ($($g.Count))")
  $md.Add('')
  $md.Add('| Query | Module | Modified | Tables | Binds | Issues |')
  $md.Add('|---|---|---|---|---|---|')
  foreach ($r in ($g.Group | Sort-Object name)) {
    $md.Add("| [$($r.name -replace '\|','/')]($($r.link)) | $($r.module) | $($r.modified) | $($r.tables -join ', ') | $($r.binds -join ', ') | $($r.issues -join '; ') |")
  }
}
$md | Out-File -FilePath (Join-Path $outDir 'CATALOG.md') -Encoding utf8

# TABLE_INDEX.md
$idx = New-Object System.Collections.Generic.List[string]
$idx.Add('# Table -> Queries Index')
$idx.Add('')
$pairs = foreach ($r in $records) { foreach ($t in $r.tables) { [pscustomobject]@{ table = $t; link = $r.link; name = $r.name } } }
foreach ($g in ($pairs | Group-Object table | Sort-Object Count -Descending)) {
  $idx.Add("## $($g.Name) ($($g.Count))")
  foreach ($p in $g.Group) { $idx.Add("- [$($p.name)]($($p.link))") }
  $idx.Add('')
}
$idx | Out-File -FilePath (Join-Path $outDir 'TABLE_INDEX.md') -Encoding utf8

# DUPLICATES.md
$dup = New-Object System.Collections.Generic.List[string]
$dup.Add('# Duplicate Queries (identical SQL after normalisation)')
$dup.Add('')
$groups = $records | Group-Object hash | Where-Object { $_.Count -gt 1 }
if (-not $groups) { $dup.Add('No duplicates found.') }
foreach ($g in $groups) {
  $dup.Add("## Hash $($g.Name) - $($g.Count) copies")
  foreach ($r in $g.Group) { $dup.Add("- $($r.file)") }
  $dup.Add('')
}
$dup | Out-File -FilePath (Join-Path $outDir 'DUPLICATES.md') -Encoding utf8

$noHeader = @($records | Where-Object { $_.issues -contains 'no header' }).Count
$ansi     = @($records | Where-Object { $_.issues -contains 'ANSI outer join' }).Count
Write-Output "Catalogued $($records.Count) queries -> $outDir"
Write-Output "Duplicate groups: $(@($groups).Count) | Missing header: $noHeader | ANSI outer joins: $ansi"
