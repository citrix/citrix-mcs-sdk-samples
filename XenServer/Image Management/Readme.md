# Image Management

## Overview
With the Image Management functionality, MCS separates the mastering phase from the overall provisioning workflow.

You can prepare various MCS-Image versions (aka Prepared Images) from a single Master image and use it across multiple, different MCS-based Machine Catalogs, bringing both version management and logical grouping to Citrix MCS.

## Requirements
- Citrix Virtual Apps and Desktops 7 2511 or later.
- You need to use Citrix WebStudio version 64 or later.

## HOWTO
### Image Definition
Image definition is a logical grouping of versions of an Image.
An Image Definition holds information about:
- The used Operating System.
- Support for Single- or Multi-Session Machine types.

```powershell
New-ProvImageDefinition -ImageDefinitionName "demo" -OsType Windows -VDASessionSupport MultiSession
```

### Image Definition Scope
Requires Citrix DaaS DDC 129 or later.

You can assign administrative scopes to an image definition at creation time using the optional `-Scope` parameter:

```powershell
New-ProvImageDefinition -ImageDefinitionName "demo" -OsType Windows -VDASessionSupport MultiSession -Scope @("ScopeA", "ScopeB")
```

Add scopes to an existing image definition:

```powershell
Add-ProvImageDefinitionScope -ImageDefinitionName "demo" -Scope @("ScopeA")
```

Remove scopes from an existing image definition:

```powershell
Remove-ProvImageDefinitionScope -ImageDefinitionName "demo" -Scope @("ScopeA")
```

### Image Definition Connection
Image definition connection is the hypervisor connection which holds master images.

```powershell
Add-ProvImageDefinitionConnection -ImageDefinitionName "demo" -HypervisorConnectionName "demo"
```

### Image Version
Image Versions manage the versions of the Image Definitions. An Image Definition can have multiple Image Versions. 
Over time, somebody can apply updates, patches, or improvements to the Images. 
You can use the same Image Version to provision multiple Machine Catalogs while easily tracking the associations.

```powershell
New-ProvImageVersion -ImageDefinitionName "demo"
```

### Master Image
After an Image Version created, you can choose the Master Image for this version.

```powershell
Add-ProvImageVersionSpec `
    -ImageDefinitionName "demo" `
    -ImageVersionNumber 1 `
    -HostingUnitName "demoHU" `
    -MasterImagePath $masterImage
```

### Prepared Image
You can prepare an image by the master image.

```powershell
New-ProvImageVersionSpec `
    -NetworkMapping $networkMapping `
    -VMCpuCount 4 `
    -VMMemoryMB 8096 `
    -SourceImageVersionSpecUid $masterSpec.ImageVersionSpecUid 
```

### Share Images Cross Hosting Units
Prepared images can be shared to other hosting units of the same hypervisor connection.

Share the images:
```powershell
Add-ProvImageVersionSpecHostingUnit -ImageVersionSpecUid $prepedSpec.ImageVersionSpecUid -HostingUnitName $anotherHu
```

Delete the shared images:
```powershell
Remove-ProvImageVersionSpecHostingUnit -ImageVersionSpecUid $prepedSpec.ImageVersionSpecUid -HostingUnitName $anotherHu
```

### Share Images Cross Connections (Cross Host Pools)
Prepared images can be shared to hosting units across different XenServer host pools (connections).
This requires adding a secondary connection to the image definition and specifying the `MigrationNetworkUid` custom property.

Add a secondary connection:
```powershell
Add-ProvImageDefinitionConnection -ImageDefinitionName "demo" -HypervisorConnectionName "xenPool2"
```

Share the image to a hosting unit on the secondary connection with the migration network:
```powershell
$customProps = '<CustomProperties xmlns="http://schemas.citrix.com/2014/xd/machinecreation" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"><Property xsi:type="StringProperty" Name="MigrationNetworkUid" Value="xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx" /></CustomProperties>'

Add-ProvImageVersionSpecHostingUnit `
    -ImageVersionSpecUid $prepedSpec.ImageVersionSpecUid `
    -HostingUnitName $crossPoolHu `
    -CustomProperties $customProps
```

Delete the shared images:
```powershell
Remove-ProvImageVersionSpecHostingUnit -ImageVersionSpecUid $prepedSpec.ImageVersionSpecUid -HostingUnitName $crossPoolHu
```

### Provisioning Scheme
Prepared images can be used to create provisioning scheme.

```powershell
New-ProvScheme -ImageVersionSpecUid $prepedSpec.ImageVersionSpecUid `
    -CleanOnBoot:$true `
    -ProvisioningSchemeName 'demo' `
    -HostingUnitName $hostingUnitName `
    -IdentityPoolName $identityPoolName `
    -InitialBatchSizeHint $numberOfVms `
    -MasterImageVM $masterImagePath `
    -NetworkMapping $networkMapping `
    -VMCpuCount 4 `
    -VMMemoryMB 8096
```
