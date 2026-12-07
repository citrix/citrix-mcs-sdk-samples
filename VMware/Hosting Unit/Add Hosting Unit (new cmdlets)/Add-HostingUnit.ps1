<#
.SYNOPSIS
    Creation of a hosting unit.
.DESCRIPTION
    The `Add-HostingUnit.ps1` script facilitates the creation of a hosting unit.
    The original version of this script is compatible with Citrix Virtual Apps and Desktops (CVAD) 2611 and Citrix DaaS 130.
.INPUTS
    1. ConnectionName: The name for the new hosting connection.
    2. ResourceName: The name for the network resource of the hosting connection.
    3. Storage: Relative paths or IDs of the storages available on the hypervisor.
    4. Network: Relative paths or IDs of the networks available on the hypervisor.
    5. Root: The relative path or ID of the root available on the hypervisor.
    6. AdminAddress: The primary DDC address.
.OUTPUTS
    A Hosting Unit
.NOTES
    Version      : 1.0.0
    Author       : Citrix Systems, Inc.
.EXAMPLE
    .\Add-HostingUnit.ps1 `
        -ConnectionName "MyConnection" `
        -ResourceName "Myresource" `
        -Storage "\Datacenter.datacenter\0.0.0.0.computeresource\MyStorage.storage", "\Datacenter.datacenter\0.0.0.0.computeresource\MyStorage2.storage" `
        -Network "\Datacenter.datacenter\0.0.0.0.computeresource\VM Network.network" `
        -Root "\Datacenter.datacenter\0.0.0.0.computeresource" `
        -AdminAddress "MyDDC.MyDomain.local"
.EXAMPLE
    # Using inventory ID format instead of relative paths
    .\Add-HostingUnit.ps1 `
        -ConnectionName "MyConnection" `
        -ResourceName "Myresource" `
        -Storage "{storage-id}{storage}" `
        -Network "{network-id}{network}" `
        -Root "{cluster-id}{computeresource}" `
        -AdminAddress "MyDDC.MyDomain.local"
#>

param(
    [Parameter(mandatory=$true)] [string] $ConnectionName,
    [Parameter(mandatory=$true)] [string] $ResourceName,
    [string[]] $Storage = $null,
    [string[]] $Network = $null,
    [string] $Root = "/",
    [string] $AdminAddress = $null,
    [string[]] $AvailabilityZone = @()
)

# /*************************************************************************
# * Copyright © 2025. Cloud Software Group, Inc. All Rights Reserved.
# * This file is subject to the license terms contained
# * in the license file that is distributed with this file.
# *************************************************************************/

# Enable Citrix PowerShell Cmdlets
Add-PSSnapin citrix*

# Convert the inputs into array formats.
$Storage = @($Storage)
$Network = @($Network)
$AvailabilityZone = @($AvailabilityZone)

######################################
# Step 1: Create a Network Resource. #
######################################
Write-Output "Step 1: Create a Network Resource."

# Configure the Hosting Connection Path (used for auto-discovery only).
$connectionPath = "XDHyp:\Connections\$ConnectionName"

# When -Root is an inventory ID ({id}{type}), auto-discovery of Storage/Network is not supported
# because the ID cannot be used as a browseable XDHyp:\ path. Supply both explicitly.
if ($Root -match '^\{') {
    if (!$Network) { throw "-Network must be provided explicitly when -Root is in inventory ID format (e.g. -Network `"{network-id}{network}`")." }
    if (!$Storage) { throw "-Storage must be provided explicitly when -Root is in inventory ID format (e.g. -Storage `"{storage-id}{storage}`")." }
} else {
    # Scope auto-discovery to Root to exclude storage/networks from other datacenters/clusters.
    # Root may be "/", "\", empty, or a relative path using / or \ separators.
    $discoveryPath = if ([string]::IsNullOrEmpty($Root) -or $Root -match '^[/\\]+$') {
        $connectionPath                                                       # "/" "\" "" → full connection scope
    } else {
        "$connectionPath\" + ($Root.TrimStart('/', '\') -replace '/', '\')   # normalize slashes
    }

    if (!$Storage) {
        # Select all storages within Root.
        $Storage = @(Get-ChildItem $discoveryPath -Recurse | Where-Object { $_.FullName -like "*.storage" } |
            Select-Object -ExpandProperty ObjectPath |
            ForEach-Object { $_ -replace [regex]::Escape("XDHyp:\Connections\$ConnectionName"), "" })
    }

    if (!$Network) {
        # Select all networks within Root.
        $Network = @(Get-ChildItem $discoveryPath -Recurse | Where-Object { $_.FullName -like "*.network" } |
            Select-Object -ExpandProperty ObjectPath |
            ForEach-Object { $_ -replace [regex]::Escape("XDHyp:\Connections\$ConnectionName"), "" })
    }
}

# Configure the parameters for New-HypHostingUnit.
$newHypHostingUnitParams = @{
    HostingUnitName          = $ResourceName
    HypervisorConnectionName = $ConnectionName
    Root                     = $Root
    Network                  = $Network
}
if ($Storage) {
    $newHypHostingUnitParams['Storage']    = $Storage
    $newHypHostingUnitParams['WbcStorage'] = $Storage
}
if ($AdminAddress) { $newHypHostingUnitParams['AdminAddress'] = $AdminAddress }

# If AvailabilityZone is specified, configure the AvailabilityZone.
if ($AvailabilityZone) { $newHypHostingUnitParams['AvailabilityZone'] = $AvailabilityZone }

# Create the hosting unit.
try { & New-HypHostingUnit @newHypHostingUnitParams }
catch {
    Write-Output $_
    exit
}
