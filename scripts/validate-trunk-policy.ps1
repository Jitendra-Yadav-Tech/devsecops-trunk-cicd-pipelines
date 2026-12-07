<#
.SYNOPSIS
    Validates Trunk-Based SCM branch naming and blocks forbidden Terraform state/secret files.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$BranchName = (git rev-parse --abbrev-ref HEAD)
)

$ErrorActionPreference = "Stop"

$allowedPattern = '^(main|feat\/[a-z0-9._-]+|fix\/[a-z0-9._-]+|chore\/[a-z0-9._-]+)$'
if ($BranchName -notmatch $allowedPattern) {
    throw "Branch '$BranchName' violates Trunk-Based SCM naming policy (allowed: main, feat/*, fix/*, chore/*)."
}

$forbiddenPatterns = @("*.tfstate", "*.tfstate.*", "*.tfvars", ".terraform/*")
$tracked = git ls-files
foreach ($file in $tracked) {
    if ($file -like "*.tfstate*" -or ($file -like "*.tfvars" -and $file -notlike "*.tfvars.example") -or $file -like ".terraform/*") {
        throw "Forbidden IaC state or secret file tracked in SCM: $file"
    }
}

Write-Output "Trunk-Based SCM & secret-hygiene check passed for branch '$BranchName'."
