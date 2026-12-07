# Remove Hosting Connection

## Minimum version requirement

These scripts require **Citrix Virtual Apps and Desktops (CVAD) 2611** or **Citrix DaaS 130** or later.

For older versions, use the scripts in the [Remove Hosting Connection](../Remove Hosting Connection/) folder.

## Overview

Removes an existing XenServer hosting connection and all its associated hosting units. First removes hosting units via [`Get-HypHostingUnit`](https://developer-docs.citrix.com/en-us/citrix-daas-sdk/hostservice/get-hyphostingunit) and [`Remove-HypHostingUnit`](https://developer-docs.citrix.com/en-us/citrix-daas-sdk/hostservice/remove-hyphostingunit), then removes the Broker connection with `Remove-BrokerHypervisorConnection`, and finally removes the host service connection with [`Remove-HypHypervisorConnection`](https://developer-docs.citrix.com/en-us/citrix-daas-sdk/hostservice/remove-hyphypervisorconnection).
