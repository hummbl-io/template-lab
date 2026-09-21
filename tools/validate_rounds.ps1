# Validate every rounds/*/spec.yaml against the local protocol.
# Used by .github/workflows/template-ci.yml and local checks.
# Stdlib PowerShell only — ConvertFrom-Yaml is not available on the CI image.
$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
Set-Location $repoRoot

$required = @(
    'round',
    'group',
    'status',
    'mission',
    'ip',
    'hypothesis',
    'candidates',
    'prune_if',
    'grow_if'
)
$allowedGroup = 'B'
$allowedStatus = @('planned', 'running', 'tested', 'closed')
$allowedKinds = @('protocol', 'family-run', 'lattice', 'cognition', 'axis', 'evaluation', 'repo', 'style')
$allowedCandidateStatus = @('planned', 'candidate', 'tested', 'pruned', 'grown')
$allowedIp = @(
    'base120',
    'basen',
    'hummbl-cognition',
    'hummbl-axis',
    'hummbl-lattice',
    'hummbl-rubric-templates'
)

function Get-Indent([string]$Line) {
    if ($Line -match '^( *)\S') { return $Matches[1].Length }
    return 0
}

function ConvertFrom-FlowSequence([string]$Text) {
    $inner = $Text.Trim()
    if ($inner.StartsWith('[') -and $inner.EndsWith(']')) {
        $inner = $inner.Substring(1, $inner.Length - 2)
    }
    if ([string]::IsNullOrWhiteSpace($inner)) { return @() }
    return @($inner.Split(',') | ForEach-Object { $_.Trim() } | Where-Object { $_ })
}

function ConvertFrom-RoundSpec([string]$Path) {
    $lines = @(Get-Content -LiteralPath $Path)
    $spec = [ordered]@{}
    $i = 0
    while ($i -lt $lines.Count) {
        $raw = [string]$lines[$i]
        $i++
        if ($raw -match '^\s*$' -or $raw -match '^\s*#') { continue }
        $indent = Get-Indent $raw
        if ($indent -ne 0) {
            throw "Unexpected indent at line ${i}: $raw"
        }
        if ($raw -notmatch '^([A-Za-z0-9_]+):\s*(.*)$') {
            throw "Cannot parse line ${i}: $raw"
        }
        $key = $Matches[1]
        $rest = [string]$Matches[2]
        if ($rest -eq '>' -or $rest -eq '|') {
            $buf = @()
            while ($i -lt $lines.Count) {
                $peek = [string]$lines[$i]
                if ($peek -match '^\s*$') { $i++; continue }
                if ((Get-Indent $peek) -eq 0) { break }
                $buf += $peek.Trim()
                $i++
            }
            $spec[$key] = ($buf -join ' ')
            continue
        }
        if ($rest -match '^\[.*\]$') {
            $spec[$key] = @(ConvertFrom-FlowSequence $rest)
            continue
        }
        if ($rest -ne '') {
            $spec[$key] = $rest.Trim()
            continue
        }
        $items = @()
        $current = $null
        while ($i -lt $lines.Count) {
            $peek = [string]$lines[$i]
            if ($peek -match '^\s*$' -or $peek -match '^\s*#') { $i++; continue }
            if ((Get-Indent $peek) -eq 0) { break }
            $i++
            if ($peek -match '^\s*-\s+(.*)$') {
                $dashRest = [string]$Matches[1]
                if ($null -ne $current) { $items += , $current }
                if ($dashRest -match '^([A-Za-z0-9_]+):\s*(.*)$') {
                    $ck = $Matches[1]
                    $cv = [string]$Matches[2]
                    if ($cv -match '^\[.*\]$') {
                        $current = [ordered]@{ $ck = @(ConvertFrom-FlowSequence $cv) }
                    } else {
                        $current = [ordered]@{ $ck = $cv.Trim() }
                    }
                } else {
                    $current = $dashRest.Trim()
                }
                continue
            }
            if ($peek -match '^\s+([A-Za-z0-9_]+):\s*(.*)$') {
                if ($null -eq $current -or $current -is [string]) {
                    throw "Orphan mapping line: $peek"
                }
                $ck = $Matches[1]
                $cv = [string]$Matches[2]
                if ($cv -match '^\[.*\]$') {
                    $current[$ck] = @(ConvertFrom-FlowSequence $cv)
                } else {
                    $current[$ck] = $cv.Trim()
                }
                continue
            }
            throw "Cannot parse nested line: $peek"
        }
        if ($null -ne $current) { $items += , $current }
        $spec[$key] = $items
    }
    return $spec
}

$reasoningKinds = @('family-run', 'lattice', 'cognition', 'axis', 'evaluation')
$labKinds = @('protocol', 'repo')
$allowedRegister = @('tuple', 'auditor', 'trace', 'ledger')
$allowedDensity = @('high', 'medium', 'low')
$operatorPattern = '^(P|IN|CO|DE|RE|SY)([1-9]|1[0-9]|20)$'

function Get-List($Value) {
    if ($null -eq $Value) { return @() }
    return @($Value)
}

function Get-TemplateRuleFailures($Doc, [string]$Path) {
    $failures = @()
    $kind = [string]$Doc.kind
    if ($kind -eq 'style') {
        $failures += 'N11 style guide is an expression axis, not a reasoning template'
        return $failures
    }
    if ($labKinds -contains $kind) {
        $failures += 'N10 lab contract is not a reasoning template'
        return $failures
    }
    if ($reasoningKinds -notcontains $kind) {
        $failures += "kind '$kind' is not a reasoning template kind"
        return $failures
    }

    foreach ($key in @(
            'id', 'title', 'group', 'kind', 'status', 'ip', 'problem',
            'procedure', 'inputs', 'outputs', 'hard_gates', 'prune_if', 'grow_if'
        )) {
        if (-not $Doc.Contains($key)) {
            $failures += "schema missing $key"
        }
    }

    $ip = Get-List $Doc.ip
    if ($ip.Count -lt 1) {
        $failures += 'T1 ip is empty'
    } else {
        foreach ($pkg in $ip) {
            if ($allowedIp -notcontains $pkg) {
                $failures += "T1 unknown ip '$pkg'"
            }
        }
    }

    $inputs = Get-List $Doc.inputs
    $outputs = Get-List $Doc.outputs
    if ($inputs.Count -lt 1 -or $outputs.Count -lt 1) {
        $failures += 'T3 inputs and outputs must both be non-empty (slots)'
    }

    $gates = Get-List $Doc.hard_gates
    if ($gates.Count -lt 1) {
        $failures += 'T5 hard_gates is empty'
    }

    if ((Get-List $Doc.prune_if).Count -lt 1 -or (Get-List $Doc.grow_if).Count -lt 1) {
        $failures += 'T6 prune_if and grow_if must both be non-empty'
    }

    $procedure = Get-List $Doc.procedure
    if ($procedure.Count -lt 2) {
        $failures += 'T8 procedure must have at least 2 steps'
    }
    $procText = ($procedure | ForEach-Object { [string]$_ }) -join "`n"

    if ($kind -eq 'family-run') {
        $ops = Get-List $Doc.operators
        if ($ops.Count -lt 2 -or $ops.Count -gt 5) {
            $failures += "T8 family-run must compose 2-5 operators (got $($ops.Count))"
        }
        foreach ($op in $ops) {
            if ($op -notmatch $operatorPattern) {
                $failures += "T8 invalid operator code '$op'"
                continue
            }
            $cited = [regex]::IsMatch($procText, ('\b{0}\b' -f [regex]::Escape([string]$op)))
            if (-not $cited) {
                $failures += "T1/N7 operator $op is not cited in procedure"
            }
        }
    }

    if ($kind -eq 'lattice' -and ([string]$Doc.stopping_rule).Trim() -eq '') {
        $failures += 'T_lattice stopping_rule missing'
    }
    if ($kind -eq 'evaluation' -and ([string]$Doc.rubric).Trim() -eq '') {
        $failures += 'T_eval rubric missing'
    }

    return $failures
}

function Assert-TemplateFile([string]$Path, [bool]$MustPass) {
    try {
        $doc = ConvertFrom-RoundSpec $Path
    } catch {
        if ($MustPass) {
            throw ("{0} failed to parse: {1}" -f $Path, $_.Exception.Message)
        }
        Write-Host "OK fail-parse $(Resolve-Path -Relative $Path)"
        return
    }
    $failures = @(Get-TemplateRuleFailures $doc $Path)
    $rel = $Path.Substring($repoRoot.Length).TrimStart('/', '\')
    if ($MustPass) {
        if ($failures.Count -gt 0) {
            throw ("{0} is not a template: {1}" -f $rel, ($failures -join '; '))
        }
        Write-Host "OK template $rel"
    } else {
        if ($failures.Count -lt 1) {
            throw ("{0} is a counterexample that passed the rules" -f $rel)
        }
        Write-Host ("OK not-a-template {0} ({1})" -f $rel, ($failures -join '; '))
    }
}

function Get-StyleRuleFailures($Doc) {
    $failures = @()
    $kind = [string]$Doc.kind
    if ($kind -ne 'style') {
        $failures += "kind '$kind' is not style"
        return $failures
    }
    foreach ($banned in @('operators', 'procedure', 'problem')) {
        if ($Doc.Contains($banned)) {
            $val = $Doc[$banned]
            $emptyList = ($val -is [System.Array] -and @(Get-List $val).Count -eq 0)
            $emptyStr = ($val -is [string] -and [string]::IsNullOrWhiteSpace([string]$val))
            if (-not $emptyList -and -not $emptyStr -and $null -ne $val) {
                $failures += "S1 style must not declare $banned"
            }
        }
    }
    foreach ($key in @(
            'id', 'title', 'group', 'kind', 'status', 'register', 'density',
            'audience', 'constraints', 'hard_gates', 'compatible_with',
            'prune_if', 'grow_if'
        )) {
        if (-not $Doc.Contains($key)) {
            $failures += "schema missing $key"
        }
    }
    if ($allowedRegister -notcontains [string]$Doc.register) {
        $failures += "S2 unknown register '$($Doc.register)'"
    }
    if ($allowedDensity -notcontains [string]$Doc.density) {
        $failures += "S2 unknown density '$($Doc.density)'"
    }
    if ((Get-List $Doc.constraints).Count -lt 2) {
        $failures += 'S3 constraints must have at least 2 items'
    }
    if ((Get-List $Doc.hard_gates).Count -lt 1) {
        $failures += 'S3/S6 hard_gates is empty'
    }
    if ((Get-List $Doc.prune_if).Count -lt 1 -or (Get-List $Doc.grow_if).Count -lt 1) {
        $failures += 'S3 prune_if and grow_if must both be non-empty'
    }
    $compat = Get-List $Doc.compatible_with
    if ($compat.Count -lt 1) {
        $failures += 'S5 compatible_with is empty'
    }
    foreach ($k in $compat) {
        if ($reasoningKinds -notcontains $k) {
            $failures += "S5 compatible_with contains non-reasoning kind '$k'"
        }
    }
    return $failures
}

function Assert-StyleFile([string]$Path, [bool]$MustPass) {
    try {
        $doc = ConvertFrom-RoundSpec $Path
    } catch {
        if ($MustPass) {
            throw ("{0} failed to parse: {1}" -f $Path, $_.Exception.Message)
        }
        Write-Host "OK fail-parse $Path"
        return
    }
    $failures = @(Get-StyleRuleFailures $doc)
    $rel = $Path.Substring($repoRoot.Length).TrimStart('/', '\')
    if ($MustPass) {
        if ($failures.Count -gt 0) {
            throw ("{0} is not a style guide: {1}" -f $rel, ($failures -join '; '))
        }
        Write-Host "OK style $rel"
    } else {
        if ($failures.Count -lt 1) {
            throw ("{0} is a style counterexample that passed" -f $rel)
        }
        Write-Host ("OK not-a-style {0} ({1})" -f $rel, ($failures -join '; '))
    }
}

function Assert-PairFile([string]$Path, [bool]$MustPass) {
    $doc = ConvertFrom-RoundSpec $Path
    $rel = $Path.Substring($repoRoot.Length).TrimStart('/', '\')
    $tPath = Join-Path $repoRoot ([string]$doc.template_ref)
    $sPath = Join-Path $repoRoot ([string]$doc.style_ref)
    $failures = @()
    if (-not (Test-Path $tPath)) { $failures += "missing template_ref $($doc.template_ref)" }
    if (-not (Test-Path $sPath)) { $failures += "missing style_ref $($doc.style_ref)" }
    if ($failures.Count -eq 0) {
        $tDoc = ConvertFrom-RoundSpec $tPath
        $sDoc = ConvertFrom-RoundSpec $sPath
        $tFail = @(Get-TemplateRuleFailures $tDoc $tPath)
        $sFail = @(Get-StyleRuleFailures $sDoc)
        if ($tFail.Count -gt 0) { $failures += "template is not a template: $($tFail -join '; ')" }
        if ($sFail.Count -gt 0) { $failures += "style is not a style: $($sFail -join '; ')" }
        $kind = [string]$tDoc.kind
        $compat = Get-List $sDoc.compatible_with
        if ($compat -notcontains $kind) {
            $failures += "S5 template kind '$kind' not in style.compatible_with"
        }
    }
    if ($MustPass) {
        if ($failures.Count -gt 0) {
            throw ("{0} is not a valid pair: {1}" -f $rel, ($failures -join '; '))
        }
        Write-Host "OK pair $rel"
    } else {
        if ($failures.Count -lt 1) {
            throw ("{0} is a pair counterexample that passed" -f $rel)
        }
        Write-Host ("OK not-a-pair {0} ({1})" -f $rel, ($failures -join '; '))
    }
}

$roundRoot = Join-Path $repoRoot 'rounds'
if (-not (Test-Path $roundRoot)) {
    Write-Error -Message "rounds/ directory is missing"
    exit 1
}

$rounds = @(Get-ChildItem $roundRoot -Directory -ErrorAction SilentlyContinue)
if ($rounds.Count -eq 0) {
    Write-Host "No rounds yet (empty lab). Continuing with examples."
}

foreach ($r in $rounds) {
    $specPath = Join-Path $r.FullName 'spec.yaml'
    if (-not (Test-Path $specPath)) {
        Write-Error -Message "Round $($r.Name) missing spec.yaml"
        exit 1
    }

    try {
        $spec = ConvertFrom-RoundSpec $specPath
    } catch {
        Write-Error -Message ("Round {0} spec.yaml failed to parse: {1}" -f $r.Name, $_.Exception.Message)
        exit 1
    }

    foreach ($key in $required) {
        if (-not $spec.Contains($key)) {
            Write-Error -Message "Round $($r.Name) spec.yaml missing required key: $key"
            exit 1
        }
    }

    if ($spec.round -ne $r.Name) {
        Write-Error -Message "Round $($r.Name) spec.round '$($spec.round)' does not match directory name"
        exit 1
    }

    if ($spec.group -ne $allowedGroup) {
        Write-Error -Message "Round $($r.Name) group must be '$allowedGroup' (got '$($spec.group)')"
        exit 1
    }

    if ($allowedStatus -notcontains $spec.status) {
        Write-Error -Message "Round $($r.Name) status '$($spec.status)' is not one of $($allowedStatus -join ', ')"
        exit 1
    }

    $missionPath = Join-Path $repoRoot ([string]$spec.mission)
    if (-not (Test-Path $missionPath)) {
        Write-Error -Message "Round $($r.Name) mission file not found: $($spec.mission)"
        exit 1
    }

    foreach ($pkg in @($spec.ip)) {
        if ($allowedIp -notcontains $pkg) {
            Write-Error -Message "Round $($r.Name) unknown ip '$pkg'"
            exit 1
        }
    }

    $candidates = @($spec.candidates)
    if ($candidates.Count -lt 1) {
        Write-Error -Message "Round $($r.Name) candidates must be a non-empty list"
        exit 1
    }

    $seen = @{}
    foreach ($c in $candidates) {
        if ($c -is [string]) {
            Write-Error -Message "Round $($r.Name) candidate must be a mapping with id/kind/status"
            exit 1
        }
        foreach ($ckey in @('id', 'kind', 'status')) {
            if (-not $c.Contains($ckey) -or [string]::IsNullOrWhiteSpace([string]$c[$ckey])) {
                Write-Error -Message "Round $($r.Name) candidate missing $ckey"
                exit 1
            }
        }
        if ($c.id -notmatch '^[a-z0-9-]+$') {
            Write-Error -Message "Round $($r.Name) candidate id '$($c.id)' must be kebab-case"
            exit 1
        }
        if ($seen.ContainsKey([string]$c.id)) {
            Write-Error -Message "Round $($r.Name) duplicate candidate id '$($c.id)'"
            exit 1
        }
        $seen[[string]$c.id] = $true
        if ($allowedKinds -notcontains $c.kind) {
            Write-Error -Message "Round $($r.Name) candidate $($c.id) has unknown kind '$($c.kind)'"
            exit 1
        }
        if ($allowedCandidateStatus -notcontains $c.status) {
            Write-Error -Message "Round $($r.Name) candidate $($c.id) has unknown status '$($c.status)'"
            exit 1
        }
    }

    Write-Host "OK $($r.Name) ($($candidates.Count) candidates)"

    $templateDir = Join-Path $r.FullName 'templates'
    if (Test-Path $templateDir) {
        foreach ($tf in @(Get-ChildItem $templateDir -Filter '*.yaml' -File)) {
            Assert-TemplateFile $tf.FullName $true
        }
    }
}

$yesDir = Join-Path $repoRoot 'protocol/examples/yes'
$noDir = Join-Path $repoRoot 'protocol/examples/no'
if (Test-Path $yesDir) {
    foreach ($tf in @(Get-ChildItem $yesDir -Filter '*.yaml' -File)) {
        Assert-TemplateFile $tf.FullName $true
    }
}
if (Test-Path $noDir) {
    foreach ($tf in @(Get-ChildItem $noDir -Filter '*.yaml' -File)) {
        Assert-TemplateFile $tf.FullName $false
    }
}

$styleDir = Join-Path $repoRoot 'protocol/styles'
if (Test-Path $styleDir) {
    foreach ($sf in @(Get-ChildItem $styleDir -Filter '*.yaml' -File)) {
        Assert-StyleFile $sf.FullName $true
    }
}
$noStyleDir = Join-Path $repoRoot 'protocol/examples/no-style'
if (Test-Path $noStyleDir) {
    foreach ($sf in @(Get-ChildItem $noStyleDir -Filter '*.yaml' -File)) {
        Assert-StyleFile $sf.FullName $false
    }
}
$yesPairDir = Join-Path $repoRoot 'protocol/examples/pairs/yes'
$noPairDir = Join-Path $repoRoot 'protocol/examples/pairs/no'
if (Test-Path $yesPairDir) {
    foreach ($pf in @(Get-ChildItem $yesPairDir -Filter '*.yaml' -File)) {
        Assert-PairFile $pf.FullName $true
    }
}
if (Test-Path $noPairDir) {
    foreach ($pf in @(Get-ChildItem $noPairDir -Filter '*.yaml' -File)) {
        Assert-PairFile $pf.FullName $false
    }
}

Write-Host "All rounds validated"
exit 0
