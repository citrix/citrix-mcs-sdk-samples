
# set variable VMwareSessionId to hold session info
$global:VMwareSessionId = $null


 [string] $VMwareSessionId
    function ConnectToVMware() {
        <#
        .SYNOPSIS
        Connect to vSphere
        .DESCRIPTION
        .PARAMETER ServerAddress
        The address of the vSphere server to establish a connection with.
        .PARAMETER UserName
        The user name to use when connecting to the vSphere server.
        .PARAMETER Password
        The password to use when connecting to the vSphere server.
        .EXAMPLE
        ConnectToVMware -ServerAddress "https://vcenter.example.com" -UserName "username" -Password "SecureString"
        #>
        # /*************************************************************************
        # * Copyright © 2024. Cloud Software Group, Inc.
        # * This file is subject to the license terms contained
        # * in the license file that is distributed with this file.
        # *************************************************************************/
        param(

                [Parameter(Mandatory = $true)]
                [string] $ServerAddress,

                [Parameter(Mandatory = $true)]
                [string] $UserName,

                [Parameter(Mandatory = $true)]
                [SecureString] $Password
        )

        # setup environment
        # Check that VMware PowerCLI is installed and import it by calling ImportVMwarePowerCLI
        if(ImportVMwarePowerCLI)
            {
			    Write-Information "VMware PowerCLI module is installed" -InformationAction Continue
		    }
		else {
			    throw "VMware PowerCLI is not installed. See the prerequisites in README.md before running this sample."
		}
        try {
      
            # Connect to vSphere
            $formattedHypervisorAdd = $ServerAddress.replace("https://", "").replace("http://", "")
            $creds = new-object -TypeName System.Management.Automation.PSCredential -ArgumentList $UserName, $Password
            # Session scope overrides any User/AllUsers setting; -Force on either connection below would bypass it.
            Set-PowerCLIConfiguration -Scope Session -InvalidCertificateAction Fail -Confirm:$false | Out-Null
            Write-Information   "Connecting to VIServer: $formattedHypervisorAdd" -InformationAction Continue

            if ($null -eq $global:VMwareSessionId) {
                Write-Information "Connecting to VIServer: '$formattedHypervisorAdd', new connection" -InformationAction Continue
                 $vmwarecon = Connect-VIServer $formattedHypervisorAdd  -Credential $creds
            }
            else {
                Write-Information "Connecting to VIServer: '$formattedHypervisorAdd', reusing existing session" -InformationAction Continue
                $vmwarecon = Connect-VIServer -Server $formattedHypervisorAdd -Credential $creds -Session $global:VMwareSessionId
            }

            $global:VMwareSessionId = $vmwarecon.SessionId
            Write-Information "Connected to VIServer: '$formattedHypervisorAdd'" -InformationAction Continue
        }
        catch {
            Write-Information "Error returned while connecting, error: $($_.Exception.Message)" -InformationAction Continue
            $global:VMwareSessionId = $null
            throw
        }
    }

    # Disconnect from vSphere

    function DisconnectFromVMware() {
      <#
        .SYNOPSIS
        Disconnect from vSphere
        .DESCRIPTION
        .PARAMETER ServerAddress
        The address of the vSphere server from which to disconnect.
        .EXAMPLE
        DisconnectFromVMware -ServerAddress "https://vcenter.example.com"
        #>
         param(
                    [Parameter(Mandatory = $true)]
                    [string] $ServerAddress
            )
        # Nothing to disconnect if PowerCLI was never loaded, for example when the caller stopped
        # because PowerCLI is not installed. Returning here keeps that caller's error message.
        if (-not (Get-Command -Name Disconnect-VIServer -ErrorAction SilentlyContinue)) {
            return
        }
        # Disconnect from vSphere
        $formattedHypervisorAdd = $ServerAddress.replace("https://", "").replace("http://", "")
	    Write-Information "Disconnecting from VIServer: '$formattedHypervisorAdd'" -InformationAction Continue
	    Disconnect-VIServer -Server $formattedHypervisorAdd -Force -Confirm:$false
	    $global:VMwareSessionId = $null
	    Write-Information  "Disconnected from VIServer: '$formattedHypervisorAdd'" -InformationAction Continue
    }


# Check that VMware PowerCLI is installed. The sample does not install it: install a verified
# version yourself before running the sample, before any vCenter or Citrix Cloud credential is entered.
    function ImportVMwarePowerCLI() {
	    if (-not (Get-Module -Name "VMware.PowerCLI" -ListAvailable)) {
		    Write-Error ("VMware PowerCLI is not installed. Install it from a trusted repository before running this sample, " +
		        "for example: Install-Module -Name VMware.PowerCLI -RequiredVersion <version> -Scope CurrentUser. " +
		        "See the prerequisites in README.md.") -ErrorAction Continue
		    return $false
	    }
        else {
		    Write-Information  "VMware PowerCLI is already installed"  -InformationAction Continue
	    }

        if (-not (Get-Module -Name "VMware.PowerCLI")) {
                Write-Information "Importing VMware PowerCLI module."  -InformationAction Continue
                Set-PowerCLIConfiguration -Scope User -ParticipateInCEIP $false -Confirm:$false
                Import-Module -Name @("VMware.PowerCLI") -Force
                Write-Information "Importing VMware PowerCLI module done"  -InformationAction Continue
        }
        else {
                Write-Information "VMware PowerCLI module is already imported"  -InformationAction Continue
        }
        return $true
    }

  
   


