# Update Provisioning Scheme To Enable or Disable Azure Arc
## How to update Provisioning Scheme with Azure Arc enabled or disabled
Set-ProvScheme is used to udpate the provisioning scheme.
The following parameters are required:
- `ProvisioningSchemeName`

To enable Azure Arc, we need to specify all the Arc parameters
- `EnableAzureArcOnboarding`
- `AzureArcSubscriptionId`
- `AzureArcResourceGroup` 
- `AzureArcRegion`

```powershell
$provisioningSchemeName = "demo-provScheme"
Set-ProvScheme -ProvisioningSchemeName $provisioningSchemeName -EnableAzureArcOnboarding $true`
	-AzureArcSubscriptionId $AzureArcSubscription -AzureArcRegion $AzureArcRegion -AzureArcResourceGroup $AzureArcResourceGroup
```

To disable Azure Arc, we only need
- `EnableAzureArcOnboarding`

```powershell
$provisioningSchemeName = "demo-provScheme"
Set-ProvScheme -ProvisioningSchemeName $provisioningSchemeName -EnableAzureArcOnboarding $false`
```

The `Update-ProvScheme-EnableAzureArc.ps1` script also makes sure that a service account with the `AzureArcResourceManagement` capability exists. If it has to create one, it uses the following parameters:
- `tenantId`
- `applicationId`
- `applicationSecret`: the script prompts for it at run time with `Read-Host -AsSecureString`, only when a new service account has to be created. An existing service account for the same tenant is reused without a prompt. Do not write the secret into the script.
- `secretExpiryTime`: the expiry date of the client secret, as a quoted `yyyy-MM-dd` string
- `serviceAccountDisplayName`
- `identityProviderType`

> **Note:** If you previously saved a client secret in a copy of this script, treat it as exposed: create a new client secret for the Entra application, delete the old one, and confirm in the app registration that the old secret ID is gone.

[Set-ProvScheme Documentation Link](https://developer-docs.citrix.com/en-us/citrix-virtual-apps-desktops-sdk/2411/machinecreation/set-provscheme)

## Common error cases

1. If the hosting unit path of the master image is invalid, the error message is "New-ProvScheme : Path XDHyp:\HostingUnits\MyHostingUnit\MyVM.vm\MySnapshot.snapshot is not valid: Cannot find path 'XDHyp:\HostingUnits\MyHostingUnit' because it does not exist."

2. If the hosting unit path of the network mapping is invalid, the error message is "New-ProvScheme : Path XDHyp:\HostingUnits\MyHostingUnit\MyNetwork.network is not valid: Cannot find path 'XDHyp:\HostingUnits\MyHostingUnit' because it does not exist."
