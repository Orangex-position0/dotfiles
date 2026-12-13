# Run with Windows PowerShell 5.1 to cover whkd's background launch environment.
param([string]$HelperPath = "$env:USERPROFILE/.config/komorebi/cycle-width.ps1")
$ErrorActionPreference = 'Stop'
$tokens=$null
$parseErrors=$null
$ast=[Management.Automation.Language.Parser]::ParseFile($HelperPath,[ref]$tokens,[ref]$parseErrors)
if($parseErrors.Count){throw 'Helper syntax is invalid'}
$function=$ast.Find({param($node) $node -is [Management.Automation.Language.FunctionDefinitionAst] -and $node.Name -eq 'Invoke-Komorebi'},$true)
if($null -eq $function){throw 'Invoke-Komorebi not found'}
. ([scriptblock]::Create($function.Extent.Text))
$client=(Get-Command komorebic.exe -ErrorAction Stop).Source
$previousEncoding=[Console]::OutputEncoding
try {
 [Console]::OutputEncoding=[Text.Encoding]::GetEncoding(936)
 $json=Invoke-Komorebi @('global-state')
 $state=$json|ConvertFrom-Json
 if($null -eq $state.border_width){throw 'Missing global-state property'}
 Write-Output 'PASS: helper parses real UTF-8 JSON under Windows PowerShell code page 936'
} finally {
 [Console]::OutputEncoding=$previousEncoding
}
