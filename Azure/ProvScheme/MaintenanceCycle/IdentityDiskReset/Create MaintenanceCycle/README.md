# Create Maintenance Cycle
To create a Maintenance Cycle for Identity Disk Reset, the following parameters are required:
- `ProvisioningSchemeName`
- `StartTimeForMaintenanceCycle`
- `Operation`

The following parameters are optional
- `Description` 
- `MaxDurationInMinutes`
- `DataToBeStoredInDB`
- `SessionWarningTimeInMinutes`
- `SessionWarningLogOffTitle`
- `SessionWarningLogOffMessage`

Create the Identity Disk Reset Maintenance Cycle with `New-ProvMaintenanceCycle`.

Before the cycle is created, the sample repairs the identity information with `Repair-AcctIdentity`. The repair sets a new AD machine password immediately, so it must cover exactly the VMs that the cycle resets. The sample scopes it to the catalog in `$provisioningSchemeName`. To reset only some VMs, use the commented-out block at the end instead of the catalog-wide repair and cycle.

The start time is computed from the current UTC time, because `New-ProvMaintenanceCycle` rejects a start time in the past.
```powershell
$provisioningSchemeName = "test"
$vmNames = @("reset03", "reset05")
$startTimeForMaintenanceCycle = [datetime]::UtcNow.Date.AddDays(7).AddHours(2)
$description = "Resetting the Identity information of all virtual machines"
$maxDurationInMinutes = 100
$dataToBeStoredInDB = 30
$sessionWarningTimeInMinutes = 45
$SessionWarningLogOffTitle = "Confirming Maintenance Alert"
$SessionWarningLogOffMessage = "Your workstation will soon be turned down for maintenance work, please save any data"
# Get-ProvVm returns at most 250 VMs unless -MaxRecordCount is set. The largest value is used so that
# the repair covers every VM in the catalog, as the cycle does.
$maxRecordCount = [int]::MaxValue

#####################
# Repair the Identity
# Repair-AcctIdentity sets a new AD machine password as soon as it runs, not when the cycle starts.
# It must cover exactly the VMs that the maintenance cycle resets: here, every VM in this catalog.
#####################
Get-ProvVm -ProvisioningSchemeName $provisioningSchemeName -MaxRecordCount $maxRecordCount | Repair-AcctIdentity -Target IdentityInfo

####################################################
# Create Provisioning Maintenance Cycle for all vms
####################################################
New-ProvMaintenanceCycle -AllVMs `
  -ProvisioningSchemeName $provisioningSchemeName `
  -ScheduledStartTimeInUTC $startTimeForMaintenanceCycle `
  -Operation ResetIDDisk `
  -MaintenanceCycleDescription $description `
  -MaxDurationInMinutes $maxDurationInMinutes `
  -PurgeDBAfterInDays $dataToBeStoredInDB `
  -SessionWarningTimeInMinutes $sessionWarningTimeInMinutes `
  -SessionWarningLogOffTitle $SessionWarningLogOffTitle `
  -SessionWarningLogOffMessage $SessionWarningLogOffMessage

########################################################
# Create Provisioning Maintenance Cycle for list of vms
# Before using this block, comment out both the catalog-wide repair and
# the all-VMs cycle above. Only the named VMs should get a new AD password,
# and running both cycles would reset the named VMs twice.
########################################################
<#
# Refresh the start time; it was computed when the script first ran.
$startTimeForMaintenanceCycle = [datetime]::UtcNow.Date.AddDays(7).AddHours(2)

$vmNames | ForEach-Object { Get-ProvVm -ProvisioningSchemeName $provisioningSchemeName -VMName $_ } |
  Repair-AcctIdentity -Target IdentityInfo

New-ProvMaintenanceCycle -VMName $vmNames `
  -ProvisioningSchemeName $provisioningSchemeName `
  -ScheduledStartTimeInUTC $startTimeForMaintenanceCycle `
  -Operation ResetIDDisk `
  -MaintenanceCycleDescription $description `
  -MaxDurationInMinutes $maxDurationInMinutes `
  -PurgeDBAfterInDays $dataToBeStoredInDB `
  -SessionWarningTimeInMinutes $sessionWarningTimeInMinutes `
  -SessionWarningLogOffTitle $SessionWarningLogOffTitle `
  -SessionWarningLogOffMessage $SessionWarningLogOffMessage
#>
```
