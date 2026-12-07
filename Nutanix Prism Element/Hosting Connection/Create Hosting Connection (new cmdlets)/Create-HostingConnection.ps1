<#
.SYNOPSIS
    Create a new Hosting Connection
.DESCRIPTION
    This powershell script creates a new Hosting Connection.
    NOTE: It does not create a Hosting Unit and it's associated resources, refer to the Create-HostingUnit.ps1 script
    The original version of this script is compatible with Citrix DaaS 130 and Citrix Virtual Apps and Desktops (CVAD) 2611.
.EXAMPLE
    # Standard Nutanix AHV connection (default PluginId)
    .\Create-HostingConnection.ps1 `
        -ConnectionName "myDemoConnection" `
        -HypervisorAddress "https://myhypervisor.com" `
        -UserName "myUserName" `
        -ZoneUid "00000000-0000-0000-0000-000000000000" `
        -PluginId "AcropolisFactory"

    # Nutanix AHV DRaaS connection
    .\Create-HostingConnection.ps1 `
        -ConnectionName "myDemoConnection" `
        -HypervisorAddress "https://myhypervisor.com" `
        -UserName "myUserName" `
        -ZoneUid "00000000-0000-0000-0000-000000000000" `
        -PluginId "AcropolisXIFactory"
.INPUTS
    1. ConnectionName: Name of the connection
    2. UserName: Username of the account on hypervisor
    3. ZoneUid: UID of the zone where the hosting connection will be created
    4. HypervisorAddress: The IP address of the hypervisor
    5. Scope: Administration scopes for connection
    6. PluginId: Name of the plugin factory (default value "AcropolisFactory")
        - Other possible values: "AcropolisHypervisorPCFactory" for Nutanix AHV PC, "AcropolisXIFactory" for Nutanix AHV DRaaS
#>

# /*************************************************************************
# * Copyright © 2024. Cloud Software Group, Inc.
# * This file is subject to the license terms contained
# * in the license file that is distributed with this file.
# *************************************************************************/

param(
    [Parameter(mandatory=$true)]
    [string] $ConnectionName,
    [Parameter(mandatory=$true)]
    [string] $UserName,
    [Parameter(mandatory=$true)]
    [guid] $ZoneUid,
    [Parameter(mandatory=$true)]
    [string] $HypervisorAddress,
    [string[]] $Scope = @(),
    [string] $PluginId = "AcropolisFactory"
)

# Enable Citrix PowerShell Cmdlets
Add-PSSnapin -Name "Citrix.Host.Admin.V2","Citrix.MachineCreation.Admin.V2"

Write-Verbose "Create-HostingConnection: Creating a Hosting Connection."

$SecurePass = Read-Host "Enter the password for the user $($UserName)" -AsSecureString

# Create an item for the new hosting connection
$connection = New-HypHypervisorConnection `
    -HypervisorConnectionName $ConnectionName `
    -PluginFactoryName $PluginId `
    -HypervisorAddress $HypervisorAddress `
    -UserName $UserName `
    -SecurePassword $SecurePass `
    -ZoneUid $ZoneUid `
    -Scope $Scope

# Create a broker hypervisor connection
try { New-BrokerHypervisorConnection -HypHypervisorConnectionUid $connection.HypervisorConnectionUid }
catch {
    Write-Error $_
    exit
}
