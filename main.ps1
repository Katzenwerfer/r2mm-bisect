$ModList_YAML = Get-Content -Path '.\.ext\mods.yml' -Raw
$ModList_JSON = $ModList_YAML | & yq.exe --output-format 'json'
$ModList = $ModList_JSON | ConvertFrom-Json

$ModList_OnlyDependencies = $ModList | ForEach-Object -MemberName 'dependencies' | ForEach-Object {
    $PSItem -replace '-[\d.]+$'
} | Select-Object -Unique | Sort-Object

$ModList_OnlyDependants = $ModList | Where-Object {
    -not ($ModList_OnlyDependencies -contains $PSItem.name)
}

$candidates = $ModList_OnlyDependants

if (-not $candidates -or $candidates.Count -eq 0) {
    Write-Host 'No independent mods found in $ModList_NoDependencies.' -ForegroundColor 'Red'
    exit
}

Write-Host "The following mods are identified as dependencies and must be enabled throughout the test:" -ForegroundColor 'Yellow'
foreach ($depName in $ModList_OnlyDependencies) {
    Write-Host "  * $depName"
}

$confirm = Read-Host "`nHave you enabled and tested all dependencies? ([Y]es / [N]o)"
if ($confirm -notmatch '^[yY]') {
    Write-Host "`nPlease enable and verify the dependencies first, then restart the search." -ForegroundColor 'Yellow'
    exit
}

$step = 1
$originalCount = $candidates.Count

Write-Host "Starting binary search over $originalCount independent mods..." -ForegroundColor 'Cyan'

while ($candidates.Count -gt 1) {
    $mid = [Math]::Floor($candidates.Count / 2)
    $left = $candidates[0..($mid - 1)]
    $right = $candidates[$mid..($candidates.Count - 1)]

    Write-Host "`n=== Step $step ===" -ForegroundColor 'Yellow'
    Write-Host "Remaining suspect mods: $($candidates.Count)" -ForegroundColor 'Gray'

    Write-Host "`n--- [ENABLE] The following mods (subset of size $($left.Count)): ---" -ForegroundColor 'Green'
    foreach ($m in $left) {
        Write-Host "  * $($m.displayName) ($($m.name))"
    }

    Write-Host "`n--- [DISABLE] The following mods (subset of size $($right.Count)): ---" -ForegroundColor 'Red'
    foreach ($m in $right) {
        Write-Host "  * $($m.displayName) ($($m.name))"
    }

    # Prompt the user
    $response = $null
    while ($true) {
        $hostinput = Read-Host "`nDoes the problem occur with these settings? ([Y]es / [N]o / [C]ancel)"
        if ($hostinput -match '^[yY]') {
            $response = 'yes'
            break
        }
        elseif ($hostinput -match '^[nN]') {
            $response = 'no'
            break
        }
        elseif ($hostinput -match '^[cC]') {
            $response = 'cancel'
            break
        }
        else {
            Write-Host "Invalid option. Please enter Y, N, or C." -ForegroundColor Yellow
        }
    }

    if ($response -eq 'cancel') {
        Write-Host "`nBinary search canceled by user." -ForegroundColor Yellow
        break
    }
    elseif ($response -eq 'yes') {
        $candidates = $left
    }
    else {
        $candidates = $right
    }

    $step++
}

if ($candidates.Count -eq 1) {
    $badMod = $candidates[0]
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host "Problematic mod found!" -ForegroundColor Green
    Write-Host "Display Name: $($badMod.displayName)" -ForegroundColor Green
    Write-Host "Name:         $($badMod.name)" -ForegroundColor Green
    Write-Host "Author:       $($badMod.authorName)" -ForegroundColor Green
    Write-Host "Version:      $($badMod.versionNumber.major).$($badMod.versionNumber.minor).$($badMod.versionNumber.patch)" -ForegroundColor Green
    Write-Host "Description:  $($badMod.description)" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
}
elseif ($candidates.Count -gt 1) {
    Write-Host "`nSearch was not completed. Suspended with $($candidates.Count) candidate mods remaining." -ForegroundColor Yellow
}
