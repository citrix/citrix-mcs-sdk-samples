<#
.SYNOPSIS
    Deletion of a hosting connection and associated resources.
.DESCRIPTION
    Remove-HostingConnection.ps1 deletes a hosting connection and associated resources.
    The original version of this script is compatible with Citrix Virtual Apps and Desktops (CVAD) 2611 and Citrix DaaS 130.
.INPUTS
    1. ConnectionName: The name of the hosting connection to be deleted.
    2. AdminAddress: The primary DDC address.
.OUTPUTS
    N/A
.NOTES
    Version      : 1.0.0
    Author       : Citrix Systems, Inc.
.EXAMPLE
    .\Remove-HostingConnection.ps1 `
        -ConnectionName "MyConnection" `
        -AdminAddress "MyDDC.MyDomain.local"
#>

# /*************************************************************************
# * Copyright © 2025. Cloud Software Group, Inc. All Rights Reserved.
# * This file is subject to the license terms contained
# * in the license file that is distributed with this file.
# *************************************************************************/

param(
    [Parameter(mandatory=$true)] [string] $ConnectionName,
    [string] $AdminAddress = $null
)

Add-PSSnapin citrix*

##########################################################
# Step 1: Remove the Resources of the Hosting Connection #
##########################################################
Write-Output "Step 1: Remove the Resources of the Hosting Connection."

# Configure the common parameters for Get-HypHostingUnit.
$getHypHostingUnitParameters = @{
    HypervisorConnectionName = $ConnectionName
}

# If operating in an On-Prem environment, configure the AdminAddress.
if ($AdminAddress) { $getHypHostingUnitParameters['AdminAddress'] = $AdminAddress }

# Remove the Resources of the Hosting Connection
Get-HypHostingUnit @getHypHostingUnitParameters | ForEach-Object {
    # Configure the common parameters for Remove-HypHostingUnit.
    $removeHypHostingUnitParameters = @{
        HostingUnitName = $_.HostingUnitName
    }

    # If operating in an On-Prem environment, configure the AdminAddress.
    if ($AdminAddress) { $removeHypHostingUnitParameters['AdminAddress'] = $AdminAddress }

    # Remove the Hosting Unit.
    Remove-HypHostingUnit @removeHypHostingUnitParameters
}

#########################################
# Step 2: Remove the Hosting Connection #
#########################################
Write-Output "Step 2: Remove the Hosting Connection."

# Configure the common parameters for Remove-BrokerHypervisorConnection.
$removeBrokerHypervisorConnectionParameters = @{
    Name = $ConnectionName
}

# If operating in an On-Prem environment, configure the AdminAddress.
if ($AdminAddress) { $removeBrokerHypervisorConnectionParameters['AdminAddress'] = $AdminAddress }

# Remove the Broker Hypervisor Connection.
try { & Remove-BrokerHypervisorConnection @removeBrokerHypervisorConnectionParameters }
catch {
    Write-Output $_
    exit
}

# Configure the common parameters for Remove-HypHypervisorConnection.
$removeHypHypervisorConnectionParameters = @{
    HypervisorConnectionName = $ConnectionName
}

# If operating in an On-Prem environment, configure the AdminAddress.
if ($AdminAddress) { $removeHypHypervisorConnectionParameters['AdminAddress'] = $AdminAddress }

# Remove the Host Service Hypervisor Connection.
Remove-HypHypervisorConnection @removeHypHypervisorConnectionParameters
