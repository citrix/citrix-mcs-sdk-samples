# Add Hosting Connection

## Minimum version requirement

These scripts require **Citrix Virtual Apps and Desktops (CVAD) 2611** or **Citrix DaaS 130** or later.

For older versions, use the scripts in the [Add Hosting Connection](../Add Hosting Connection/) folder.

## Overview

Creates a new VMware hosting connection and an associated hosting unit using [`New-HypHypervisorConnection`](https://developer-docs.citrix.com/en-us/citrix-daas-sdk/hostservice/new-hyphypervisorconnection) (with `VmwareFactory`) and [`New-HypHostingUnit`](https://developer-docs.citrix.com/en-us/citrix-daas-sdk/hostservice/new-hyphostingunit). Storage paths are passed via `-Storage` and `-WbcStorage` (replacing the legacy `New-HypStorage` two-step). Registers the connection with the Broker using `New-BrokerHypervisorConnection`.
