<#
.SYNOPSIS
    Delete an existing Hosting Connection.
.DESCRIPTION
    This powershell script deletes an existing Hosting Connection AND removes any Hosting Units under the Connection.
    The original version of this script is compatible with Citrix DaaS 130 and Citrix Virtual Apps and Desktops (CVAD) 2611.
.EXAMPLE
    .\Remove-HostingConnection.ps1 -ConnectionName "myDemoConnection"
.INPUTS
    1. ConnectionName: Name of the hosting connection to be removed
#>

# /*************************************************************************
# * Copyright © 2024. Cloud Software Group, Inc.
# * This file is subject to the license terms contained
# * in the license file that is distributed with this file.
# *************************************************************************/

param(
    [Parameter(mandatory=$true)]
    [string] $ConnectionName
)

# Enable Citrix PowerShell Cmdlets
Add-PSSnapin -Name "Citrix.Host.Admin.V2","Citrix.MachineCreation.Admin.V2"

Write-Verbose "Remove-HostingConnection: Finding all Hosting Units under this connection"

# Step 1: Remove hosting units under this connection
Get-HypHostingUnit -HypervisorConnectionName $ConnectionName | ForEach-Object {
    Write-Verbose "Remove-HostingConnection: Deleting Hosting Unit: $($_.HostingUnitName)"
    Remove-HypHostingUnit -HostingUnitName $_.HostingUnitName
}

# Step 2: Remove broker connection
Write-Verbose "Remove-HostingConnection: Removing the BrokerHypervisorConnection object"
try { Remove-BrokerHypervisorConnection -Name $ConnectionName -ErrorAction Stop }
catch {
    Write-Error $_
    exit
}

# Step 3: Remove host service connection
Write-Verbose "Remove-HostingConnection: Removing the Hosting Connection item"
Remove-HypHypervisorConnection -HypervisorConnectionName $ConnectionName
