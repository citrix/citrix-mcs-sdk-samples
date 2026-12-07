<#
.SYNOPSIS
    Creates a provisioning scheme by a prepared image.
.DESCRIPTION
    Create-ProvScheme.ps1 creates a provisioning scheme by a prepared image.
    The original version of this script is compatible with Citrix Virtual Apps and Desktops 7 2511.
.INPUTS
    1. ProvisioningSchemeName: Name of the new provisioning scheme.
    2. HostingUnitName: Name of the hosting unit used.
    3. IdentityPoolName: Name of the Identity Pool used.
    4. ageDefinitionName: Name of the image definition used to retrieve the prepared image version.
    5. ImageVersionNumber: The version number of the image.
    6. CustomProperties: Specific properties for the hosting infrastructure.
    7. NetworkMapping: Specifies how the attached NICs are mapped to networks.
    8. VMCpuCount: Number of vCPUs.
    9. VMMemoryMB: Memory size in MB.
    10. InitialBatchSizeHint: The number of initial VMs that will be added to the MCS catalog.
    11. Scope: Administration scopes for the identity pool.
    12. CleanOnBoot: Reset VMs to initial state on start.
    13. AdminAddress: The primary DDC address.
    14. UseFullDiskCloneProvisioning: This flag enables the use of Full Clone provisioning.
    15. UseWriteBackCache: A flag to enable the Write-Back Cache feature. This should be set to True to enable the Write-Back Cache.
    16. WriteBackCacheDiskSize: Specifies the disk size of the Write-Back Cache.
    17. WriteBackCacheMemorySize: Defines the memory size of the Write-Back Cache.
    18. WriteBackCacheDriveLetter: Assigns the drive letter for the Write-Back Cache disk.
#>

# /*************************************************************************
# * Copyright © 2024. Cloud Software Group, Inc. All Rights Reserved.
# * This file is subject to the license terms contained
# * in the license file that is distributed with this file.
# *************************************************************************/

param(
    [string] $ProvisioningSchemeName,
    [string] $HostingUnitName,
    [string] $IdentityPoolName,
    [string] $ImageDefinitionName,
    [int] $ImageVersionNumber,
    [string] $CustomProperties,
    [hashtable] $NetworkMapping,
    [string] $VMCpuCount,
    [string] $VMMemoryMB,
    [string] $InitialBatchSizeHint,
    [string[]] $Scope,
    [switch] $CleanOnBoot = $false,
    [string] $AdminAddress = $null,
    [switch] $UseFullDiskCloneProvisioning = $false,
    [switch] $UseWriteBackCache = $false,
    [int] $WriteBackCacheDiskSize,
    [int] $WriteBackCacheMemorySize,
    [string] $WriteBackCacheDriveLetter
)

# Enable Citrix PowerShell Cmdlets
Add-PSSnapin -Name "Citrix.Host.Admin.V2","Citrix.MachineCreation.Admin.V2"

$ScopeArray = @()
foreach ($scopeItem in $Scope) {
    $ScopeArray += $scopeItem
}

$prepedSpec = Get-ProvImageVersionSpec -ImageVersionNumber $ImageVersionNumber -ImageDefinitionName $ImageDefinitionName | Where-Object IsPrepared -eq $True

#####################################
# Step 1: Create the ProvScheme #
#####################################

$createdProvScheme = New-ProvScheme -ImageVersionSpecUid $prepedSpec.ImageVersionSpecUid `
    -CleanOnBoot:$CleanOnBoot `
    -ProvisioningSchemeName $ProvisioningSchemeName `
    -HostingUnitName $HostingUnitName `
    -IdentityPoolName $IdentityPoolName `
    -InitialBatchSizeHint $InitialBatchSizeHint `
    -NetworkMapping $NetworkMapping `
    -CustomProperties $CustomProperties `
    -VMCpuCount $VMCpuCount `
    -VMMemoryMB $VMMemoryMB `
    -UseFullDiskCloneProvisioning:$UseFullDiskCloneProvisioning `
    -UseWriteBackCache:$UseWriteBackCache `
    -WriteBackCacheDiskSize $WriteBackCacheDiskSize `
    -WriteBackCacheMemorySize $WriteBackCacheMemorySize `
    -WriteBackCacheDriveLetter $WriteBackCacheDriveLetter `
    -Scope $ScopeArray `
    -RunAsynchronously

# Monitor the provtask until the task finishes.
$provTask = Get-ProvTask -TaskId $createdProvScheme.TaskId

while ($provTask.Active -eq $true) {
    Start-Sleep -Seconds 5
    $provTask = Get-ProvTask -TaskId $createdProvScheme.TaskId
}
