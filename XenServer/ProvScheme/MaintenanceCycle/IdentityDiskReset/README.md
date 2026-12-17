# Maintenance Cycle — Identity Disk Reset (XenServer)

Scripts for creating and querying Identity Disk Reset maintenance cycles on XenServer. For common operations (cancel, delete, restart, update), see [Common](../Common/).

## Create a Maintenance Cycle

Creates an Identity Disk Reset maintenance cycle for all VMs or a specific list.

> **Important:** Before creating the maintenance cycle, repair the identity information using `Repair-AcctIdentity`. The repair sets a new AD machine password immediately, but the VMs keep the old one until the cycle resets their identity disk. Run the repair as close to the scheduled start as possible, and scope it to exactly the VMs the cycle resets.

**Required parameters:**
- `ProvisioningSchemeName`
- `ScheduledStartTimeInUTC`
- `-AllVMs` or `-VMName`

**Optional parameters:**
- `MaintenanceCycleDescription`
- `MaxDurationInMinutes`
- `PurgeDBAfterInDays`
- `SessionWarningTimeInMinutes`
- `SessionWarningLogOffTitle`
- `SessionWarningLogOffMessage`

```powershell
# Repair identity first, scoped to the catalog being reset
Get-ProvVm -ProvisioningSchemeName $provisioningSchemeName -MaxRecordCount ([int]::MaxValue) | Repair-AcctIdentity -Target IdentityInfo

# For all VMs
New-ProvMaintenanceCycle -AllVMs `
  -ProvisioningSchemeName $provisioningSchemeName `
  -ScheduledStartTimeInUTC $startTime `
  -Operation ResetIDDisk

# For specific VMs. Narrow the repair above to the same VMs so that
# only they get a new AD password:
#   $vmNames | ForEach-Object { Get-ProvVm -ProvisioningSchemeName $provisioningSchemeName -VMName $_ } |
#     Repair-AcctIdentity -Target IdentityInfo
New-ProvMaintenanceCycle -VMName $vmNames `
  -ProvisioningSchemeName $provisioningSchemeName `
  -ScheduledStartTimeInUTC $startTime `
  -Operation ResetIDDisk
```

See [Create-MaintenanceCycle.ps1](./Create-MaintenanceCycle.ps1)

## Get Maintenance Cycle

Retrieves maintenance cycle details with optional filters.

**Optional filter parameters:**
- `MaintenanceCycleId`
- `ProvisioningSchemeUid`
- `ProvisioningSchemeName`

```powershell
Get-ProvMaintenanceCycle -MaintenanceCycleId $maintenanceCycleId
```

See [Get-MaintenanceCycle.ps1](./Get-MaintenanceCycle.ps1)

## Get Maintenance Cycle VM Instances

Retrieves per-VM status for a maintenance cycle.

**Optional filter parameters:**
- `MaintenanceCycleId`
- `VirtualMachineSid`
- `MaintenanceOperation`
- `MaintenanceStatus`

```powershell
Get-ProvMaintenanceCycleVM -MaintenanceCycleId $maintenanceCycleId -MaintenanceOperation ResetIDDisk
```

See [Get-MaintenanceCycleVM.ps1](./Get-MaintenanceCycleVM.ps1)
