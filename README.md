# Project Tracker for Power Platform

A stakeholder-friendly project status tracker for the SharePoint site `https://daiichilifemm.sharepoint.com/sites/DLMMTest`.

## What this repository contains

- `docs/requirements-and-architecture.md` — the complete functional requirements, data model, app behavior, automation, reporting, and deployment design.
- `provisioning/Provision-ProjectTracker.ps1` — an idempotent PnP PowerShell script to create the SharePoint project master and update-history lists and their columns.
- `docs/implementation-and-deployment.md` — implementation guidance for the Canvas app, Power Automate flows, Power BI, PowerPoint, and environment-specific configuration.

## Solution overview

Stakeholders select a project in the app, see its current status and condition, then submit an update. The master list keeps the latest project state; a separate history list retains each submitted update. Power Automate can notify stakeholders and PMO, escalate red or delayed projects, remind owners weekly, and trigger reporting refreshes. Power BI provides the executive portfolio view, and its PowerPoint add-in can embed live report visuals.

## Provision SharePoint lists

Prerequisites: PowerShell, the `PnP.PowerShell` module, and permission to create lists and fields on the target SharePoint site.

```powershell
Install-Module PnP.PowerShell -Scope CurrentUser
./provisioning/Provision-ProjectTracker.ps1 -SiteUrl 'https://daiichilifemm.sharepoint.com/sites/DLMMTest'
```

The script uses interactive sign-in by default. Review the script and confirm tenant policy and permissions before running. It creates `Project Master` and `Project Status Updates`; it does not create the Canvas app, flows, Power BI report, or PowerPoint deck.

## Important deployment note

This repository contains source specifications and SharePoint provisioning assets, not an exported `.zip` Power Platform solution. An import-ready solution package must be created and exported from a Power Platform environment after app/flow components, connection references, environment variables, and tenant-specific recipients are configured. See the deployment guide for the remaining steps.
