# Update Network

## Minimum version requirement

These scripts require **Citrix Virtual Apps and Desktops (CVAD) 2611** or **Citrix DaaS 130** or later.

For older versions, use the scripts in the [Update Network](../Update Network/) folder.

## Overview

Replaces the list of networks for an existing Nutanix Prism Element hosting unit using [`Set-HypHostingUnit`](https://developer-docs.citrix.com/en-us/citrix-daas-sdk/hostservice/set-hyphostingunit) `-Network`. Network values should be provided as connection-relative paths or inventory IDs.
