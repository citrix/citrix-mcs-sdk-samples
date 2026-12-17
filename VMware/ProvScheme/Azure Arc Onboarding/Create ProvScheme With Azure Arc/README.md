# Create Provisioning Scheme and Catalog With Azure Arc Enabled
## How to create Provisioning Scheme and update identityPool with ServiceAccount that has AzureArcResourceManagement capability
New-ProvScheme is used to create a new provisioning scheme.
The following parameters are required:
- `ProvisioningSchemeName`
- `HostingUnitName`
- `IdentityPoolName` 
- `MasterImageVm`

The following parameters are optional
- `CleanOnBoot`
- `InitialBatchSizeHint`
    - Default value will be `0`
- `VMCpuCount`
    - The default value is the no of processors from the master image VM or machine profile VM (depending on how you want to create a provisioning scheme)
- `NetworkMapping`
    - The default value is the network assigned to the hosting unit.
- `VMMemoryMb`
	- The default value is the amount of memory from the master image VM or machine profile VM (depending on how you want to create a provisioning scheme)
	
The following parameters are required to enable Azure Arc
- `EnableAzureArcOnboarding`
- `AzureArcSubscriptionId`
- `AzureArcResourceGroup` 
- `AzureArcRegion`

The following parameters are required to setup Service Account with AzureArcResourceManagement capability
- `tenantId`
- `applicationId`
- `applicationSecret`: the script prompts for it at run time with `Read-Host -AsSecureString`, only when a new service account has to be created. An existing service account for the same tenant is reused without a prompt. Do not write the secret into the script.
- `secretExpiryTime`: the expiry date of the client secret, as a quoted `yyyy-MM-dd` string
- `serviceAccountDisplayName`
- `identityProviderType`

> **Note:** If you previously saved a client secret in a copy of this script, treat it as exposed: create a new client secret for the Entra application, delete the old one, and confirm in the app registration that the old secret ID is gone.

```powershell
$provisioningSchemeName = "demo-provScheme"
$masterVmName= "demo-master"
$masterVmSnapshot= "demo-snapshot"
$hostingUnitName = "demo-hostingunit"
$masterImage = "XDHyp:\HostingUnits\$hostingUnitName\$masterVmName.vm\$masterVmSnapshot.snapshot"
$identityPoolName = $provisioningSchemeName

New-ProvScheme -ProvisioningSchemeName $provisioningSchemeName `
    -CleanOnBoot:$isCleanOnBoot `
    -HostingUnitName $hostingUnitName `
    -IdentityPoolName $identityPoolName `
    -MasterImageVm $masterImage `
	-EnableAzureArcOnboarding `
	-AzureArcSubscriptionId $azureArcSubscriptionId `
	-AzureArcResourceGroup $azureArcResourceGroup `
	-AzureArcRegion $azureArcRegion `
	
$secureString = Read-Host "Enter the client secret of the Entra application $applicationId" -AsSecureString
$serviceAccount = New-AcctServiceAccount -DisplayName $serviceAccountDisplayName -IdentityProviderType $identityProviderType -IdentityProviderIdentifier $tenantId -AccountId $applicationId -AccountSecret $secureString -SecretExpiryTime $secretExpiryTime -Capabilities "AzureArcResourceManagement"

$identityPool = Get-AcctIdentityPool -IdentityPoolName $identityPoolName
Set-AcctIdentityPool -IdentityPoolUid $identityPool.IdentityPoolUid -ServiceAccountUid $serviceAccount.ServiceAccountUid
	
	
```
[New-ProvScheme Documentation Link](https://developer-docs.citrix.com/en-us/citrix-virtual-apps-desktops-sdk/current-release/machinecreation/new-provscheme)
[New-AcctServiceAccount Documentation Link](https://developer-docs.citrix.com/en-us/citrix-virtual-apps-desktops-sdk/2411/adidentity/new-acctserviceaccount)
[New-AcctIdentityPool Documentation Link](https://developer-docs.citrix.com/en-us/citrix-virtual-apps-desktops-sdk/2411/adidentity/set-acctidentitypool)

## Common Errors During Operation

1. If the hosting unit path of the master image is invalid, the error message is "New-ProvScheme : Path XDHyp:\HostingUnits\MyHostingUnit\MyVM.vm\MySnapshot.snapshot is not valid: Cannot find path 'XDHyp:\HostingUnits\MyHostingUnit' because it does not exist."

2. If the hosting unit path of the network mapping is invalid, the error message is "New-ProvScheme : Path XDHyp:\HostingUnits\MyHostingUnit\MyNetwork.network is not valid: Cannot find path 'XDHyp:\HostingUnits\MyHostingUnit' because it does not exist."
