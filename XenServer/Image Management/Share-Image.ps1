<#
.SYNOPSIS
    Shares an image version to another hosting unit.
.DESCRIPTION
    Share-Image.ps1 shares a prepared image to another hosting unit.
    This supports both same-connection sharing and cross-connection (cross host pool) sharing.
    The original version of this script is compatible with Citrix Virtual Apps and Desktops 7 2603.
.INPUTS
    1. DefinitionName: Name of the image definition.
    2. ImageVersionNumber: The version number of the image.
    3. HostingUnitName: Name of the hosting unit to share image.
    4. CustomProperties: Custom properties for the image version spec hosting unit.
       Image version spec hosting unit level properties (when sharing across XenServer host pools):
       - MigrationNetworkUid: The UUID of the XenServer network to use for migrating VM data
         between the source and target host pools during cross-connection image replication.
         This network must be accessible on the target host pool. Required for cross-connection
         sharing. If not specified, cross-connection image sharing will fail.
#>

# /*************************************************************************
# * Copyright © 2024. Cloud Software Group, Inc. All Rights Reserved.
# * This file is subject to the license terms contained
# * in the license file that is distributed with this file.
# *************************************************************************/

param(
    [string]$DefinitionName,
    [int]$ImageVersionNumber,
    [string]$HostingUnitName,
    [Parameter(Mandatory = $false)][string]$CustomProperties
)

# Add Citrix snap-ins
Add-PSSnapin -Name "Citrix.Host.Admin.V2", "Citrix.MachineCreation.Admin.V2"

$preparedSpec = Get-ProvImageVersionSpec -ImageVersionNumber $ImageVersionNumber -ImageDefinitionName $DefinitionName | Where-Object IsPrepared -eq $True

$addParams = @{
    ImageVersionSpecUid = $preparedSpec.ImageVersionSpecUid
    HostingUnitName     = $HostingUnitName
}

# Image version spec hosting unit level custom properties (when sharing across XenServer host pools):
#   - MigrationNetworkUid: UUID of the XenServer network for cross-pool VM migration (required for cross-connection sharing)
# Example:
#   $CustomProperties = '<CustomProperties xmlns="http://schemas.citrix.com/2014/xd/machinecreation" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><Property xsi:type="StringProperty" Name="MigrationNetworkUid" Value="xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx" /></CustomProperties>'
if ($CustomProperties) {
    $addParams["CustomProperties"] = $CustomProperties
}

& Add-ProvImageVersionSpecHostingUnit @addParams
