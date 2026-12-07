# Update Network

## Minimum version requirement

These scripts require **Citrix Virtual Apps and Desktops (CVAD) 2611** or **Citrix DaaS 130** or later.

For older versions, use the scripts in the [Update Network](../Update Network/) folder.

## Overview

Updates the networks of an existing XenServer hosting unit using [`Set-HypHostingUnit`](https://developer-docs.citrix.com/en-us/citrix-daas-sdk/hostservice/set-hyphostingunit) with connection-relative network paths (no `XDHyp:\Connections\...` prefix required).
