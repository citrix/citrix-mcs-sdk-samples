# Add Hosting Unit

## Minimum version requirement

These scripts require **Citrix Virtual Apps and Desktops (CVAD) 2611** or **Citrix DaaS 130** or later.

For older versions, use the scripts in the [Add Hosting Unit](../Add Hosting Unit/) folder.

## Overview

Creates a new XenServer hosting unit beneath an existing hosting connection using [`New-HypHostingUnit`](https://developer-docs.citrix.com/en-us/citrix-daas-sdk/hostservice/new-hyphostingunit), with root, network, and storage paths supplied as connection-relative paths. Storage paths are passed via both `-Storage` and `-WbcStorage` (replacing the legacy `New-HypStorage` two-step approach). Supports optional IntelliCache (`-UseLocalStorageCaching`) and vGPU (`-GpuType`).
