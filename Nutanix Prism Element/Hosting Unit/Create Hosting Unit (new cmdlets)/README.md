# Create Hosting Unit

## Minimum version requirement

These scripts require **Citrix Virtual Apps and Desktops (CVAD) 2611** or **Citrix DaaS 130** or later.

For older versions, use the scripts in the [Create Hosting Unit](../Create Hosting Unit/) folder.

## Overview

Creates a new Nutanix Prism Element hosting unit beneath an existing hosting connection using [`New-HypHostingUnit`](https://developer-docs.citrix.com/en-us/citrix-daas-sdk/hostservice/new-hyphostingunit), with network paths supplied as connection-relative paths (no `XDHyp:\Connections\...` prefix required).
