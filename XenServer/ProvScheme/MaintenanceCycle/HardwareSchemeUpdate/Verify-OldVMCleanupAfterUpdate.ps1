<#
.SYNOPSIS
    Verify that the old VM is cleaned up after a XenServer hardware update.

.DESCRIPTION
    This script demonstrates how to verify that XenServer properly cleans up
    the original VM after a hardware update and that the new VM retains the
    original machine identity.

    WARNING: This script applies a real hardware update to ONE test VM, starting
    immediately. That VM is destroyed and recreated. Use a VM that is not in use.

    During a hardware update on XenServer:
      - The original VM is destroyed.
      - A new VM is created with the updated configuration.
      - Disks are detached from the old VM and re-attached to the new VM.
      - The new VM retains the original VM name and machine identity.
      - The VM UUID changes (it is a different VM on the hypervisor).

    The workflow is:
      1. Record the test VM's UUID before the update.
      2. Apply the hardware update to the test VM only.
      3. Verify the old VM no longer exists on the hypervisor.
      4. Verify the new VM has the original name and machine identity.

.PREREQUISITES
    - The XenServer hosting connection must be configured and accessible.
    - The `XenPluginMCSPowerManaged` feature toggle must be enabled.
    - XenCenter or xe CLI access for VM verification.

.NOTES
    This behavior is unique to XenServer. Other hypervisors (Azure, GCP) modify
    VMs in-place without destroying and recreating them.

    What changes after the update:
      - VM UUID (hypervisor-level identifier)

    What is preserved after the update:
      - VM name (machine catalog name)
      - Machine SID and AD identity
      - All attached disks (VDI UUIDs)
      - Network interface configuration

#>

# /*************************************************************************
# * Copyright © 2026. Cloud Software Group, Inc. All Rights Reserved.
# * This file is subject to the license terms contained
# * in the license file that is distributed with this file.
# *************************************************************************/

Add-PSSnapin -Name "Citrix.Host.Admin.V2","Citrix.MachineCreation.Admin.V2","Citrix.Broker.Admin.V2"

# ============================================================================
# Configuration - update these values for your environment
# ============================================================================
$provisioningSchemeName = "MyXenServerCatalog"
$vmName                 = "MyVM-001"              # Test VM; it will be recreated

$ErrorActionPreference = "Stop"

# ============================================================================
# Step 1 - Record the test VM's UUID before the update
# ============================================================================

$vmBefore = Get-ProvVM -ProvisioningSchemeName $provisioningSchemeName -VMName $vmName
if (-not $vmBefore) { throw "VM '$vmName' not found in '$provisioningSchemeName'." }
$oldUuid = $vmBefore.VMId
Write-Host "Before: $vmName → UUID: $oldUuid"

# ============================================================================
# Step 2 - Create a new scheme version and apply it to the test VM only
# ============================================================================

# Create a new version with updated CPU count
$versionResult = New-ProvSchemeVersion `
    -ProvisioningSchemeName $provisioningSchemeName `
    -CpuCount 4

# Use the version this call created, not the newest one in the catalog
$newVersion = $versionResult.ProvisioningSchemeVersionCreated
Write-Host "New scheme version: $newVersion"

# Target only the test VM. Do not use -AllVMs in a verification script.
$maintenanceCycleId = New-ProvVmHardwareUpdate `
    -ProvisioningSchemeName $provisioningSchemeName `
    -VMName $vmName `
    -StartsNow `
    -MaxDurationInMinutes 120 `
    -ProvisioningSchemeVersion $newVersion

# Wait for the maintenance cycle to reach a final state
$finalStates = "Completed", "Failed", "Cancelled", "Incomplete", "NotProcessed"
Write-Host "`nWaiting for maintenance cycle to complete..."
do {
    Start-Sleep -Seconds 30
    $cycle = Get-ProvVmHardwareUpdate -MaintenanceCycleId $maintenanceCycleId
    Write-Host "  Status: $($cycle.MaintenanceCycleStatus)"
} while ($cycle.MaintenanceCycleStatus -notin $finalStates)

# Only compare when the update actually ran
if ($cycle.MaintenanceCycleStatus -ne "Completed") {
    throw "Maintenance cycle ended as '$($cycle.MaintenanceCycleStatus)'; the update did not run. Check Get-ProvMaintenanceCycleVM."
}

# ============================================================================
# Step 3 - Verify the old VM no longer exists
# ============================================================================

# Check if the old UUID still exists on the hypervisor
# Use xe CLI on the XenServer host:
#   xe vm-list uuid=<old-uuid>
# Expected result: empty (VM no longer exists)

Write-Host "`nVerifying old VM cleanup..."
Write-Host "  $vmName - old UUID $oldUuid should no longer exist on hypervisor"
Write-Host "    Verify: xe vm-list uuid=$oldUuid"

# ============================================================================
# Step 4 - Verify the new VM has the original name and a new UUID
# ============================================================================

Write-Host "`nVerifying new VM..."
$vmAfter = Get-ProvVM -ProvisioningSchemeName $provisioningSchemeName -VMName $vmName

Write-Host "  Final cycle status: $($cycle.MaintenanceCycleStatus)"
Write-Host "  ${vmName}:"
Write-Host "    Old UUID: $oldUuid"
Write-Host "    New UUID: $($vmAfter.VMId)"
Write-Host "    UUID changed: $($oldUuid -ne $vmAfter.VMId)"
Write-Host "    SID preserved: $($vmBefore.ADAccountSid -eq $vmAfter.ADAccountSid)"

if ($oldUuid -eq $vmAfter.VMId) {
    Write-Host "    WARNING: UUID did not change. VM may not have been updated."
}
