# Project Tracker for Power Platform

A stakeholder-friendly project status tracker for the SharePoint site `https://daiichilifemm.sharepoint.com/sites/DLMMTest`.

## What this repository contains

- `docs/requirements-and-architecture.md` — the complete functional requirements, data model, app behavior, automation, reporting, and deployment design.
- `provisioning/Provision-ProjectTracker.ps1` — an idempotent PnP PowerShell script to create the SharePoint project master and update-history lists and their columns.
- `provisioning/Build-ProjectTracker-App.ps1` — generates a Canvas app implementation scaffold and optionally provisions the SharePoint lists.
- `docs/implementation-and-deployment.md` — implementation guidance for the Canvas app, Power Automate flows, Power BI, PowerPoint, and environment-specific configuration.
- `docs/canvas-app-build-limitations.md` — how to run the scaffold generator and why app completion/export still requires a Power Platform environment.

## Solution overview

Stakeholders select a project in the app, see its current status and condition, then submit an update. The master list keeps the latest project state; a separate history list retains each update. Power Automate can notify stakeholders and PMO, escalate red or delayed projects, remind owners weekly, and trigger reporting refreshes. Power BI provides the executive portfolio view, and its PowerPoint add-in can embed live report visuals.

## Generate app implementation scaffold

```powershell
./provisioning/Build-ProjectTracker-App.ps1
```

To also provision the lists on the target SharePoint site (requires PnP.PowerShell and interactive permissions):

```powershell
./provisioning/Build-ProjectTracker-App.ps1 -ProvisionSharePoint -SiteUrl 'https://daiichilifemm.sharepoint.com/sites/DLMMTest'
```

The generated guide contains a project-picker design, field/control contract, and Power Fx starting points. Microsoft does not provide a general-purpose CLI command that builds a complete arbitrary Canvas app from requirements; finish and test the app in Power Apps Studio. The generator does not create an `.msapp` or solution ZIP. See `docs/canvas-app-build-limitations.md`.

## Provision SharePoint lists separately

Prerequisites: PowerShell, the `PnP.PowerShell` module, and permission to create lists and fields on the target site.

```powershell
Install-Module PnP.PowerShell -Scope CurrentUser
./provisioning/Provision-ProjectTracker.ps1 -SiteUrl 'https://daiichilifemm.sharepoint.com/sites/DLMMTest'
```

The script uses interactive sign-in by default. Review the script and confirm tenant policy and permissions before running. It creates `Project Master` and `Project Status Updates`.

## Important deployment note

This repository contains source specifications and SharePoint provisioning assets, not an exported `.zip` Power Platform solution. An import-ready solution package must be created and exported from a Power Platform environment after app/flow components, connection references, and environment variables are configured. SharePoint lists must be provisioned separately. See `docs/implementation-and-deployment.md`.
