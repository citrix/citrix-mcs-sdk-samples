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
    5. Root: The relative path or ID of the root available on the hypervisor. Defaults to "/" (pool root).
    6. AdminAddress: The primary DDC address.
    7. AvailabilityZone: The availability zone for the hosting unit.
    8. UseLocalStorageCaching: Flag to enable IntelliCache (local storage caching).
    9. GpuType: The relative path or ID of the vGPU available on the hypervisor.
.OUTPUTS
    A Hosting Unit
.NOTES
    Version      : 1.0.0
    Author       : Citrix Systems, Inc.
.EXAMPLE
    # Create a hosting unit.
    .\Add-HostingUnit.ps1 `
        -ConnectionName "MyConnection" `
        -ResourceName "Myresource" `
        -Storage "MyStorage.storage", "MyStorage2.storage" `
        -Network "MyNetwork.network" `
        -Root "/" `
        -AdminAddress "MyDDC.MyDomain.local"

    # Create a hosting unit with IntelliCache.
    .\Add-HostingUnit.ps1 `
        -ConnectionName "MyConnection" `
        -ResourceName "Myresource" `
        -Storage "MyStorage.storage", "MyStorage2.storage" `
        -Network "MyNetwork.network" `
        -Root "/" `
        -AdminAddress "MyDDC.MyDomain.local" `
        -UseLocalStorageCaching

    # Create a hosting unit with vGPUs.
    .\Add-HostingUnit.ps1 `
        -ConnectionName "MyConnection" `
        -ResourceName "Myresource" `
        -Storage "MyStorage.storage", "MyStorage2.storage" `
        -Network "MyNetwork.network" `
        -Root "/" `
        -AdminAddress "MyDDC.MyDomain.local" `
        -GpuType "MyGpuGroup.gpugroup\MyvGPU.vgputype"

    # Using inventory ID format instead of relative paths
    .\Add-HostingUnit.ps1 `
        -ConnectionName "MyConnection" `
        -ResourceName "Myresource" `
        -Storage "{storage-id}{storage}" `
        -Network "{network-id}{network}" `
        -Root "{host-id}{host}" `
        -AdminAddress "MyDDC.MyDomain.local" `
        -GpuType "{vgpu-id}{vgputype}"
#>

param(
    [Parameter(mandatory=$true)] [string] $ConnectionName,
    [Parameter(mandatory=$true)] [string] $ResourceName,
    [string[]] $Storage = $null,
    [string[]] $Network = $null,
    [string] $Root = "/",
    [string] $AdminAddress = $null,
    [string[]] $AvailabilityZone = @(),
    [switch] $UseLocalStorageCaching = $false,
    [string] $GpuType = $null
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
    # Scope auto-discovery to Root to exclude storage/networks from other pools/hosts.
    # Root may be "/", "\", empty, or a relative path using / or \ separators.
    $discoveryPath = if ([string]::IsNullOrEmpty($Root) -or $Root -match '^[/\\]+$') {
        $connectionPath                                                       # "/" "\" "" → full connection scope
    } else {
        "$connectionPath\" + ($Root.TrimStart('/', '\') -replace '/', '\')   # normalize slashes
    }

    if (!$Storage) {
        # Auto-discover storage within Root.
        $Storage = @(Get-ChildItem $discoveryPath -Recurse | Where-Object { $_.FullName -like "*.storage" } |
            Select-Object -ExpandProperty ObjectPath |
            ForEach-Object { $_ -replace [regex]::Escape("XDHyp:\Connections\$ConnectionName"), "" })
    }

    if (!$Network) {
        # Auto-discover network within Root.
        $Network = @(Get-ChildItem $discoveryPath -Recurse | Where-Object { $_.FullName -like "*.network" } |
            Select-Object -ExpandProperty ObjectPath |
            ForEach-Object { $_ -replace [regex]::Escape("XDHyp:\Connections\$ConnectionName"), "" })
    }
}

# Build the parameters for New-HypHostingUnit.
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
if ($UseLocalStorageCaching) { $newHypHostingUnitParams['UseLocalStorageCaching'] = $true }
if ($GpuType) { $newHypHostingUnitParams['GpuType'] = $GpuType }
if ($AvailabilityZone) { $newHypHostingUnitParams['AvailabilityZone'] = $AvailabilityZone }

# Create the hosting unit.
try { & New-HypHostingUnit @newHypHostingUnitParams }
catch {
    Write-Output $_
    exit
}
