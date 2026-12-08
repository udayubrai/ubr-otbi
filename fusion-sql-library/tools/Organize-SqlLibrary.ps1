<#
.SYNOPSIS
  Re-organises a pile of Oracle Fusion SQL files into a process-based, reusable library.

.DESCRIPTION
  Reads every SQL file under -SourceDir (read-only) and writes COPIES into <LibraryRoot>\library:

    library\
      01_record-to-report\   general-ledger, subledger-accounting, cash-management, fixed-assets, tax
      02_order-to-cash\      receivables, customers, order-management
      03_procure-to-pay\     payables, suppliers, purchasing
      04_plan-make-move\     items, inventory-costing, planning
      05_projects\           projects
      06_people\             hcm
      07_custom-and-unclassified\  custom-tables, otbi-logical-sql, bursting-and-delivery, fragments-and-notes

  Inside each area:
    * Query FAMILIES (2+ files using exactly the same 3+ tables) become a folder
      F###_<topic>\00_master__<source>.sql  +  v01__<source>.sql, v02__...
      The master is the newest (then longest) member.
    * Single queries become <topic>__<source>.sql
  Every copy gets a metadata header (title, area, tables, binds, source path, family, tags).
  Exact duplicates and older editor saves (name@yyyy-mm-dd_hhmmss) are NOT copied; they are listed
  in manifest\SOURCE_MAP.csv with the reason, so nothing is lost.

  Redaction on the copies (originals untouched): passwords/passcodes, e-mail addresses,
  Fusion pod host names, literal customer/bank account numbers.

.EXAMPLE
  .\tools\Organize-SqlLibrary.ps1 -SourceDir "D:\All SQL queries" -Clean
#>
param(
  [Parameter(Mandatory = $true)][string]$SourceDir,
  [string]$LibraryRoot = (Split-Path -Parent $PSScriptRoot),
  [switch]$Clean
)

$ErrorActionPreference = 'Stop'
$SourceDir   = (Resolve-Path -LiteralPath $SourceDir).Path.TrimEnd('\', '/')
$LibraryRoot = (Resolve-Path -LiteralPath $LibraryRoot).Path.TrimEnd('\', '/')
$libDir = Join-Path $LibraryRoot 'library'
$manDir = Join-Path $LibraryRoot 'manifest'
if ($Clean -and (Test-Path -LiteralPath $libDir)) { Remove-Item -LiteralPath $libDir -Recurse -Force }
foreach ($d in @($libDir, $manDir)) { if (-not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Path $d | Out-Null } }

$tablePattern = '^(?:AP|AR|GL|CE|XLA|HZ|POZ|IBY|FUN|RA|ZX|FND|PER|XLE|IEX|FA|PO|RCV|EGP|MTL|INV|DOO|WSH|CST|PJF|PJC|PJB|HR|HRC|JE|JG|JL|EGO|MSC|EXM|OKC|PON|POR|CMR|VRM|ESS|BNE|HWM|PAY|ZMM|ZSA|XX|XXC)_[A-Z0-9_$#]+$'

# ---- area map: process folder, sub folder, table regex, weight -------------------------------
$areas = @(
  @{ p = '01_record-to-report';        s = 'general-ledger';        r = '^GL_';                 w = 1.0 },
  @{ p = '01_record-to-report';        s = 'subledger-accounting';  r = '^XLA_';                w = 1.2 },
  @{ p = '01_record-to-report';        s = 'cash-management';       r = '^CE_';                 w = 1.5 },
  @{ p = '01_record-to-report';        s = 'fixed-assets';          r = '^FA_';                 w = 1.5 },
  @{ p = '01_record-to-report';        s = 'tax';                   r = '^(ZX|JE|JG|JL)_';      w = 1.2 },
  @{ p = '02_order-to-cash';           s = 'receivables';           r = '^(AR|RA|IEX)_';        w = 1.2 },
  @{ p = '02_order-to-cash';           s = 'customers';             r = '^HZ_';                 w = 0.5 },
  @{ p = '02_order-to-cash';           s = 'order-management';      r = '^(DOO|WSH)_';          w = 1.2 },
  @{ p = '03_procure-to-pay';          s = 'payables';              r = '^(AP|IBY)_';           w = 1.2 },
  @{ p = '03_procure-to-pay';          s = 'suppliers';             r = '^POZ_';                w = 0.8 },
  @{ p = '03_procure-to-pay';          s = 'purchasing';            r = '^(PO|POR|RCV|PON|OKC)_'; w = 1.1 },
  @{ p = '04_plan-make-move';          s = 'items';                 r = '^(EGP|EGO)_';          w = 0.6 },
  @{ p = '04_plan-make-move';          s = 'inventory-costing';     r = '^(INV|MTL|CST)_';      w = 0.7 },
  @{ p = '04_plan-make-move';          s = 'planning';              r = '^MSC_';                w = 1.5 },
  @{ p = '05_projects';                s = 'projects';              r = '^(PJF|PJC|PJB)_';      w = 1.3 },
  @{ p = '06_people';                  s = 'hcm';                   r = '^(PER|HR|HRC|HWM|PAY)_'; w = 1.0 },
  @{ p = '07_custom-and-unclassified'; s = 'custom-tables';         r = '^XXC?_';               w = 1.5 }
)
# Lookup-style tables that appear everywhere: they should not decide the area on their own
$lowWeight = '^(GL_CODE_COMBINATIONS|GL_LEDGERS|GL_PERIODS|GL_PERIOD_STATUSES|HZ_PARTIES|HZ_LOCATIONS|EGP_SYSTEM_ITEMS_VL|EGP_SYSTEM_ITEMS_B|INV_ORG_PARAMETERS|INV_UNITS_OF_MEASURE_VL)$'

# ---- topic dictionary (for meaningful file names) -----------------------------------------------
$topics = [ordered]@{
  'aging' = '\bageing\b|\baging\b|days_past|days_late|bucket'; 'unapplied' = 'unapplied|on.?account';
  'receipts' = 'cash_receipt|\breceipt'; 'applications' = 'receivable_applications'; 'adjustments' = 'ar_adjustments|adjustment';
  'credit-memos' = 'credit.?memo'; 'invoices' = 'invoice|customer_trx'; 'payments' = 'payment|check_id|iby_pay';
  'holds' = '_holds|\bhold'; 'journals' = 'je_header|je_line|journal'; 'trial-balance' = 'trial.?balance';
  'balances' = 'gl_balances|begin_balance|period_net'; 'bank-statements' = 'statement|ce_stmt'; 'banks' = 'bank';
  'reconciliation' = 'reconcil|tie.?out'; 'revenue' = 'revenue|rev_'; 'sales-orders' = 'doo_headers|order_number';
  'shipments' = 'wsh_|shipment|deliver'; 'onhand' = 'onhand'; 'costing' = 'cst_|item_cost'; 'items' = 'egp_system_items|item_number';
  'purchase-orders' = 'po_headers|purchase'; 'receiving' = 'rcv_'; 'requisitions' = 'requisition';
  'projects' = 'pjf_|pjc_|project'; 'assets' = 'fa_additions|fa_books|deprn|asset'; 'tax' = 'zx_|\btax';
  'employees' = 'per_all_people|per_person|employee|assignment'; 'customers' = 'hz_cust_accounts|customer';
  'suppliers' = 'poz_suppliers|supplier|vendor'; 'subledger' = 'xla_'; 'bursting' = 'del_channel|output_format';
  'approvals' = 'approv'; 'flexfields' = '_eff_b|attribute_category'; 'accounting' = 'code_combination|segment\d'
}

function Get-Tables([string]$code) {
  $upper = $code.ToUpperInvariant(); $c = @()
  foreach ($fm in [regex]::Matches($upper, '\bFROM\s+([\s\S]+?)(?=\bWHERE\b|\bGROUP\s+BY\b|\bORDER\s+BY\b|\bUNION\b|\bCONNECT\b|\)|;|$)')) {
    foreach ($item in ($fm.Groups[1].Value -split ',')) { $t = ($item.Trim() -split '\s+')[0]; if ($t) { $c += ($t -replace '^[A-Z0-9_$#]+\.', '') } }
  }
  foreach ($jm in [regex]::Matches($upper, '\bJOIN\s+([A-Z0-9_$#.]+)')) { $c += ($jm.Groups[1].Value -replace '^[A-Z0-9_$#]+\.', '') }
  return @($c | Where-Object { $_ -match $tablePattern } | Sort-Object -Unique)
}

function Get-Hash([string]$code) {
  $t = [regex]::Replace($code, '\s+', ' ').Trim().ToUpperInvariant()
  $sha = [System.Security.Cryptography.SHA256]::Create()
  return ([System.BitConverter]::ToString($sha.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($t))) -replace '-', '').Substring(0, 16)
}

function Protect-Text([string]$t) {
  $t = [regex]::Replace($t, '@[A-Z][A-Za-z]+\.[A-Z][A-Za-z]+\b', '@person')
  $t = [regex]::Replace($t, '(?i)((?:pwd|password|passwd|passcode)\s*[=:]\s*)[^\s&;''"]+', '$1<REDACTED>')
  $t = [regex]::Replace($t, '(?i)\b[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}\b', 'user@example.com')
  $t = [regex]::Replace($t, '(?i)@(?!example\.com)[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.(?:com|net|org|io|co|in|biz|us|uk|au|ae)\b', '@example.com')
  $t = [regex]::Replace($t, '(?i)\b[a-z0-9\-]+\.fa\.[a-z0-9\-]+\.oraclecloud\.com', 'your-pod.fa.your-dc.oraclecloud.com')
  $t = [regex]::Replace($t, "(?i)((?:iban|account_num(?:ber)?|bank_account_num)\s*=\s*')\d{4,}(')", '$1<ACCOUNT_NUMBER>$2')
  return $t
}

function Get-Area($tables, [string]$code) {
  $best = $null; $bestScore = 0
  foreach ($a in $areas) {
    $score = 0.0
    foreach ($t in $tables) { if ($t -match $a.r) { if ($t -match $lowWeight) { $score += 0.2 * $a.w } else { $score += $a.w } } }
    if ($score -gt $bestScore) { $best = $a; $bestScore = $score }
  }
  if ($best) { return @{ p = $best.p; s = $best.s } }
  if ($code -match '(?i)\bdel_channel\b|\boutput_format\b') { return @{ p = '07_custom-and-unclassified'; s = 'bursting-and-delivery' } }
  if ($code -match '(?i)\bfrom\s+"[^"]+"') { return @{ p = '07_custom-and-unclassified'; s = 'otbi-logical-sql' } }
  return @{ p = '07_custom-and-unclassified'; s = 'fragments-and-notes' }
}

function Get-Topics([string]$code, [string]$sub) {
  $low = $code.ToLowerInvariant(); $scores = @()
  foreach ($k in $topics.Keys) {
    $n = [regex]::Matches($low, $topics[$k]).Count
    # generic topics only win when nothing more specific is present
    if ($k -in @('accounting', 'customers', 'items', 'flexfields', 'approvals', 'invoices', 'suppliers')) { $n = $n * 0.25 }
    if ($n -gt 0) { $scores += [pscustomobject]@{ k = $k; n = $n } }
  }
  $picked = @($scores | Sort-Object n -Descending | Where-Object { $sub -notlike "*$($_.k)*" } | Select-Object -First 2 | ForEach-Object { $_.k })
  if ($picked.Count -eq 0) { $picked = @('query') }
  return $picked
}

function Get-Slug([string]$s, [int]$max = 60) {
  $v = (($s.ToLowerInvariant() -replace '[^a-z0-9]+', '-').Trim('-'))
  if ($v.Length -gt $max) { $v = $v.Substring(0, $max).Trim('-') }
  return $v
}

# ---- 1. read everything -----------------------------------------------------------------------------
$files = Get-ChildItem -LiteralPath $SourceDir -Recurse -File | Where-Object {
  $_.Extension -eq '.sql' -or $_.Extension -like '.sql@*' -or $_.Extension -eq ''
}
$items = New-Object System.Collections.Generic.List[object]
$skipped = New-Object System.Collections.Generic.List[object]
$n = 0; $total = @($files).Count
foreach ($f in $files) {
  $n++; if ($n % 200 -eq 0) { Write-Progress -Activity 'Reading SQL' -Status "$n / $total" -PercentComplete (100 * $n / $total) }
  $rel = $f.FullName.Substring($SourceDir.Length + 1)
  $text = Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8
  if ($null -eq $text) { $text = '' }
  if (($f.Extension -eq '' -or $f.Extension -like '.sql@*') -and $text -notmatch '(?i)\bselect\b[\s\S]+\bfrom\b') {
    $skipped.Add([pscustomobject]@{ source = $rel; status = 'skipped'; reason = 'not SQL'; target = ''; family = '' }); continue
  }
  $code = [regex]::Replace($text, '/\*[\s\S]*?\*/', ' ')
  $code = [regex]::Replace($code, '--[^\r\n]*', ' ')
  $isBackup = $f.Name -match '@\d{4}-\d{2}-\d{2}_\d{6}'
  $baseName = ($f.Name -replace '@\d{4}-\d{2}-\d{2}_\d{6}$', '')
  $tables = Get-Tables $code
  $relDir = Split-Path -Parent $rel
  if (-not $relDir) { $relDir = '' }
  $items.Add([pscustomobject]@{
    rel = $rel; full = $f.FullName; text = $text; code = $code; tables = $tables
    binds = @([regex]::Matches($code, '(?<![:\w]):([A-Za-z][A-Za-z0-9_]*)') | ForEach-Object { $_.Groups[1].Value.ToUpperInvariant() } | Sort-Object -Unique)
    hash = Get-Hash $code; modified = $f.LastWriteTime; isBackup = $isBackup
    baseKey = ($relDir + '\' + ($baseName -replace '\.sql$', '')).ToLowerInvariant()
    sourceId = Get-Slug ($relDir + ' ' + [IO.Path]::GetFileNameWithoutExtension($baseName))
    lines = ($text -split "`n").Count
  })
}
Write-Progress -Activity 'Reading SQL' -Completed

# ---- 2. drop exact duplicates and older editor saves -------------------------------------------------
$map = New-Object System.Collections.Generic.List[object]
$kept = New-Object System.Collections.Generic.List[object]
foreach ($g in ($items | Group-Object hash)) {
  $ordered = @($g.Group | Sort-Object @{ e = { if ($_.isBackup) { 1 } else { 0 } } }, @{ e = 'modified'; Descending = $true })
  $kept.Add($ordered[0])
  foreach ($x in ($ordered | Select-Object -Skip 1)) { $map.Add([pscustomobject]@{ source = $x.rel; status = 'excluded'; reason = "exact duplicate of $($ordered[0].rel)"; target = ''; family = '' }) }
}
$liveKeys = @{}; foreach ($k in $kept) { if (-not $k.isBackup) { $liveKeys[$k.baseKey] = $k.rel } }
$final = New-Object System.Collections.Generic.List[object]
foreach ($k in $kept) {
  if ($k.isBackup -and $liveKeys.ContainsKey($k.baseKey)) { $map.Add([pscustomobject]@{ source = $k.rel; status = 'excluded'; reason = "older editor save of $($liveKeys[$k.baseKey])"; target = ''; family = '' }) }
  else { $final.Add($k) }
}

# ---- 3. classify, family, name, write ---------------------------------------------------------------
foreach ($x in $final) {
  $a = Get-Area $x.tables $x.code
  $x | Add-Member -NotePropertyName area -NotePropertyValue $a.p
  $x | Add-Member -NotePropertyName sub -NotePropertyValue $a.s
  $x | Add-Member -NotePropertyName topicList -NotePropertyValue @(Get-Topics $x.code $a.s)
  $sigVal = if (@($x.tables).Count -ge 3) { (@($x.tables) | Sort-Object) -join ',' } else { "single:" + $x.hash }
  $x | Add-Member -NotePropertyName sig -NotePropertyValue $sigVal
}
$used = @{}
function Get-UniquePath([string]$p) {
  $base = $p; $i = 2
  while ($used.ContainsKey($p.ToLowerInvariant())) { $p = $base -replace '\.sql$', "_$i.sql"; $i++ }
  $used[$p.ToLowerInvariant()] = 1; return $p
}
function Write-Copy($x, [string]$target, [string]$family, [string]$role) {
  $title = "$((Get-Culture).TextInfo.ToTitleCase(($x.topicList -join ' ').Replace('-', ' '))) ($($x.sub))"
  $hdr = @(
    '-- ============================================================'
    "-- REPORT  : $title"
    "-- MODULE  : $($x.area) / $($x.sub)"
    "-- TABLES  : $(@($x.tables) -join ', ')"
    "-- PARAMS  : $(@($x.binds | ForEach-Object { ':' + $_ }) -join ', ')"
    '-- VERSION : Oracle Fusion (legacy library, validate in your pod)'
    '-- STATUS  : LEGACY'
    "-- SOURCE  : $($x.rel -replace '\\', '/') (last saved $($x.modified.ToString('yyyy-MM-dd')))"
    "-- FAMILY  : $(if ($family) { "$family ($role)" } else { 'none (single query)' })"
    "-- TAGS    : $($x.topicList -join ', ')"
    '-- NOTE    : e-mails, pod hosts, passcodes and account literals were redacted in this copy'
    '-- ============================================================'
    ''
  ) -join "`r`n"
  $dir = Split-Path -Parent $target
  if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
  [IO.File]::WriteAllText($target, $hdr + (Protect-Text $x.text), (New-Object System.Text.UTF8Encoding($false)))
}

$famNo = 0
$famRows = New-Object System.Collections.Generic.List[object]
foreach ($areaGroup in ($final | Group-Object { "$($_.area)/$($_.sub)" } | Sort-Object Name)) {
  $first = $areaGroup.Group[0]
  $areaDir = Join-Path (Join-Path $libDir $first.area) $first.sub
  $groups = $areaGroup.Group | Group-Object sig | Sort-Object Count -Descending
  foreach ($g in $groups) {
    $members = @($g.Group | Sort-Object @{ e = 'modified'; Descending = $true }, @{ e = 'lines'; Descending = $true })
    if ($members.Count -ge 2) {
      $famNo++; $fid = 'F{0:d3}' -f $famNo
      $master = $members[0]
      $famDir = Join-Path $areaDir ("{0}_{1}" -f $fid, ($master.topicList -join '-'))
      for ($i = 0; $i -lt $members.Count; $i++) {
        $m = $members[$i]
        if ($i -eq 0) { $name = "00_master__$($m.sourceId).sql"; $role = 'master' } else { $name = ('v{0:d2}__{1}.sql' -f $i, $m.sourceId); $role = 'variant' }
        $target = Get-UniquePath (Join-Path $famDir $name)
        Write-Copy $m $target $fid $role
        $map.Add([pscustomobject]@{ source = $m.rel; status = 'copied'; reason = $role; target = ($target.Substring($LibraryRoot.Length + 1) -replace '\\', '/'); family = $fid })
      }
      $famRows.Add([pscustomobject]@{ family = $fid; area = "$($first.area)/$($first.sub)"; folder = (Split-Path -Leaf $famDir); members = $members.Count; master_source = $master.rel; tables = $g.Name })
    } else {
      $m = $members[0]
      $target = Get-UniquePath (Join-Path $areaDir ("{0}__{1}.sql" -f ($m.topicList -join '-'), $m.sourceId))
      Write-Copy $m $target '' 'single'
      $map.Add([pscustomobject]@{ source = $m.rel; status = 'copied'; reason = 'single'; target = ($target.Substring($LibraryRoot.Length + 1) -replace '\\', '/'); family = '' })
    }
  }
}
foreach ($s in $skipped) { $map.Add($s) }

$map | Sort-Object source | Export-Csv -NoTypeInformation -Encoding UTF8 (Join-Path $manDir 'SOURCE_MAP.csv')
$famRows | Export-Csv -NoTypeInformation -Encoding UTF8 (Join-Path $manDir 'FAMILIES.csv')

# ---- 4. README per area + library index ---------------------------------------------------------------
$copied = @($map | Where-Object status -eq 'copied')
$index = New-Object System.Collections.Generic.List[string]
foreach ($pg in ($copied | Group-Object { ($_.target -split '/')[1] } | Sort-Object Name)) {
  $pDir = Join-Path $libDir $pg.Name
  $lines = New-Object System.Collections.Generic.List[string]
  $lines.Add("# $($pg.Name -replace '^\d+_', '' -replace '-', ' ')"); $lines.Add('')
  $lines.Add("$($pg.Count) queries. Folders starting with ``F###_`` are families: ``00_master__*`` is the one to reuse, ``v##__*`` are older or alternative variants.")
  $index.Add("| [$($pg.Name)]($($pg.Name)/README.md) | $($pg.Count) | " + (($pg.Group | Group-Object { ($_.target -split '/')[2] } | Sort-Object Count -Descending | ForEach-Object { "$($_.Name) ($($_.Count))" }) -join ', ') + ' |')
  foreach ($sg in ($pg.Group | Group-Object { ($_.target -split '/')[2] } | Sort-Object Name)) {
    $lines.Add(''); $lines.Add("## $($sg.Name) ($($sg.Count))"); $lines.Add('')
    $fams = @($famRows | Where-Object { $_.area -eq "$($pg.Name)/$($sg.Name)" } | Sort-Object members -Descending)
    if ($fams.Count) {
      $lines.Add('| Family | Members | Master |'); $lines.Add('|---|---|---|')
      foreach ($fr in $fams) { $lines.Add("| [$($fr.folder)]($($sg.Name)/$($fr.folder)) | $($fr.members) | $([IO.Path]::GetFileName($fr.master_source)) |") }
    }
    $singles = @($sg.Group | Where-Object reason -eq 'single')
    if ($singles.Count) { $lines.Add(''); $lines.Add("Single queries: $($singles.Count) (see folder)") }
  }
  [IO.File]::WriteAllLines((Join-Path $pDir 'README.md'), $lines, (New-Object System.Text.UTF8Encoding($false)))
}
$hdr = @('# Library index', '', "Generated $(Get-Date -Format 'yyyy-MM-dd'). $($copied.Count) queries copied, $(@($map | Where-Object status -eq 'excluded').Count) excluded (duplicates / older saves), $(@($map | Where-Object status -eq 'skipped').Count) skipped (not SQL). Families: $($famRows.Count).", '', '| Process | Queries | Areas |', '|---|---|---|')
[IO.File]::WriteAllLines((Join-Path $libDir 'README.md'), ($hdr + $index), (New-Object System.Text.UTF8Encoding($false)))

Write-Output "Copied: $($copied.Count) | Families: $($famRows.Count) | Excluded: $(@($map | Where-Object status -eq 'excluded').Count) | Skipped: $(@($map | Where-Object status -eq 'skipped').Count)"
