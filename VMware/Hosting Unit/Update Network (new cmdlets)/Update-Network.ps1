<#
.SYNOPSIS
    Update the networks of an existing hosting unit.
.DESCRIPTION
    The `Update-Network.ps1` script is designed to update the networks of an existing hosting unit.
    The original version of this script is compatible with Citrix Virtual Apps and Desktops (CVAD) 2611 and Citrix DaaS 130.
.INPUTS
    1. ConnectionName: The name of the hosting connection associated with the networks.
    2. HostingUnitName: The name of the hosting unit from which the networks will be updated.
    3. Network: The relative paths or IDs of the networks of the hosting unit to be updated.
    4. AdminAddress: The primary DDC address.
.OUTPUTS
    N/A
.NOTES
    Version      : 1.0.0
    Author       : Citrix Systems, Inc.
.EXAMPLE
    .\Update-Network.ps1 `
        -ConnectionName "MyConnection" `
        -HostingUnitName "MyHostingUnit" `
        -Network "\Datacenter.datacenter\0.0.0.0.computeresource\MyNetwork1.network", "\Datacenter.datacenter\0.0.0.0.computeresource\MyNetwork2.network" `
        -AdminAddress "MyDDC.MyDomain.local"
.EXAMPLE
    # Using inventory ID format instead of relative paths
    .\Update-Network.ps1 `
        -ConnectionName "MyConnection" `
        -HostingUnitName "MyHostingUnit" `
        -Network "{network-id}{network}" `
        -AdminAddress "MyDDC.MyDomain.local"
#>

# /*************************************************************************
# * Copyright © 2025. Cloud Software Group, Inc. All Rights Reserved.
# * This file is subject to the license terms contained
# * in the license file that is distributed with this file.
# *************************************************************************/

param(
    [Parameter(mandatory=$true)] [string] $ConnectionName,
    [Parameter(mandatory=$true)] [string] $HostingUnitName,
    [string[]] $Network = $null,
    [string] $AdminAddress = $null
)

# Enable Citrix PowerShell Cmdlets.
Add-PSSnapin citrix*

# Convert the inputs into array formats.
$Network = @($Network)

###################################################
# Step 1: Update the Networks of the Hosting Unit #
###################################################
Write-Output "Step 1: Update the Networks of the Hosting Unit."

# Configure the Hosting Connection Path (used for auto-discovery only).
$connectionPath = "XDHyp:\Connections\$ConnectionName"

# If Network is not specified, auto-discover — scoped to the existing hosting unit's root.
if (!$Network) {
    $getHypParams = @{ HostingUnitName = $HostingUnitName; ErrorAction = 'Stop' }
    if ($AdminAddress) { $getHypParams['AdminAddress'] = $AdminAddress }
    $hostingUnit = Get-HypHostingUnit @getHypParams
    $rootPath    = $hostingUnit.RootPath
    $discoveryPath = if ([string]::IsNullOrEmpty($rootPath) -or $rootPath -match '^[/\\]+$') {
        $connectionPath
    } elseif ($rootPath -match '^\{') {
        $connectionPath
    } else {
        "$connectionPath\" + ($rootPath.TrimStart('/', '\') -replace '/', '\')
    }
    $Network = @(Get-ChildItem $discoveryPath -Recurse | Where-Object { $_.FullName -like "*.network" } |
        Select-Object -ExpandProperty ObjectPath |
        ForEach-Object { $_ -replace [regex]::Escape("XDHyp:\Connections\$ConnectionName"), "" })
}

# Build parameters for Set-HypHostingUnit
$setHostingUnitParams = @{
    HostingUnitName = $HostingUnitName
    Network         = $Network
}
if ($AdminAddress) {
    $setHostingUnitParams['AdminAddress'] = $AdminAddress
}

Set-HypHostingUnit @setHostingUnitParams
