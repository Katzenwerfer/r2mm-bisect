$ModList_YAML = Get-Content -Path '.\.ext\mods.yml' -Raw
$ModList_JSON = $ModList_YAML | & yq.exe --output-format 'json'
$ModList = $ModList_JSON | ConvertFrom-Json
