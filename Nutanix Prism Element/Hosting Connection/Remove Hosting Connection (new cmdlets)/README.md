# Remove Hosting Connection

## Minimum version requirement

These scripts require **Citrix Virtual Apps and Desktops (CVAD) 2611** or **Citrix DaaS 130** or later.

For older versions, use the scripts in the [Remove Hosting Connection](../Remove Hosting Connection/) folder.

## Overview

This script removes a Hosting Connection *AND ALL* Hosting Units associated with the connection using [`Remove-HypHostingUnit`](https://developer-docs.citrix.com/en-us/citrix-daas-sdk/hostservice/remove-hyphostingunit), `Remove-BrokerHypervisorConnection`, and [`Remove-HypHypervisorConnection`](https://developer-docs.citrix.com/en-us/citrix-daas-sdk/hostservice/remove-hyphypervisorconnection). See the [Hosting Unit](../../Hosting%20Unit/) scripts to delete a specific Hosting Unit individually.
