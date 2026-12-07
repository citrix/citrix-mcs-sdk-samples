<#
.SYNOPSIS
    Create a new Hosting Unit
.DESCRIPTION
    This powershell script creates a new Hosting Unit.
    Accepts relative paths or IDs directly for Root and Network parameters.
    The original version of this script is compatible with Citrix Virtual Apps and Desktops (CVAD) 2611 and Citrix DaaS 130.
.EXAMPLE
    # Create a Hosting Unit using relative paths
    .\Create-HostingUnit.ps1 `
        -Name myHostingUnit `
        -ConnectionName "nutanix" `
        -Network @("mynetwork.network")

.EXAMPLE
    # Create a Hosting Unit using inventory ID format
    .\Create-HostingUnit.ps1 `
        -Name myHostingUnit `
        -ConnectionName "nutanix" `
        -Network @("{mynetwork-id}{network}")
.INPUTS
    1. Name: Name of Hosting Unit to create
    2. ConnectionName: Name of the Hypervisor connection
    3. Network: Relative path(s) or ID(s) to networks to use
#>

# /*************************************************************************
# * Copyright © 2024. Cloud Software Group, Inc.
# * This file is subject to the license terms contained
# * in the license file that is distributed with this file.
# *************************************************************************/

param(
    [Parameter(mandatory=$true)]
    [string] $Name,
    [Parameter(mandatory=$true)]
    [string] $ConnectionName,
    [string[]] $Network
)
# Enable Citrix PowerShell Cmdlets
Add-PSSnapin -Name "Citrix.Host.Admin.V2","Citrix.MachineCreation.Admin.V2"

# Create Hosting Unit
Write-Verbose "Create-HostingUnit: Creating Hosting Unit"
New-HypHostingUnit `
    -HostingUnitName $Name `
    -HypervisorConnectionName $ConnectionName `
    -Root "/" `
    -Network $Network
