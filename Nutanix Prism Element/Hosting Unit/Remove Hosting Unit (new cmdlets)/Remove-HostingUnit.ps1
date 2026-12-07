<#
.SYNOPSIS
    Remove an existing Hosting Unit.
.DESCRIPTION
    This powershell script removes a Hosting Unit.
    The original version of this script is compatible with Citrix Virtual Apps and Desktops (CVAD) 2611 and Citrix DaaS 130.
.EXAMPLE
    .\Remove-HostingUnit.ps1 -Name myHostingUnit
.INPUTS
    1. Name: Name of Hosting Unit to delete
#>

# /*************************************************************************
# * Copyright © 2024. Cloud Software Group, Inc.
# * This file is subject to the license terms contained
# * in the license file that is distributed with this file.
# *************************************************************************/

param(
    [Parameter(mandatory=$true)]
    [string] $Name
)
# Enable Citrix PowerShell Cmdlets
Add-PSSnapin -Name "Citrix.Host.Admin.V2","Citrix.MachineCreation.Admin.V2"

# Remove Hosting Unit
Write-Verbose "Remove-HostingUnit: Removing Hosting Unit: $($Name)"
Remove-HypHostingUnit -HostingUnitName $Name
