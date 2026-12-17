<#
.SYNOPSIS
    Update high-availability servers of an existing hosting connection.
.DESCRIPTION
    The `Update-HighAvailabilityServer` script is designed to update high-availability servers of an existing hosting connection.
    The original version of this script is compatible with Citrix Virtual Apps and Desktops 7 2203 Long Term Service Release (LTSR).
.INPUTS
    1. ConnectionName: The name of the hosting connection to update.
    2. HypervisorAddress: The https:// addresses of the XenServer pool members. Addresses that do not
       use https:// are rejected, because the pool credentials would be sent unencrypted.
.OUTPUTS
    N/A
.NOTES
    Version      : 1.0.0
    Author       : Citrix Systems, Inc.
.EXAMPLE
    .\Update-HighAvailabilityServer `
        -ConnectionName "MyConnection" `
        -HypervisorAddress "https://88.88.88.88","https://88.88.88.89"
#>

# /*************************************************************************
# * Copyright © 2024. Cloud Software Group, Inc. All Rights Reserved.
# * This file is subject to the license terms contained
# * in the license file that is distributed with this file.
# *************************************************************************/

param(
    [string] $ConnectionName,
    [string[]] $HypervisorAddress
)

# Enable Citrix PowerShell Cmdlets
Add-PSSnapin citrix*


# Convert the input to arrays
$HypervisorAddress = @($HypervisorAddress)

if ($HypervisorAddress.Count -eq 0) {
    throw "Specify at least one https:// address with -HypervisorAddress."
}

# Reject any hypervisor address that is not https://. Over http:// the XenServer pool credentials of the
# hosting connection would be sent unencrypted.
foreach ($address in @($HypervisorAddress)) {
    $uri = $null
    if ([string]::IsNullOrEmpty($address) -or -not [System.Uri]::TryCreate($address, [System.UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -ne [System.Uri]::UriSchemeHttps) {
        throw "HypervisorAddress '$address' must be an https:// URL. Over http:// the XenServer pool credentials would be sent unencrypted."
    }
}

# Configure the Literal Path of the connection
$literalPath = @("XDHyp:\Connections\" + $ConnectionName)

#############################################
# Step 1: Update High-Availability Servers. #
#############################################
Set-Item -LiteralPath $literalPath -HypervisorAddress $HypervisorAddress
