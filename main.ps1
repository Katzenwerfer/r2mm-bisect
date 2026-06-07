$ModList_YAML = Get-Content -Path '.\.ext\mods.yml' -Raw
$ModList_JSON = $ModList_YAML | & yq.exe --output-format 'json'
$ModList = $ModList_JSON | ConvertFrom-Json

$ModList_OnlyDependencies = $ModList | ForEach-Object -MemberName 'dependencies' | ForEach-Object {
    $PSItem -replace '-[\d.]+$'
} | Select-Object -Unique | Sort-Object

$ModList_OnlyDependants = $ModList | Where-Object {
    -not ($ModList_OnlyDependencies -contains $PSItem.name)
}
