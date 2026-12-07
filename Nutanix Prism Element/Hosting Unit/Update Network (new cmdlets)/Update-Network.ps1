<#
.SYNOPSIS
    Update the network(s) for an existing Hosting Unit
.DESCRIPTION
    Replace the list of networks for an existing Hosting Unit with an updated list.
    Accepts relative paths or IDs directly for the Network parameter.
    The original version of this script is compatible with Citrix Virtual Apps and Desktops (CVAD) 2611 and Citrix DaaS 130.
.EXAMPLE
    # Update using a relative path
    .\Update-Network.ps1 -Name myHostingUnit -Network @("mynetwork.network")

.EXAMPLE
    # Update using inventory ID format
    .\Update-Network.ps1 -Name myHostingUnit -Network @("{network-id}{network}")
.INPUTS
    1. Name: Name of Hosting Unit to update
    2. Network: List of updated relative path(s) or ID(s) to assign to the Hosting Unit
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
    [string[]] $Network
)
# Enable Citrix PowerShell Cmdlets
Add-PSSnapin -Name "Citrix.Host.Admin.V2","Citrix.MachineCreation.Admin.V2"

# Make changes
Write-Verbose "Edit-HostingUnit: Editing Hosting Unit"
Set-HypHostingUnit -HostingUnitName $Name -Network $Network
