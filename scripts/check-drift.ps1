<#
.SYNOPSIS
    Executes Terraform drift detection against live Azure Landing Zone state.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("dev", "uat", "nonprod", "prod")]
    [string]$Environment
)

$ErrorActionPreference = "Stop"

terraform init -input=false
terraform workspace select $Environment 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Warning "Workspace '$Environment' not found; using default workspace."
}

terraform plan -detailed-exitcode -input=false -no-color | Tee-Object -Variable planOutput | Out-Null
$code = $LASTEXITCODE

switch ($code) {
    0 { Write-Output "[$Environment] Zero infrastructure drift detected." }
    2 {
        Write-Warning "[$Environment] Infrastructure drift detected! Review changes below:"
        $planOutput | Write-Output
        exit 2
    }
    default { throw "[$Environment] Terraform plan failed with exit code $code." }
}
