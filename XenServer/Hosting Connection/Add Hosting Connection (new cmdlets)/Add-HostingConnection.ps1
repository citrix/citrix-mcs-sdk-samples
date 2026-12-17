<#
.SYNOPSIS
    Creation of a hosting connection and associated resources.
.DESCRIPTION
    Add-HostingConnection.ps1 creates a hosting connection and associated resources.
    The original version of this script is compatible with Citrix Virtual Apps and Desktops (CVAD) 2611 and Citrix DaaS 130.
.INPUTS
    1. ConnectionName: The name for the new hosting connection.
    2. ResourceName: The name for the network resource of the hosting connection.
    3. HypervisorAddress: The https:// address of the hypervisor. Addresses that do not use https:// are rejected.
    4. ZoneUid: The UID that corresponds to the Zone in which the hosting connection is associated.
    5. AdminAddress: The primary DDC address.
    6. UserName: Username for hypervisor access.
    7. Storage: Relative paths or IDs of the storages available on the hypervisor.
    8. Network: Relative paths or IDs of the networks available on the hypervisor.
    9. Root: The relative path or ID of the root available on the hypervisor. Defaults to "/" (pool root).
    10. Metadata: The metadata of the hosting connection.
    11. CustomProperties: The CustomProperties of the hosting connection.
    12. Scope: Administration scopes for the hosting connection.
    13. SslThumbprint: A unique identifier for the certificates of the hypervisor.
    14. UseLocalStorageCaching: Flag to enable IntelliCache (local storage caching).
    15. GpuType: The relative path or ID of the vGPU available on the hypervisor.
.OUTPUTS
    A Hosting Connection and an associated Hosting Unit
.NOTES
    Version      : 1.0.0
    Author       : Citrix Systems, Inc.
.EXAMPLE
    # Create a hosting connection.
    .\Add-HostingConnection.ps1 `
        -ConnectionName "MyConnection" `
        -ResourceName "Myresource" `
        -HypervisorAddress "https://0.0.0.0" `
        -ZoneUid "00000000-0000-0000-0000-000000000000" `
        -AdminAddress "MyDDC.MyDomain.local" `
        -UserName "MyUserName" `
        -Storage "MyStorage.storage", "MyStorage2.storage" `
        -Network "MyNetwork.network" `
        -Root "/" `
        -Metadata @{"Citrix_Orchestration_Hypervisor_Secret_Allow_Edit"="false"}

    # Create a hosting connection with IntelliCache.
    .\Add-HostingConnection.ps1 `
        -ConnectionName "MyConnection" `
        -ResourceName "Myresource" `
        -HypervisorAddress "https://0.0.0.0" `
        -ZoneUid "00000000-0000-0000-0000-000000000000" `
        -AdminAddress "MyDDC.MyDomain.local" `
        -UserName "MyUserName" `
        -Storage "MyStorage.storage", "MyStorage2.storage" `
        -Network "MyNetwork.network" `
        -Root "/" `
        -Metadata @{"Citrix_Orchestration_Hypervisor_Secret_Allow_Edit"="false"} `
        -UseLocalStorageCaching

    # Create a hosting connection with vGPUs.
    .\Add-HostingConnection.ps1 `
        -ConnectionName "MyConnection" `
        -ResourceName "Myresource" `
        -HypervisorAddress "https://0.0.0.0" `
        -ZoneUid "00000000-0000-0000-0000-000000000000" `
        -AdminAddress "MyDDC.MyDomain.local" `
        -UserName "MyUserName" `
        -Storage "MyStorage.storage", "MyStorage2.storage" `
        -Network "MyNetwork.network" `
        -Root "/" `
        -Metadata @{"Citrix_Orchestration_Hypervisor_Secret_Allow_Edit"="false"} `
        -GpuType "MyGpuGroup.gpugroup\MyvGPU.vgputype"

    # Using inventory ID format instead of relative paths
    .\Add-HostingConnection.ps1 `
        -ConnectionName "MyConnection" `
        -ResourceName "Myresource" `
        -HypervisorAddress "https://0.0.0.0" `
        -ZoneUid "00000000-0000-0000-0000-000000000000" `
        -AdminAddress "MyDDC.MyDomain.local" `
        -UserName "MyUserName" `
        -Storage "{storage-id}{storage}" `
        -Network "{network-id}{network}" `
        -Root "{host-id}{host}" `
        -Metadata @{"Citrix_Orchestration_Hypervisor_Secret_Allow_Edit"="false"} `
        -GpuType "{vgpu-id}{vgputype}"
#>

# /*************************************************************************
# * Copyright © 2025. Cloud Software Group, Inc. All Rights Reserved.
# * This file is subject to the license terms contained
# * in the license file that is distributed with this file.
# *************************************************************************/

param(
    [Parameter(mandatory=$true)] [string] $ConnectionName,
    [Parameter(mandatory=$true)] [string] $ResourceName,
    [Parameter(mandatory=$true)] [string] $HypervisorAddress,
    [Parameter(mandatory=$true)] [guid] $ZoneUid,
    [string] $AdminAddress = $null,
    [Parameter(mandatory=$true)] [string] $UserName,
    [string[]] $Storage = $null,
    [string[]] $Network = $null,
    [string] $Root = "/",
    [string] $SslThumbprint = "",
    [string] $CustomProperties = "",
    [hashtable] $Metadata = @{},
    [string[]] $Scope = @(),
    [string[]] $AvailabilityZone = @(),
    [switch] $UseLocalStorageCaching = $false,
    [string] $GpuType = $null
)

# Reject any hypervisor address that is not https://. Over http:// the XenServer pool credentials of the
# hosting connection would be sent unencrypted.
foreach ($address in @($HypervisorAddress)) {
    $uri = $null
    if ([string]::IsNullOrEmpty($address) -or -not [System.Uri]::TryCreate($address, [System.UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -ne [System.Uri]::UriSchemeHttps) {
        throw "HypervisorAddress '$address' must be an https:// URL. Over http:// the XenServer pool credentials would be sent unencrypted."
    }
}

# Enable Citrix PowerShell Cmdlets
Add-PSSnapin citrix*

# Convert the inputs into array formats.
$Storage = @($Storage)
$Network = @($Network)
$AvailabilityZone = @($AvailabilityZone)

########################################
# Step 1: Create a Hosting Connection. #
########################################
Write-Output "Step 1: Create a Hosting Connection."

# Build the secure password
$SecurePassword = Read-Host "Please enter the password of $UserName to connect to the hypervisor" -AsSecureString

# Configure the parameters for New-HypHypervisorConnection.
$newHypConnectionParameters = @{
    HypervisorConnectionName = $ConnectionName
    PluginFactoryName        = "XenFactory"
    HypervisorAddress        = $HypervisorAddress
    UserName                 = $UserName
    SecurePassword           = $SecurePassword
    ZoneUid                  = $ZoneUid
    Scope                    = $Scope
}

if ($AdminAddress) { $newHypConnectionParameters['AdminAddress'] = $AdminAddress }
if ($SslThumbprint) { $newHypConnectionParameters['SslThumbprint'] = $SslThumbprint }
if ($CustomProperties) { $newHypConnectionParameters['CustomProperties'] = $CustomProperties }
if ($Metadata -and $Metadata.Count -gt 0) { $newHypConnectionParameters['Metadata'] = $Metadata }

# Create the hosting connection
$connection = New-HypHypervisorConnection @newHypConnectionParameters

# Configure the common parameters for New-BrokerHypervisorConnection.
$newBrokerHypervisorConnectionParameters = @{
    HypHypervisorConnectionUid = $connection.HypervisorConnectionUid
}
if ($AdminAddress) { $newBrokerHypervisorConnectionParameters['AdminAddress'] = $AdminAddress }

# Create a broker hypervisor connection
try { & New-BrokerHypervisorConnection @newBrokerHypervisorConnectionParameters }
catch {
    Write-Output $_
    exit
}

######################################
# Step 2: Create a Network Resource. #
######################################
Write-Output "Step 2: Create a Network Resource."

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
